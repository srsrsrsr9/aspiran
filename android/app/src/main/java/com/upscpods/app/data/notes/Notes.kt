package com.upscpods.app.data.notes

import android.content.Context
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.EmbeddingEngine
import com.google.ai.edge.litertlm.EmbeddingEngineConfig
import com.google.ai.edge.litertlm.EmbeddingOptions
import com.google.ai.edge.litertlm.InputData
import java.io.File
import java.util.concurrent.locks.ReentrantReadWriteLock
import kotlin.concurrent.read
import kotlin.concurrent.write

/**
 * What Chotu's Prep answers search: the notes index (filesDir/notes) and EmbeddingGemma 270M, a small embedding model
 * on the CPU, downloaded through Chotu's own model download (filesDir/models/[EMBEDDER_ID].litertlm, checked by SHA-256).
 * The answer itself is written by Chotu's Gemma, on Chotu's engine; nothing here loads a second chat model.
 *
 * The index can be replaced by the daily sync while a question searches it: searches hold the read lock, a swap the
 * write lock. The embedder is used by one caller at a time.
 */
class Notes private constructor(private val app: Context) {
    val dir = File(app.filesDir, "notes").apply { mkdirs() }
    val indexFile = File(dir, "notes-index.db")
    val embedderFile get() = File(app.filesDir, "models/$EMBEDDER_ID.litertlm")

    private val swap = ReentrantReadWriteLock()
    private var index: NotesIndex? = null
    private val embedLock = Any()
    private var embedder: EmbeddingEngine? = null

    /** Both files are on the phone: Prep questions can be answered from the notes. */
    val ready: Boolean get() = indexFile.exists() && embedderFile.exists()
    val canEmbed: Boolean get() = embedderFile.exists()

    /** The open index, opened on first use; null when none has been downloaded yet. */
    fun index(): NotesIndex? = swap.write {
        index ?: if (indexFile.exists()) NotesIndex(indexFile).also { index = it } else null
    }

    fun embedQuery(q: String): FloatArray = embed("task: question answering | query: $q")
    fun embedDocument(title: String, text: String): FloatArray = embed("title: $title | text: $text")

    private fun embed(s: String): FloatArray = synchronized(embedLock) {
        val e = embedder ?: EmbeddingEngine(EmbeddingEngineConfig(modelPath = embedderFile.path, backend = Backend.CPU(), cacheDir = app.cacheDir.path))
            .also { it.initialize(); embedder = it }
        e.computeEmbedding(listOf(InputData.Text(s)), EmbeddingOptions(normalize = true, insertSpecialTokens = null, outputSize = DIM)).embedding
    }

    /**
     * Top chunks for [searchText] in [wantLang], before trimming. Empty when the notes aren't ready. [asked] is the
     * question in the student's own language when [searchText] is its translation: EmbeddingGemma reads both.
     */
    fun search(searchText: String, wantLang: String, k: Int = 4, asked: String? = null): List<Chunk> {
        if (!ready) return emptyList()
        val vec = embedQuery(searchText)
        val askedVec = asked?.takeIf { it != searchText }?.let { embedQuery(it) }
        index() // opens it if needed
        return swap.read { index?.search(searchText, vec, wantLang, k, askedVec) ?: emptyList() }
    }

    /**
     * Replaces the index with [incoming] (already checked by SHA-256). The feed items on the phone are copied into
     * it first, then the old index is closed, the file renamed over it in one step, and the new one opened
     * (which reads its vectors).
     */
    fun installIndex(incoming: File) {
        val feeds = runCatching { index()?.feedRows() }.getOrNull().orEmpty()
        if (feeds.isNotEmpty()) NotesIndex(incoming).use { n -> n.transaction { feeds.forEach { (c, v) -> n.upsert(c, v) } } }
        swap.write {
            index?.close(); index = null
            File(indexFile.path + "-journal").delete()
            if (!incoming.renameTo(indexFile)) throw java.io.IOException("couldn't install the new notes index")
            index = NotesIndex(indexFile)
        }
    }

    /** Applies one update pack (already checked by SHA-256) and records its version. */
    fun applyDelta(delta: File, version: String) {
        val idx = index() ?: throw IllegalStateException("no notes index to update")
        val (rows, tombstones) = idx.readDelta(delta)
        idx.transaction {
            tombstones.forEach { idx.deleteKey(it) }
            rows.forEach { (c, v) -> idx.upsert(c, v) }
            idx.setMeta("delta_version", version)
        }
        idx.reloadVectors()
    }

    /** Frees the embedder (when Chotu's models are removed). The index stays; it's small and has no model in it. */
    fun releaseEmbedder() = synchronized(embedLock) { runCatching { embedder?.close() }; embedder = null }

    companion object {
        /** The id the pod server lists it under in /models (server/src/chotu.ts). */
        const val EMBEDDER_ID = "embeddinggemma-2-270m"
        const val DIM = 512

        @Volatile private var instance: Notes? = null
        fun get(context: Context): Notes = instance ?: synchronized(this) {
            instance ?: Notes(context.applicationContext).also { instance = it }
        }
    }
}
