package com.upscpods.app.data.notes

import com.upscpods.app.Brand
import kotlin.math.ceil

/**
 * The prompts for Chotu's Prep answers from the notes (tested in assistant/eval). Keep in sync with
 * assistant/pipeline/prompts.py, which the evaluation uses.
 *
 * Chotu's engine holds 2048 tokens in all (prompt and answer). The notes block is capped to fit: at most
 * [MAX_CHUNKS] pieces, each trimmed so the whole block stays under [NOTES_BUDGET] estimated tokens. [estimateTokens]
 * errs high (checked against Gemma's own tokenizer on every piece of the notes; see assistant/eval/check_budget.py).
 */
object NotesPrompts {
    val SYSTEM = "You are ${Brand.MASCOT_SHORT}, the study buddy in a UPSC preparation app. Answer ONLY from the NOTES given below. " +
        "If the notes do not contain the answer, reply only with the not-found sentence given in the instructions and stop. " +
        "Never use outside knowledge and never guess current figures. When the notes give an old and a new figure, give the new one. " +
        "Be concise and exam-oriented: 2 to 5 sentences or bullet points, keep exact dates, article numbers and names from the notes. " +
        "End with: Source: <note title>."
    const val NOT_FOUND_EN = "This is not in your Aspiran notes."
    const val NOT_FOUND_HI = "यह आपके Aspiran नोट्स में नहीं है।"
    const val TRANSLATOR_SYSTEM = "You are a precise translator."
    fun translate(q: String) = "Translate this UPSC study question into English. Output only the English question.\n\n$q"

    const val MAX_CHUNKS = 4
    const val NOTES_BUDGET = 1400
    /** Room left for the answer inside the 2048-token engine. */
    const val MAX_ANSWER_TOKENS = 256
    const val MAX_TRANSLATION_TOKENS = 80

    /**
     * A high estimate of Gemma tokens for [s], never below the real count on any piece of the notes
     * (assistant/eval/check_budget.py): digits 1 each, Latin letters and spaces 0.30, other punctuation 0.60,
     * Devanagari 0.45, other scripts 0.55.
     */
    fun estimateTokens(s: String): Int {
        var t = 0.0
        for (ch in s) t += when {
            ch in '0'..'9' -> 1.0
            ch.code < 0x0900 -> if (ch.isLetter() || ch == ' ') 0.30 else 0.60
            ch.code <= 0x097F -> 0.45
            else -> 0.55
        }
        return ceil(t).toInt() + 4
    }

    private fun label(c: Chunk) = buildString {
        append(c.title); append(" — "); append(c.head)
        if (!c.isAspiranNote) append(" (${c.source}, ${c.date})")
    }

    /**
     * The first [MAX_CHUNKS] chunks, trimmed so the notes block fits [budget]. Each piece gets an even share of what's
     * left, and a piece that needs less hands the rest on. Text is cut at a line or sentence end where there is one.
     */
    fun fit(chunks: List<Chunk>, budget: Int = NOTES_BUDGET): List<Chunk> {
        val picked = chunks.take(MAX_CHUNKS)
        var left = budget
        return picked.mapIndexedNotNull { i, c ->
            val share = left / (picked.size - i)
            val head = estimateTokens("[${i + 1}] ${label(c)}\n") + 2
            val room = share - head
            if (room < 40) return@mapIndexedNotNull null
            val text = trimTo(c.text, room)
            left -= head + estimateTokens(text)
            c.copy(text = text)
        }
    }

    /** [text] cut to about [tokens] estimated tokens, at the last line or sentence end in the second half, with "…". */
    fun trimTo(text: String, tokens: Int): String {
        if (estimateTokens(text) <= tokens) return text
        var lo = 0; var hi = text.length
        while (lo < hi) { val mid = (lo + hi + 1) / 2; if (estimateTokens(text.substring(0, mid)) + 1 <= tokens) lo = mid else hi = mid - 1 }
        val cut = text.substring(0, lo)
        val end = listOf(cut.lastIndexOf('\n'), cut.lastIndexOf(". "), cut.lastIndexOf("। "), cut.lastIndexOf('।')).max()
        val body = if (end >= cut.length / 2) cut.substring(0, end + 1) else cut
        return body.trimEnd() + "…"
    }

    fun notesBlock(chunks: List<Chunk>): String = chunks.mapIndexed { i, c -> "[${i + 1}] ${label(c)}\n${c.text}" }.joinToString("\n\n")

    fun userEnglishOrHindi(q: String, chunks: List<Chunk>, script: Script): String {
        val lang = if (script == Script.DEVANAGARI)
            "The question is in Hindi. Write the whole answer in Hindi (Devanagari). Not-found sentence: \"$NOT_FOUND_HI\""
        else
            "The question is in English. Write the whole answer in English only, even if some notes are in Hindi. Not-found sentence: \"$NOT_FOUND_EN\""
        return "NOTES:\n${notesBlock(chunks)}\n\nINSTRUCTIONS: $lang\n\nQUESTION: $q"
    }

    fun userOtherLanguage(q: String, qEnglish: String, chunks: List<Chunk>, lang: String): String =
        "NOTES:\n${notesBlock(chunks)}\n\nINSTRUCTIONS: The student asked in $lang. Answer in $lang ($lang script), in 1 to 3 short sentences, " +
            "using only facts stated in the notes. Do not add any detail that is not needed to answer. Write proper names and terms in $lang script followed by the English name in brackets, e.g. Belgrade → in $lang script (Belgrade). " +
            "If the notes do not answer it, say \"$NOT_FOUND_EN\" in $lang.\n\n" +
            "QUESTION ($lang): $q\nQUESTION (English): $qEnglish"

    /** True when the answer is the not-found reply in any language we prompt for. */
    fun isNotFound(answer: String): Boolean {
        val a = answer.lowercase()
        if ("source: not-found" in a || "source: not found" in a) return true
        if (answer.length < 200 && Regex("notes (do not|don't|does not) (contain|mention|cover|have)").containsMatchIn(a)) return true
        // "Aspiran" is sometimes written in the answer's own script; a short answer that says "not" and "notes" will do.
        val no = listOf("नहीं", "இல்லை", "లేదు", "নেই", "ಇಲ್ಲ", "નથી", "ലഭ്യമല്ല", "ਨਹੀਂ", "नाही")
        val notesWord = listOf("notes", "नोट्स", "टिप्पण", "ಟಿಪ್ಪಣಿ", "குறிப்பு", "నోట్స్", "নোট", "નોંધ", "ನೋಟ್ಸ್")
        if (answer.length < 160 && no.any { it in answer } && notesWord.any { it in a }) return true
        return "not in your aspiran notes" in a || "नोट्स में नहीं" in answer ||
            ("aspiran" in a && answer.length < 120 && listOf("नहीं", "இல்லை", "లేదు", "নেই", "ನಲ್ಲಿ ಇಲ್ಲ", "ಇಲ್ಲ", "નથી", "ലഭ്യമല്ല", "ਨਹੀਂ").any { it in answer })
    }

    private val SOURCE_LINE = Regex("""(?im)^\s*\(?\s*(source|sources|स्रोत)\s*:.*$""")
    private val SOURCE_TAIL = Regex("""(?i)\s*\(?\s*(source|sources|स्रोत)\s*:[^\n]*$""")

    /** The answer as shown: the model's "Source: …" line goes, since the sources show as cards under it. */
    fun display(answer: String): String = answer.replace(SOURCE_LINE, "").replace(SOURCE_TAIL, "").trim()

    /** The chunks the answer cites as [n] or by title; all of them when it names none. */
    fun cited(answer: String, chunks: List<Chunk>): List<Chunk> {
        val nums = Regex("""\[(\d)]""").findAll(answer).mapNotNull { it.groupValues[1].toIntOrNull() }.toSet()
        val byNum = chunks.filterIndexed { i, _ -> (i + 1) in nums }
        val byTitle = chunks.filter { it.title.length > 6 && answer.contains(it.title, ignoreCase = true) }
        val hit = (byNum + byTitle).distinct()
        return (hit.ifEmpty { chunks }).distinctBy { it.note }
    }
}
