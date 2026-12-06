package com.upscpods.app.data.notes

import androidx.sqlite.SQLiteConnection
import androidx.sqlite.SQLiteDriver
import androidx.sqlite.driver.bundled.BundledSQLiteDriver
import androidx.sqlite.execSQL
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.withLock

/**
 * The phone's notes index for Chotu's Prep answers: one SQLite file with the chunks, their 512-number vectors and an
 * FTS5 keyword table. Vectors are held in memory and searched by brute force (a few milliseconds for tens of
 * thousands of chunks, no native vector extension).
 *
 * Threads: the daily sync writes while questions read, and one SQLite connection must never be used by two threads at
 * once. Every use of [conn] goes through [db], which holds one lock (a whole [transaction] holds it too). The vectors
 * live in one immutable [Vectors] snapshot that [reloadVectors] builds first and swaps in with a single write, so a
 * search never sees the ids of one version with the numbers of another.
 *
 * Uses the bundled SQLite driver because Android's built-in SQLite does not always include FTS5.
 */
class NotesIndex(val file: File, private val driver: SQLiteDriver = BundledSQLiteDriver()) : AutoCloseable {
    private val lock = ReentrantLock()
    private val conn: SQLiteConnection = driver.open(file.path)

    /** One consistent set of vectors: [ids] row i has its numbers at mat[i*dim until (i+1)*dim]. */
    class Vectors(val ids: LongArray, val mat: FloatArray, val dim: Int) {
        init { require(mat.size == ids.size * dim) }
        companion object { val EMPTY = Vectors(LongArray(0), FloatArray(0), 512) }
    }
    @Volatile var vectors: Vectors = Vectors.EMPTY; private set

    val dim: Int
    val version: String get() = meta("version") ?: "unknown"

    init {
        db { c -> SCHEMA.split(";").map { it.trim() }.filter { it.isNotEmpty() }.forEach { c.execSQL(it) } }
        dim = meta("dim")?.toIntOrNull() ?: 512
        reloadVectors()
    }

    private inline fun <T> db(block: (SQLiteConnection) -> T): T = lock.withLock { block(conn) }

    fun meta(k: String): String? = db { c -> c.prepare("SELECT v FROM meta WHERE k=?").use { st -> st.bindText(1, k); if (st.step()) st.getText(0) else null } }

    fun setMeta(k: String, v: String) = db { c -> c.prepare("INSERT OR REPLACE INTO meta VALUES(?,?)").use { st -> st.bindText(1, k); st.bindText(2, v); st.step() } }

    /** Reads every vector into a new snapshot, then swaps it in at once. */
    fun reloadVectors() {
        val idList = ArrayList<Long>(); val vecs = ArrayList<FloatArray>()
        db { c ->
            c.prepare("SELECT id, vec FROM chunks WHERE vec IS NOT NULL ORDER BY id").use { st ->
                while (st.step()) { idList += st.getLong(0); vecs += toFloats(st.getBlob(1)) }
            }
        }
        val m = FloatArray(vecs.size * dim)
        vecs.forEachIndexed { i, v -> System.arraycopy(v, 0, m, i * dim, minOf(dim, v.size)) }
        vectors = Vectors(idList.toLongArray(), m, dim)
    }

    fun vectorTop(query: FloatArray, k: Int = 12): List<Long> {
        val v = vectors // one read: ids and numbers always belong together
        val n = minOf(v.dim, query.size)
        val scores = FloatArray(v.ids.size) { Fusion.dot(v.mat, it * v.dim, query, n) }
        return scores.indices.sortedByDescending { scores[it] }.take(k).map { v.ids[it] }
    }

    fun keywordTop(q: String, k: Int = 12): List<Long> {
        val expr = Fusion.ftsQuery(q) ?: return emptyList()
        return try {
            db { c ->
                c.prepare("SELECT rowid FROM fts WHERE fts MATCH ? ORDER BY bm25(fts) LIMIT ?").use { st ->
                    st.bindText(1, expr); st.bindLong(2, k.toLong())
                    buildList { while (st.step()) add(st.getLong(0)) }
                }
            }
        } catch (e: Exception) { emptyList() }
    }

    fun get(id: Long): Chunk? = db { c ->
        c.prepare("SELECT id,key,note,lang,title,head,text,source,url,date FROM chunks WHERE id=?").use { st ->
            st.bindLong(1, id)
            if (st.step()) Chunk(st.getLong(0), st.getText(1), st.getText(2), st.getText(3), st.getText(4), st.getText(5),
                st.getText(6), st.getText(7), st.getText(8), st.getText(9)) else null
        }
    }

    /**
     * Hybrid search: vectors + keywords, fused, then the language filter. [originalVector] is the question as the
     * student asked it, when the search text is a machine translation: it joins the fusion as a third list, so a
     * mistranslated name (Non-Aligned Movement read as "Aligarh") can still find the right note.
     */
    fun search(question: String, queryVector: FloatArray, wantLang: String, k: Int = 4, originalVector: FloatArray? = null): List<Chunk> {
        val fused = Fusion.rrf(vectorTop(queryVector), keywordTop(question), originalVector?.let { vectorTop(it) } ?: emptyList())
        val cands = fused.mapNotNull { get(it) }
        return Fusion.filterLanguage(cands, wantLang).take(k)
    }

    /** Insert or replace one chunk (delta packs and feed items). */
    fun upsert(ch: Chunk, vec: FloatArray) = db { c ->
        deleteKey(ch.key)
        c.prepare("INSERT INTO chunks(key,note,lang,title,head,text,source,url,date,hash,vec) VALUES(?,?,?,?,?,?,?,?,?,?,?)").use { st ->
            st.bindText(1, ch.key); st.bindText(2, ch.note); st.bindText(3, ch.lang); st.bindText(4, ch.title); st.bindText(5, ch.head)
            st.bindText(6, ch.text); st.bindText(7, ch.source); st.bindText(8, ch.url); st.bindText(9, ch.date); st.bindText(10, "")
            st.bindBlob(11, toBytes(vec)); st.step()
        }
        val rowid = c.prepare("SELECT last_insert_rowid()").use { it.step(); it.getLong(0) }
        c.prepare("INSERT INTO fts(rowid,title,head,text) VALUES(?,?,?,?)").use { st ->
            st.bindLong(1, rowid); st.bindText(2, ch.title); st.bindText(3, ch.head); st.bindText(4, ch.text); st.step()
        }
    }

    fun deleteKey(key: String): Unit = db { c ->
        val old = c.prepare("SELECT id,title,head,text FROM chunks WHERE key=?").use { st ->
            st.bindText(1, key); if (st.step()) Triple(st.getLong(0), st.getText(1), st.getText(2) to st.getText(3)) else null
        } ?: return@db
        c.prepare("INSERT INTO fts(fts,rowid,title,head,text) VALUES('delete',?,?,?,?)").use { st ->
            st.bindLong(1, old.first); st.bindText(2, old.second); st.bindText(3, old.third.first); st.bindText(4, old.third.second); st.step()
        }
        c.prepare("DELETE FROM chunks WHERE id=?").use { st -> st.bindLong(1, old.first); st.step() }
    }

    /** Runs [block] as one SQLite transaction, holding the lock throughout so no read lands in the middle. */
    fun <T> transaction(block: () -> T): T = db { c ->
        c.execSQL("BEGIN IMMEDIATE")
        try { val r = block(); c.execSQL("COMMIT"); r } catch (e: Throwable) { runCatching { c.execSQL("ROLLBACK") }; throw e }
    }

    /** Keys of feed items older than [cutoffIsoDate] (YYYY-MM-DD). */
    fun feedKeysOlderThan(cutoffIsoDate: String): List<String> = db { c ->
        c.prepare("SELECT key FROM chunks WHERE source<>'aspiran-notes' AND date<>'' AND date<?").use { st ->
            st.bindText(1, cutoffIsoDate); buildList { while (st.step()) add(st.getText(0)) }
        }
    }

    /** Feed items already on the phone, by key, so a new index keeps them. */
    fun feedRows(): List<Pair<Chunk, FloatArray>> = db { c ->
        c.prepare("SELECT key,note,lang,title,head,text,source,url,date,vec FROM chunks WHERE source<>'aspiran-notes' AND vec IS NOT NULL").use { st ->
            buildList {
                while (st.step()) add(Chunk(0, st.getText(0), st.getText(1), st.getText(2), st.getText(3), st.getText(4), st.getText(5),
                    st.getText(6), st.getText(7), st.getText(8)) to toFloats(st.getBlob(9)))
            }
        }
    }

    fun hasKey(key: String): Boolean = db { c -> c.prepare("SELECT 1 FROM chunks WHERE key=?").use { st -> st.bindText(1, key); st.step() } }

    /** Rows of a delta pack, read from its own file (its own connection, used only here). */
    fun readDelta(delta: File): Pair<List<Pair<Chunk, FloatArray>>, List<String>> {
        val d = driver.open(delta.path)
        try {
            val rows = d.prepare("SELECT key,note,lang,title,head,text,source,url,date,vec FROM chunks").use { st ->
                buildList {
                    while (st.step()) add(Chunk(0, st.getText(0), st.getText(1), st.getText(2), st.getText(3), st.getText(4), st.getText(5),
                        st.getText(6), st.getText(7), st.getText(8)) to toFloats(st.getBlob(9)))
                }
            }
            val tomb = d.prepare("SELECT key FROM tombstones").use { st -> buildList { while (st.step()) add(st.getText(0)) } }
            return rows to tomb
        } finally { d.close() }
    }

    override fun close() = lock.withLock { conn.close() }

    companion object {
        const val SCHEMA = """
CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT);
CREATE TABLE IF NOT EXISTS chunks(id INTEGER PRIMARY KEY, key TEXT UNIQUE, note TEXT, lang TEXT, title TEXT, head TEXT, text TEXT, source TEXT, url TEXT, date TEXT, hash TEXT, vec BLOB);
CREATE VIRTUAL TABLE IF NOT EXISTS fts USING fts5(title, head, text, content='chunks', content_rowid='id', tokenize='unicode61');
"""
        fun toFloats(b: ByteArray): FloatArray {
            val fb = ByteBuffer.wrap(b).order(ByteOrder.LITTLE_ENDIAN).asFloatBuffer()
            return FloatArray(fb.remaining()).also { fb.get(it) }
        }
        fun toBytes(v: FloatArray): ByteArray {
            val bb = ByteBuffer.allocate(v.size * 4).order(ByteOrder.LITTLE_ENDIAN)
            bb.asFloatBuffer().put(v); return bb.array()
        }
    }
}
