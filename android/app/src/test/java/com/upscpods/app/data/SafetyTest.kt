package com.upscpods.app.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SafetyTest {
    @Test fun blockHidesAndUnblockShows() {
        val b = BlockList().with("u_1", "Ravi")
        assertTrue("u_1" in b)
        assertFalse("u_2" in b)
        assertFalse("u_1" in b.without("u_1"))
    }

    @Test fun appVoicesCannotBeBlocked() {
        listOf("chotu", "system", "compare", "friend:meera", "").forEach { assertFalse(it in BlockList().with(it, "x")); assertFalse(BlockList.canBlock(it)) }
    }

    @Test fun survivesSaving() {
        val b = BlockList().with("u_1", "A\tB\nC").with("u_2", " ").with(BlockList.centreKey(" Asha R "), "Asha R")
        val r = BlockList.decode(b.encode())
        assertEquals(mapOf("u_1" to "A B C", "u_2" to "Someone", "centre:Asha R" to "Asha R"), r.people)
    }

    @Test fun badSavedTextIsIgnored() {
        assertTrue(BlockList.decode("").people.isEmpty())
        assertTrue(BlockList.decode("junk\n\tname").people.isEmpty())
    }

    @Test fun labelsClaimNoHumanChecker() {
        listOf(CardLabels.EN, CardLabels.HI).forEach { l ->
            listOf(l.written, l.notChecked, l.reported, l.checked("Aspiran (owner publish)", "1 Dec 2026")).forEach { s ->
                assertFalse(s, s.contains("editor", true) || s.contains("संपादक") || s.contains("owner") || s.contains("Checked"))
            }
        }
        assertFalse(Review(Check("x", "1 Dec")).line(false).contains("Checked"))
    }
}
