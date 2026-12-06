package com.upscpods.app.data.notes

import java.time.LocalDate
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter
import java.util.Locale

data class FeedItem(val title: String, val link: String, val description: String, val date: String)

/**
 * Small, dependency-free RSS 2.0 reader. Government feeds are simple and sometimes slightly
 * malformed, so this reads <item> blocks leniently instead of using a strict XML parser.
 */
object RssParser {
    private val item = Regex("<item\\b[^>]*>(.*?)</item>", setOf(RegexOption.DOT_MATCHES_ALL, RegexOption.IGNORE_CASE))
    private fun tag(block: String, name: String): String {
        val m = Regex("<$name\\b[^>]*>(.*?)</$name>", setOf(RegexOption.DOT_MATCHES_ALL, RegexOption.IGNORE_CASE)).find(block) ?: return ""
        return clean(m.groupValues[1])
    }
    fun clean(s: String): String = s.replace(Regex("<!\\[CDATA\\[(.*?)]]>", RegexOption.DOT_MATCHES_ALL), "$1")
        .replace(Regex("<[^>]+>"), " ")
        .replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">").replace("&quot;", "\"").replace("&#39;", "'").replace("&nbsp;", " ")
        .replace(Regex("\\s+"), " ").trim()

    fun parse(xml: String, today: LocalDate = LocalDate.now()): List<FeedItem> = item.findAll(xml).mapNotNull { m ->
        val b = m.groupValues[1]
        val title = tag(b, "title"); val link = tag(b, "link")
        if (title.isEmpty() || link.isEmpty()) null
        else FeedItem(title, link, tag(b, "description"), isoDate(tag(b, "pubDate")) ?: today.toString())
    }.toList()

    /** RFC 822 dates as used by RSS ("Sat, 05 Dec 2026 10:00:00 +0530") to YYYY-MM-DD. */
    fun isoDate(s: String): String? = if (s.isBlank()) null else runCatching {
        ZonedDateTime.parse(s.trim(), DateTimeFormatter.RFC_1123_DATE_TIME.withLocale(Locale.ENGLISH)).toLocalDate().toString()
    }.getOrNull()
}
