package com.upscpods.app.data.notes

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.LocalDate

/** Moved from the assistant module's LogicTest: scripts, search fusion, prompts and the feed reader. */
class NotesLogicTest {
    private fun c(id: Long, note: String, lang: String, src: String = "aspiran-notes", title: String = "t", text: String = "x") =
        Chunk(id, "k$id", note, lang, title, "h", text, src, if (src == "aspiran-notes") "" else "https://pib.gov.in/$id", "2026-12-05")

    @Test fun scripts() {
        assertEquals(Script.LATIN, ScriptDetector.detect("Who excavated Harappa?"))
        assertEquals(Script.DEVANAGARI, ScriptDetector.detect("संविधान सभा की पहली बैठक कब हुई थी?"))
        assertEquals(Script.MARATHI, ScriptDetector.detect("बुद्धांनी पहिले प्रवचन कुठे दिले आणि त्यांचे निधन कुठे झाले?"))
        assertEquals(Script.MARATHI, ScriptDetector.detect("अलिप्ततावादी चळवळीची स्थापना कोणत्या शिखर परिषदेत झाली?"))
        assertEquals(Script.DEVANAGARI, ScriptDetector.detect("बुद्ध ने पहला उपदेश कहाँ दिया और उनकी मृत्यु कहाँ हुई?"))
        assertEquals(Script.TAMIL, ScriptDetector.detect("மியான்மர் எல்லையை எந்தப் படை காக்கிறது?"))
        assertEquals(Script.TELUGU, ScriptDetector.detect("ఎనిమిదవ షెడ్యూల్‌లో ఎన్ని భాషలు ఉన్నాయి?"))
        assertEquals(Script.BENGALI, ScriptDetector.detect("কোন বাহিনী মায়ানমার সীমান্ত পাহারা দেয়?"))
        assertEquals(Script.GUJARATI, ScriptDetector.detect("આઠમી અનુસૂચિમાં કેટલી ભાષાઓ છે?"))
        assertEquals(Script.KANNADA, ScriptDetector.detect("ಎಂಟನೇ ಅನುಸೂಚಿಯಲ್ಲಿ ಎಷ್ಟು ಭಾಷೆಗಳಿವೆ?"))
        assertTrue(Script.MARATHI.translateFirst); assertTrue(Script.TAMIL.translateFirst); assertFalse(Script.DEVANAGARI.translateFirst)
    }

    @Test fun hinglish() {
        assertTrue(ScriptDetector.looksHinglish("Buddha ne pehla updesh kahan diya tha aur unki death kahan hui?"))
        assertFalse(ScriptDetector.looksHinglish("Who presided over the first session of the Congress?"))
    }

    @Test fun rrfAndLanguageFilter() {
        assertEquals(listOf(2L, 1L, 3L), Fusion.rrf(listOf(1L, 2L), listOf(2L, 3L)))
        val out = Fusion.filterLanguage(listOf(c(1, "a", "hi"), c(2, "a", "en"), c(3, "b", "en"), c(4, "feed", "en", "PIB")), "hi")
        assertEquals(listOf(1L, 3L, 4L), out.map { it.id }) // note b has no Hindi, so its English piece stays
    }

    @Test fun ftsQueryIsSafe() {
        assertEquals("\"who\" OR \"excavated\" OR \"harappa\"", Fusion.ftsQuery("Who excavated Harappa?"))
        assertNull(Fusion.ftsQuery("? !"))
        assertTrue(Fusion.ftsQuery("संविधान सभा की पहली बैठक")!!.contains("\"संविधान\""))
    }

    @Test fun notesFitTheBudget() {
        val long = (1..120).joinToString("\n") { "- Fact number $it about the Reserve Bank of India and its monetary policy committee." }
        val hindi = (1..80).joinToString("। ") { "भारतीय रिज़र्व बैंक की मौद्रिक नीति समिति का तथ्य संख्या $it" }
        val fitted = NotesPrompts.fit(listOf(c(1, "a", "en", text = long), c(2, "b", "hi", text = hindi), c(3, "c", "en", text = "Short."), c(4, "d", "en"), c(5, "e", "en")))
        assertEquals(4, fitted.size) // at most four pieces
        assertTrue(NotesPrompts.estimateTokens(NotesPrompts.notesBlock(fitted)) <= NotesPrompts.NOTES_BUDGET + 20)
        assertTrue(fitted[0].text.endsWith("…")); assertEquals("Short.", fitted[2].text)
        assertTrue(fitted[0].text.removeSuffix("…").endsWith("committee.")) // cut at a line end
        // A short set is left as it is.
        val small = listOf(c(1, "a", "en", text = "- NPA: overdue for more than 90 days."))
        assertEquals(small, NotesPrompts.fit(small))
    }

    @Test fun prompts() {
        val ch = listOf(c(1, "n", "en", title = "Banking in India", text = "- NPA: overdue for more than 90 days."))
        val p = NotesPrompts.userEnglishOrHindi("After how many days is a loan an NPA?", ch, Script.LATIN)
        assertTrue(p.contains("[1] Banking in India — h")); assertTrue(p.contains(NotesPrompts.NOT_FOUND_EN))
        val feed = NotesPrompts.notesBlock(listOf(c(9, "feed-pib-en", "en", "PIB", title = "Cabinet approves X")))
        assertTrue(feed.contains("(PIB, 2026-12-05)")); assertFalse(feed.contains("https://")) // links stay out of the prompt
        assertTrue(NotesPrompts.SYSTEM.startsWith("You are Chotu")); assertFalse(NotesPrompts.SYSTEM.contains("offline"))
        assertFalse(NotesPrompts.SYSTEM.contains(" AI"))
    }

    @Test fun notFound() {
        assertTrue(NotesPrompts.isNotFound("This is not in your Aspiran notes."))
        assertTrue(NotesPrompts.isNotFound("यह आपके Aspiran नोट्स में नहीं है।"))
        assertTrue(NotesPrompts.isNotFound("The notes do not contain the current repo rate set by the RBI's Monetary Policy Committee. Source: not-found"))
        assertTrue(NotesPrompts.isNotFound("ಈ ಮಾಹಿತಿಯು ನಿಮ್ಮ Aspiran ಟಿಪ್ಪಣಿಗಳಲ್ಲಿ ಇಲ್ಲ."))
        assertTrue(NotesPrompts.isNotFound("ಈ ಮಾಹಿತಿಯು ನಿಮ್ಮ ಅಸ್ಪ್ರಣ नोट्सಗಳಲ್ಲಿ ಇಲ್ಲ.")) // "Aspiran" in Kannada letters
        assertFalse(NotesPrompts.isNotFound("असम राइफ़ल्स म्यांमार सीमा की रक्षा करती है। यह नोट्स के अनुसार सही है, कोई संदेह नहीं।".repeat(3)))
        assertFalse(NotesPrompts.isNotFound("A loan becomes an NPA after 90 days. Source: Banking in India"))
    }

    @Test fun sourcesShowAsCardsNotText() {
        assertEquals("A loan becomes an NPA after 90 days.", NotesPrompts.display("A loan becomes an NPA after 90 days.\n\nSource: [2] Banking in India"))
        assertEquals("A loan becomes an NPA after 90 days.", NotesPrompts.display("A loan becomes an NPA after 90 days. Source: [2]"))
        assertEquals("ऋण 90 दिन बाद NPA बनता है।", NotesPrompts.display("ऋण 90 दिन बाद NPA बनता है।\nस्रोत: [1]"))
        val chunks = listOf(c(1, "a", "en", title = "Harappan civilisation"), c(2, "b", "en", title = "Banking in India"), c(3, "b", "hi", title = "भारत में बैंकिंग"))
        assertEquals(listOf("b"), NotesPrompts.cited("90 days. Source: [2]", chunks).map { it.note })
        assertEquals(listOf("a"), NotesPrompts.cited("… Source: Harappan civilisation — Key facts", chunks).map { it.note })
        assertEquals(listOf("a", "b"), NotesPrompts.cited("No citation here.", chunks).map { it.note }) // one card per note
    }

    @Test fun rss() {
        val xml = """<?xml version="1.0"?><rss><channel><title>PIB</title>
            <item><title>Cabinet approves &amp; notifies X</title><link>https://pib.gov.in/PressReleaseIframePage.aspx?PRID=1</link>
            <description><![CDATA[<p>Details here</p>]]></description><pubDate>Sat, 05 Dec 2026 10:00:00 +0530</pubDate></item>
            <item><title>No date item</title><link>https://pib.gov.in/x?PRID=2</link></item>
            <item><title></title><link>https://pib.gov.in/x?PRID=3</link></item></channel></rss>"""
        val items = RssParser.parse(xml, LocalDate.parse("2026-12-06"))
        assertEquals(2, items.size)
        assertEquals("Cabinet approves & notifies X", items[0].title)
        assertEquals("Details here", items[0].description)
        assertEquals("2026-12-05", items[0].date)
        assertEquals("2026-12-06", items[1].date)
    }
}
