package com.upscpods.app.data.notes

/** One searchable piece of text: a notes section, a key-facts list or an official feed item. */
data class Chunk(
    val id: Long, val key: String, val note: String, val lang: String, val title: String, val head: String,
    val text: String, val source: String, val url: String, val date: String,
) {
    val isAspiranNote: Boolean get() = source == "aspiran-notes"
}

object Fusion {
    /** Reciprocal rank fusion of several ranked id lists (k = 60), best first. */
    fun rrf(vararg lists: List<Long>, k: Int = 60): List<Long> {
        val score = HashMap<Long, Double>()
        for (list in lists) list.forEachIndexed { rank, id -> score[id] = (score[id] ?: 0.0) + 1.0 / (k + rank) }
        return score.entries.sortedByDescending { it.value }.map { it.key }
    }

    /**
     * Keep chunks in the wanted language; keep another language's chunk only when its note
     * has no chunk in the wanted language among the candidates (for example a note with no Hindi yet).
     * Feed items are kept whatever their language.
     */
    fun filterLanguage(cands: List<Chunk>, want: String): List<Chunk> {
        val have = cands.filter { it.lang == want }.map { it.note }.toSet()
        return cands.filter { it.lang == want || !it.isAspiranNote || it.note !in have }
    }

    /** FTS5 query: quoted terms of 3+ letters joined by OR, so punctuation can never break the syntax. */
    fun ftsQuery(q: String): String? {
        val toks = Regex("[\\p{L}\\p{M}\\p{N}]+").findAll(q.lowercase()).map { it.value }.filter { it.length > 2 }.distinct().toList()
        return if (toks.isEmpty()) null else toks.joinToString(" OR ") { "\"" + it.replace("\"", "") + "\"" }
    }

    fun dot(a: FloatArray, aOff: Int, b: FloatArray, dim: Int): Float {
        var s = 0f
        for (i in 0 until dim) s += a[aOff + i] * b[i]
        return s
    }
}
