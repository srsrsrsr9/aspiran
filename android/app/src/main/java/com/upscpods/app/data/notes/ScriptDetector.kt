package com.upscpods.app.data.notes

/** Which language a question is in, told apart mainly by script. Devanagari is split into Hindi and Marathi by word markers. */
enum class Script(val languageName: String) {
    LATIN("English"), DEVANAGARI("Hindi"), MARATHI("Marathi"), TAMIL("Tamil"), TELUGU("Telugu"), BENGALI("Bengali"),
    GUJARATI("Gujarati"), KANNADA("Kannada"), MALAYALAM("Malayalam"), PUNJABI("Punjabi"), ODIA("Odia");

    /** English and Hindi questions search the notes directly; others are translated to English first. */
    val translateFirst: Boolean get() = this != LATIN && this != DEVANAGARI
}

object ScriptDetector {
    private val ranges = listOf(
        Script.TAMIL to (0x0B80..0x0BFF), Script.TELUGU to (0x0C00..0x0C7F), Script.BENGALI to (0x0980..0x09FF),
        Script.GUJARATI to (0x0A80..0x0AFF), Script.KANNADA to (0x0C80..0x0CFF), Script.MALAYALAM to (0x0D00..0x0D7F),
        Script.PUNJABI to (0x0A00..0x0A7F), Script.ODIA to (0x0B00..0x0B7F), Script.DEVANAGARI to (0x0900..0x097F),
    )

    fun detect(text: String): Script {
        var best = Script.LATIN; var bestCount = 0
        for ((script, range) in ranges) {
            val c = text.count { it.code in range }
            if (c > bestCount) { best = script; bestCount = c }
        }
        return if (best == Script.DEVANAGARI && looksMarathi(text)) Script.MARATHI else best
    }

    /** Marathi uses the Devanagari script too. These letters and words are common in Marathi and rare in Hindi. */
    private val marathiWords = setOf("आणि", "आहे", "आहेत", "कोणत्या", "कोणता", "कोणती", "कोणते", "कुठे", "केव्हा", "झाले", "झाली", "झाला",
        "मध्ये", "काय", "कसे", "किती", "त्यांचे", "त्याचे", "आपल्या", "नाही", "म्हणजे", "साठी")
    fun looksMarathi(text: String): Boolean {
        if ('ळ' in text) return true
        val words = text.split(Regex("[\\s?।,.!]+")).filter { it.isNotEmpty() }
        return words.count { it in marathiWords || it.endsWith("च्या") || it.endsWith("ांनी") } >= 1
    }

    /** Rough check for romanised Hindi ("Hinglish") typed in Latin letters. */
    private val hinglishWords = setOf("kya", "kab", "kahan", "kaun", "kitne", "kitna", "hai", "hain", "tha", "thi", "ki", "ka", "ke", "mein", "ne", "aur", "hui", "hota", "jata", "kis", "kyun", "kaise")
    fun looksHinglish(text: String): Boolean {
        val words = text.lowercase().split(Regex("[^a-z]+")).filter { it.isNotEmpty() }
        if (words.isEmpty()) return false
        return words.count { it in hinglishWords } >= maxOf(2, words.size / 5)
    }
}
