package com.upscpods.app.data

import com.android.billingclient.api.BillingClient.BillingResponseCode
import com.android.billingclient.api.Purchase.PurchaseState
import com.upscpods.app.BuildConfig
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Play Billing's decisions. A real purchase needs Google and can't be tested here. */
class PlayRulesTest {
    private val me = "member-0123456789abcdef"
    private val mine = PlayRules.hash(me)

    @Test fun `the build carries it`() = assertTrue(BuildConfig.PLAY_BILLING)

    @Test fun `asleep unless every switch is on`() {
        for (bits in 0 until 32) {
            fun b(i: Int) = bits shr i and 1 == 1
            assertEquals(bits == 31, PlayRules.mayRun(b(0), b(1), b(2), b(3), if (b(4)) me else null))
        }
        assertFalse(PlayRules.mayRun(true, true, true, true, ""))
    }

    @Test fun `buy only for someone known not to have Plus`() {
        assertTrue(PlayRules.mayBuy(true, false))
        assertFalse(PlayRules.mayBuy(true, true))
        assertFalse(PlayRules.mayBuy(true, null))
        assertFalse(PlayRules.mayBuy(false, false))
    }

    @Test fun `WhatsApp shows only while billing is off`() {
        for (bits in 0 until 8) for (ready in listOf(true, false, null)) {
            fun b(i: Int) = bits shr i and 1 == 1
            // Hidden with all three on, also while the server's Play check is still unknown; shown otherwise.
            assertEquals(!(bits == 7 && ready != false), PlayRules.contactShows(b(0), b(1), b(2), ready))
        }
    }

    @Test fun `an older or silent server is off`() {
        assertFalse(PlusStatus().playReady)
        assertFalse(PlusStatus(play = PlayInfo(on = true, ready = false)).playReady)
        assertFalse(PlusStatus(play = PlayInfo(on = false, ready = true)).playReady)
        assertTrue(PlusStatus(play = PlayInfo(on = true, ready = true)).playReady)
    }

    @Test fun `what to do with a purchase`() {
        assertEquals(PlayRules.Step.CONFIRM, PlayRules.step(true, PlayRules.PURCHASED, mine, me))
        assertEquals(PlayRules.Step.CONFIRM, PlayRules.step(true, PlayRules.PURCHASED, null, me))
        assertEquals(PlayRules.Step.PENDING, PlayRules.step(true, PlayRules.PENDING, mine, me))
        assertEquals(PlayRules.Step.IGNORE, PlayRules.step(true, 0, mine, me))
        assertEquals(PlayRules.Step.IGNORE, PlayRules.step(false, PlayRules.PURCHASED, mine, me))
    }

    @Test fun `a switched or signed-out account never gets it`() {
        assertEquals(PlayRules.Step.OTHER_ACCOUNT, PlayRules.step(true, PlayRules.PURCHASED, mine, "someone-else-00000"))
        assertEquals(PlayRules.Step.OTHER_ACCOUNT, PlayRules.step(true, PlayRules.PENDING, mine, "someone-else-00000"))
        assertEquals(PlayRules.Step.IGNORE, PlayRules.step(true, PlayRules.PURCHASED, mine, null))
    }

    @Test fun `only granted opens Plus`() {
        assertEquals(PlayRules.Verdict.GRANTED, PlayRules.verdict(PlayAnswer(200, "granted")))
        assertEquals(PlayRules.Verdict.PENDING, PlayRules.verdict(PlayAnswer(200, "pending")))
        for (c in listOf(400, 409)) assertEquals(PlayRules.Verdict.REFUSED, PlayRules.verdict(PlayAnswer(c, "granted")))
        for (c in listOf(0, 401, 403, 404, 429, 500, 502, 503)) assertEquals(PlayRules.Verdict.RETRY, PlayRules.verdict(PlayAnswer(c, null)))
        assertEquals(PlayRules.Verdict.RETRY, PlayRules.verdict(PlayAnswer(200, null)))
    }

    @Test fun `plain messages`() {
        assertNull(PlayRules.note(BillingResponseCode.OK))
        assertNull(PlayRules.note(BillingResponseCode.USER_CANCELED))
        assertEquals(PlayNote.NOT_FOUND, PlayRules.note(BillingResponseCode.ITEM_UNAVAILABLE))
        assertEquals(PlayNote.NO_PLAY, PlayRules.note(BillingResponseCode.BILLING_UNAVAILABLE))
        assertEquals(PlayNote.OFFLINE, PlayRules.note(BillingResponseCode.NETWORK_ERROR))
        assertEquals(PlayNote.OFFLINE, PlayRules.note(BillingResponseCode.SERVICE_DISCONNECTED))
        assertEquals(PlayNote.FAILED, PlayRules.note(BillingResponseCode.ERROR))
        PlayNote.entries.forEach { assertTrue(it.text(false).isNotBlank()); assertNotEquals(it.text(false), it.text(true)) }
    }

    @Test fun `consumed or already was`() {
        assertTrue(PlayRules.consumed(BillingResponseCode.OK))
        assertTrue(PlayRules.consumed(BillingResponseCode.ITEM_NOT_OWNED))
        assertFalse(PlayRules.consumed(BillingResponseCode.NETWORK_ERROR))
    }

    @Test fun `our codes are Google's`() {
        assertEquals(BillingResponseCode.OK, PlayRules.OK)
        assertEquals(BillingResponseCode.USER_CANCELED, PlayRules.USER_CANCELED)
        assertEquals(BillingResponseCode.SERVICE_UNAVAILABLE, PlayRules.SERVICE_UNAVAILABLE)
        assertEquals(BillingResponseCode.BILLING_UNAVAILABLE, PlayRules.BILLING_UNAVAILABLE)
        assertEquals(BillingResponseCode.ITEM_UNAVAILABLE, PlayRules.ITEM_UNAVAILABLE)
        assertEquals(BillingResponseCode.ITEM_ALREADY_OWNED, PlayRules.ITEM_ALREADY_OWNED)
        assertEquals(BillingResponseCode.ITEM_NOT_OWNED, PlayRules.ITEM_NOT_OWNED)
        assertEquals(BillingResponseCode.NETWORK_ERROR, PlayRules.NETWORK_ERROR)
        assertEquals(BillingResponseCode.SERVICE_DISCONNECTED, PlayRules.SERVICE_DISCONNECTED)
        assertEquals(BillingResponseCode.FEATURE_NOT_SUPPORTED, PlayRules.FEATURE_NOT_SUPPORTED)
        assertEquals(PurchaseState.PURCHASED, PlayRules.PURCHASED)
        assertEquals(PurchaseState.PENDING, PlayRules.PENDING)
    }

    @Test fun `Google's price wins, ours when it says nothing`() {
        assertEquals("₹4,499.00", PlayRules.price("₹4,499.00", "₹3,999"))
        assertEquals("₹3,999", PlayRules.price(null, "₹3,999"))
        assertEquals("₹3,999", PlayRules.price("", "₹3,999"))
    }

    @Test fun `the account id is the SHA-256 the server makes`() =
        assertEquals("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", PlayRules.hash("abc"))
}
