package com.upscpods.app.ui

import java.time.LocalDate
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** The Plus pieces' plain logic (ui/PlusWelcome.kt): the end date, the renew line, when the welcome shows. */
class PlusWelcomeTest {
    private fun plan(vararg kv: Pair<String, String>) = JsonObject(kv.associate { (k, v) -> k to JsonPrimitive(v) })

    @Test fun endDateIsTheIndianDay() {
        // 20:00 UTC on 4 Dec is 01:30 on 5 Dec in India.
        assertEquals(LocalDate.of(2027, 12, 5), plusEndDate(plan("endsAt" to "2027-12-04T20:00:00.000Z")))
        assertEquals(LocalDate.of(2027, 12, 4), plusEndDate(plan("endsAt" to "2027-12-04T10:00:00Z")))
        assertNull(plusEndDate(null))
        assertNull(plusEndDate(plan("endsAt" to "soon")))
        assertNull(plusEndDate(plan("plan" to "yearly")))
    }

    @Test fun untilInBothLanguages() {
        val d = LocalDate.of(2027, 12, 5)
        assertEquals("Until 5 Dec 2027", plusUntil(d, false))
        assertTrue(plusUntil(d, true).endsWith("2027 तक"))
        assertTrue(plusUntil(d, true).startsWith("5 "))
    }

    @Test fun renewLineFollowsTheSource() {
        assertEquals("Paid once. It doesn't renew by itself.", plusRenewLine("play", false))
        assertEquals("Paid once. It doesn't renew by itself.", plusRenewLine("cashfree", false))
        assertEquals("A gift. It doesn't renew by itself.", plusRenewLine("gift", false))
        assertEquals("A free trial. It doesn't renew by itself.", plusRenewLine("trial", false))
        assertEquals("It doesn't renew by itself.", plusRenewLine("scholarship", false))
        assertEquals("एक बार का भुगतान। यह अपने-आप रिन्यू नहीं होता।", plusRenewLine("play", true))
        assertEquals("plus", plusSource(plan("source" to "plus")))
    }

    @Test fun welcomeOnlyWhenItFits() {
        assertTrue(PlusWelcome.due(member = true, loading = false, seen = false, touring = false, resultWeek = false, account = "m1"))
        assertFalse(PlusWelcome.due(member = false, loading = false, seen = false, touring = false, resultWeek = false, account = "m1"))
        assertFalse(PlusWelcome.due(member = true, loading = true, seen = false, touring = false, resultWeek = false, account = "m1"))
        assertFalse(PlusWelcome.due(member = true, loading = false, seen = true, touring = false, resultWeek = false, account = "m1"))
        assertFalse(PlusWelcome.due(member = true, loading = false, seen = false, touring = true, resultWeek = false, account = "m1"))
        assertFalse(PlusWelcome.due(member = true, loading = false, seen = false, touring = false, resultWeek = true, account = "m1"))
        assertFalse(PlusWelcome.due(member = true, loading = false, seen = false, touring = false, resultWeek = false, account = null))
    }

    @Test fun perksHaveBothLanguagesAndJeetuOnlyWhenOn() {
        PlusPerk.entries.forEach { p ->
            assertTrue(p.en.isNotBlank() && p.hi.isNotBlank() && p.enLine.isNotBlank() && p.hiLine.isNotBlank())
            assertTrue("Hindi line for ${p.name}", p.hiLine.any { it in 'ऀ'..'ॿ' })
        }
        assertTrue(PlusPerk.JEETU in PlusPerk.shown(true))
        assertFalse(PlusPerk.JEETU in PlusPerk.shown(false))
    }
}
