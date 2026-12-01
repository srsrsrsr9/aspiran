package com.upscpods.app.data

import java.security.MessageDigest

/** What the Plus page says under the Buy button. */
enum class PlayNote(private val en: String, private val hi: String) {
    PENDING("Your payment is pending with Google Play. Plus opens once it goes through.", "आपका भुगतान Google Play पर अभी पूरा नहीं हुआ है। पूरा होते ही Plus खुल जाएगा।"),
    DONE("Plus is on for a year. Thank you.", "Plus एक साल के लिए खुल गया है। धन्यवाद।"),
    UNCONFIRMED("We couldn't confirm the purchase yet. We'll check again when you open the app. If it can't be confirmed, Google Play returns the money by itself.",
        "ख़रीद की पुष्टि अभी नहीं हो सकी। ऐप खोलने पर हम फिर देखेंगे। पुष्टि न हो सकी तो Google Play पैसे ख़ुद लौटा देगा।"),
    REFUSED("This purchase can't be used on this account. If it was made for another Aspiran account, sign in with that one.",
        "यह ख़रीद इस खाते पर नहीं चल सकती। अगर दूसरे Aspiran खाते के लिए थी, तो उसी से साइन इन करें।"),
    OTHER_ACCOUNT("This phone's Google Play has a purchase made for another Aspiran account. Sign in with that one to finish it.",
        "इस फ़ोन के Google Play पर दूसरे Aspiran खाते की ख़रीद है। उसे पूरा करने के लिए उसी खाते से साइन इन करें।"),
    SIGN_IN("Sign in first, so Plus opens on your account.", "पहले साइन इन करें, ताकि Plus आपके खाते पर खुले।"),
    NOT_FOUND("Plus isn't on sale in Google Play for this account yet. Nothing was charged.", "इस खाते के लिए Plus अभी Google Play पर नहीं मिल रहा। कोई पैसा नहीं कटा।"),
    NO_PLAY("Google Play purchases aren't available on this phone. Check that the Play Store is up to date and signed in.",
        "इस फ़ोन पर Google Play से ख़रीद नहीं हो सकती। देखें कि Play Store अपडेट और साइन इन है।"),
    OFFLINE("Google Play isn't reachable just now. Try again in a minute.", "Google Play से अभी संपर्क नहीं हो रहा। एक मिनट बाद फिर कोशिश करें।"),
    FAILED("The purchase didn't go through.", "ख़रीद पूरी नहीं हुई।");

    fun text(hindi: Boolean) = if (hindi) hi else en
}

/** The server's answer about one purchase (POST /plus/play/verify): the HTTP code (0 when unreachable) and its status. */
class PlayAnswer(val code: Int, val status: String?)

/** The decisions in [PlayBilling], kept apart from Google's library so they can be tested. */
object PlayRules {
    /** Google's response and purchase-state codes (BillingResponseCode, Purchase.PurchaseState). */
    const val OK = 0
    const val USER_CANCELED = 1
    const val SERVICE_UNAVAILABLE = 2
    const val BILLING_UNAVAILABLE = 3
    const val ITEM_UNAVAILABLE = 4
    const val ITEM_ALREADY_OWNED = 7
    const val ITEM_NOT_OWNED = 8
    const val NETWORK_ERROR = 12
    const val SERVICE_DISCONNECTED = -1
    const val FEATURE_NOT_SUPPORTED = -2
    const val PURCHASED = 1
    const val PENDING = 2

    /** Every switch, and someone signed in to give Plus to. With any of them off no billing connection is ever made. */
    fun mayRun(built: Boolean, plus: Boolean, playBilling: Boolean, serverReady: Boolean, account: String?) =
        built && plus && playBilling && serverReady && !account.isNullOrBlank()

    /** The Buy button: the above, for someone known not to have Plus. */
    fun mayBuy(mayRun: Boolean, member: Boolean?) = mayRun && member == false

    /**
     * Whether WhatsApp and the free-trial wording may show on the Plus screens (owner, 1 Dec 2026): as ever while Play
     * Billing is off, nowhere while it's on. It looks only at the build and the server, never at the Buy button, so a
     * failed product lookup or a member's account changes nothing. [serverReady] null: the server hasn't said yet, so
     * with both flags on it stays hidden.
     */
    fun contactShows(built: Boolean, plus: Boolean, playBilling: Boolean, serverReady: Boolean?) =
        !(built && plus && playBilling && serverReady != false)

    enum class Step { IGNORE, PENDING, OTHER_ACCOUNT, CONFIRM }

    /** What to do with a purchase Play reports. [boughtFor] is the account hash it was bought with; none in older or promo ones. */
    fun step(ours: Boolean, state: Int, boughtFor: String?, account: String?): Step = when {
        !ours -> Step.IGNORE
        account.isNullOrBlank() -> Step.IGNORE
        !boughtFor.isNullOrBlank() && boughtFor != hash(account) -> Step.OTHER_ACCOUNT
        state == PENDING -> Step.PENDING
        state == PURCHASED -> Step.CONFIRM
        else -> Step.IGNORE
    }

    enum class Verdict { GRANTED, PENDING, REFUSED, RETRY }

    /** Only "granted" opens Plus. A refusal is final; anything that might pass later is retried. */
    fun verdict(a: PlayAnswer): Verdict = when {
        a.code == 200 && a.status == "granted" -> Verdict.GRANTED
        a.code == 200 && a.status == "pending" -> Verdict.PENDING
        a.code == 400 || a.code == 409 -> Verdict.REFUSED
        else -> Verdict.RETRY
    }

    /** The line for a response that isn't OK. A cancelled purchase says nothing: the person chose it. */
    fun note(code: Int): PlayNote? = when (code) {
        OK, USER_CANCELED -> null
        ITEM_UNAVAILABLE -> PlayNote.NOT_FOUND
        BILLING_UNAVAILABLE, FEATURE_NOT_SUPPORTED -> PlayNote.NO_PLAY
        SERVICE_UNAVAILABLE, SERVICE_DISCONNECTED, NETWORK_ERROR -> PlayNote.OFFLINE
        else -> PlayNote.FAILED
    }

    /** Consumed, or already was. */
    fun consumed(code: Int) = code == OK || code == ITEM_NOT_OWNED

    /** Google's own price wins over ours wherever a price shows. */
    fun price(google: String?, ours: String) = google?.takeIf { it.isNotBlank() } ?: ours

    /** The server compares this with the account id Google holds (server play.ts). */
    fun hash(s: String) = MessageDigest.getInstance("SHA-256").digest(s.toByteArray()).joinToString("") { "%02x".format(it) }
}
