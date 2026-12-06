package com.upscpods.app.data.notes

/**
 * Official feeds the phone reads itself, once a day, for Chotu's Prep answers. Government sources only; each URL was
 * checked on 5-6 December 2026 and returned RSS. The list with what was looked for and not found is in assistant/read.md.
 */
data class FeedSource(val id: String, val name: String, val url: String, val lang: String)

object FeedSources {
    val DEFAULT = listOf(
        FeedSource("pib-en", "PIB", "https://www.pib.gov.in/RssMain.aspx?ModId=6&Lang=1&Regid=3&reg=3", "en"),
        FeedSource("pib-hi", "PIB", "https://www.pib.gov.in/RssMain.aspx?ModId=6&Lang=2&Regid=3&reg=48", "hi"),
        FeedSource("rbi-press", "RBI", "https://www.rbi.org.in/pressreleases_rss.xml", "en"),
        FeedSource("rbi-notifications", "RBI", "https://www.rbi.org.in/notifications_rss.xml", "en"),
    )
}
