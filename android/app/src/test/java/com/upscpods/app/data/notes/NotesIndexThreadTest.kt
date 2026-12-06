package com.upscpods.app.data.notes

import androidx.sqlite.SQLiteConnection
import androidx.sqlite.SQLiteDriver
import androidx.sqlite.SQLiteStatement
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger

/**
 * The notes database is read by questions while the daily sync writes. One SQLite connection must never be used by two
 * threads at once, and a search must never see vector ids from one version with numbers from another.
 * A fake connection records any statement opened while another thread still has one open.
 */
class NotesIndexThreadTest {

    private class FakeDb : SQLiteDriver {
        val overlaps = AtomicInteger()
        private val open = ConcurrentHashMap<Int, Thread>()
        private val nextId = AtomicInteger()
        @Volatile var vectorRows: List<Pair<Long, FloatArray>> = emptyList()

        override fun open(fileName: String): SQLiteConnection = object : SQLiteConnection {
            override fun prepare(sql: String): SQLiteStatement {
                val me = Thread.currentThread()
                if (open.values.any { it != me }) overlaps.incrementAndGet()
                val id = nextId.incrementAndGet()
                open[id] = me
                val rows: List<Pair<Long, FloatArray>> = when {
                    sql.startsWith("SELECT id, vec FROM chunks") -> vectorRows
                    sql.startsWith("SELECT last_insert_rowid()") -> listOf(1L to FloatArray(0))
                    else -> emptyList()
                }
                return FakeStatement(rows) { open.remove(id) }
            }
            override fun close() {}
        }
    }

    private class FakeStatement(private val rows: List<Pair<Long, FloatArray>>, private val onClose: () -> Unit) : SQLiteStatement {
        private var i = -1
        override fun step(): Boolean { Thread.yield(); i++; return i < rows.size }
        override fun getLong(index: Int): Long = rows[i].first
        override fun getBlob(index: Int): ByteArray = NotesIndex.toBytes(rows[i].second)
        override fun getText(index: Int): String = ""
        override fun getDouble(index: Int): Double = 0.0
        override fun isNull(index: Int): Boolean = false
        override fun getColumnCount(): Int = 2
        override fun getColumnName(index: Int): String = ""
        override fun getColumnType(index: Int): Int = 0
        override fun bindBlob(index: Int, value: ByteArray) {}
        override fun bindDouble(index: Int, value: Double) {}
        override fun bindLong(index: Int, value: Long) {}
        override fun bindText(index: Int, value: String) {}
        override fun bindNull(index: Int) {}
        override fun reset() {}
        override fun clearBindings() {}
        override fun close() = onClose()
    }

    private fun rows(ids: LongRange) = ids.map { id -> id to FloatArray(512) { if (it == (id % 512).toInt()) 1f else 0.01f } }
    private val chunk = Chunk(0, "feed:x", "feed-pib-en", "en", "Title", "PIB", "Some text", "PIB", "https://pib.gov.in/x", "2026-12-05")

    @Test fun readsAndWritesNeverShareTheConnection() {
        val db = FakeDb().apply { vectorRows = rows(1L..20L) }
        val index = NotesIndex(File("unused.db"), db)
        val pool = Executors.newFixedThreadPool(6)
        val errors = CopyOnWriteArrayList<Throwable>()
        val start = CountDownLatch(1)
        repeat(6) { t ->
            pool.submit {
                start.await()
                repeat(150) { n ->
                    try {
                        when ((t + n) % 6) {
                            0 -> index.search("repo rate RBI", FloatArray(512) { 0.1f }, "en")
                            1 -> index.upsert(chunk.copy(key = "feed:$t-$n"), FloatArray(512))
                            2 -> index.transaction { index.upsert(chunk.copy(key = "feed:t$t-$n"), FloatArray(512)); index.setMeta("delta_version", "v$n") }
                            3 -> index.reloadVectors()
                            4 -> { index.hasKey("feed:$n"); index.meta("version") }
                            else -> { index.keywordTop("Harappa excavation"); index.get(n.toLong()) }
                        }
                    } catch (e: Throwable) { errors += e }
                }
            }
        }
        start.countDown()
        pool.shutdown(); assertTrue(pool.awaitTermination(60, TimeUnit.SECONDS))
        assertTrue("errors: $errors", errors.isEmpty())
        assertEquals("statements from two threads at once", 0, db.overlaps.get())
    }

    @Test fun searchNeverMixesTwoVersionsOfTheVectors() {
        val a = rows(1L..10L); val b = rows(100L..130L)
        val db = FakeDb().apply { vectorRows = a }
        val index = NotesIndex(File("unused.db"), db)
        val pool = Executors.newFixedThreadPool(4)
        val errors = CopyOnWriteArrayList<Throwable>()
        val mixed = AtomicInteger()
        val swapper = pool.submit {
            repeat(300) { n -> db.vectorRows = if (n % 2 == 0) b else a; index.reloadVectors() }
        }
        repeat(3) {
            pool.submit {
                while (!swapper.isDone) {
                    try {
                        val top = index.vectorTop(FloatArray(512) { 0.02f }, k = 50)
                        val v = index.vectors
                        assertEquals(v.ids.size * v.dim, v.mat.size)
                        if (top.any { it < 100 } && top.any { it >= 100 }) mixed.incrementAndGet()
                    } catch (e: Throwable) { errors += e }
                }
            }
        }
        pool.shutdown(); assertTrue(pool.awaitTermination(60, TimeUnit.SECONDS))
        assertTrue("errors: $errors", errors.isEmpty())
        assertEquals(0, mixed.get())
    }
}
