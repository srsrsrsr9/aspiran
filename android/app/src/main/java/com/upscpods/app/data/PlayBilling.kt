package com.upscpods.app.data

import android.app.Activity
import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClient.BillingResponseCode
import com.android.billingclient.api.BillingClient.ProductType
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.ConsumeParams
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import com.upscpods.app.BuildConfig
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlin.coroutines.resume

/**
 * Google Play Billing for Plus (server play.ts): in the build, and asleep. A year of Plus is the one-time product
 * "plus_yearly" (₹3,999, set in Play Console), like the year on the web: no auto-renewal.
 *
 * All needed before anything starts ([PlayRules.mayRun]): this build ([built]; -Pupsc.playBilling=false leaves it out),
 * the server's "play_billing" flag (with "plus"), its Play check being set up (/plus/status play.ready), and someone
 * signed in. Until then Google's client isn't even created and the Plus page is as before.
 *
 * The flow: connect, look up plus_yearly, open Play's purchase sheet with the SHA-256 of the member id as the
 * obfuscated account id, then send the purchase token to the server. Only once the server says "granted" is the
 * purchase consumed (consuming acknowledges it too, and lets the same Google account buy the next year). A purchase
 * the server hasn't confirmed is left alone: [resume] tries it again each time the app opens, and Play refunds it by
 * itself after 3 days (3 minutes for a test purchase) if it's never acknowledged.
 */
class PlayBilling(context: Context, private val community: Community, private val account: () -> String?) : PurchasesUpdatedListener {
    companion object {
        const val PRODUCT = "plus_yearly"
        /** The build switch: a build made without it never starts a purchase, whatever the server says. */
        val built get() = BuildConfig.PLAY_BILLING
        /** Google's own price, once asked; null otherwise. Every price in the app shows it instead of ours when it's here. */
        var price by mutableStateOf<String?>(null); private set
        /** The server's two flags (data/AppConfig.kt) and its Play check (null until it has said), for [contactShows]. */
        var plusFlag by mutableStateOf(false)
        var playFlag by mutableStateOf(false)
        var serverReady by mutableStateOf<Boolean?>(null)
        val contactShows get() = PlayRules.contactShows(built, plusFlag, playFlag, serverReady)
    }

    /** The main switch, from [PlayRules.mayRun]. Off closes the connection. */
    var on = false
        set(v) { field = v; if (!v) { client?.endConnection(); client = null; busy = false; price = null; note = null } }
    var busy by mutableStateOf(false); private set
    /** One line for the Plus page. */
    var note by mutableStateOf<PlayNote?>(null); private set
    /** Called once the server has granted the year to the account still signed in. */
    var onGranted: () -> Unit = {}

    private val app = context.applicationContext
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    /** One purchase is confirmed at a time: the sheet's answer and [resume] can arrive together. */
    private val lock = Mutex()
    private var client: BillingClient? = null

    /** Opens Play's purchase sheet for a year of Plus. */
    fun buy(activity: Activity) {
        if (!on || busy) return
        busy = true; note = null
        scope.launch {
            val failed = prepareAndLaunch(activity)
            if (failed != null) { busy = false; note = failed }
        }
    }

    /** Null when Play's sheet opened (its answer comes to [onPurchasesUpdated]) or an unfinished purchase was dealt with. */
    private suspend fun prepareAndLaunch(activity: Activity): PlayNote? {
        val code = connect()
        if (code != BillingResponseCode.OK) return PlayRules.note(code) ?: PlayNote.OFFLINE
        // Bought already and not finished: finish that one rather than ask for money again.
        val held = purchases().filter { PRODUCT in it.products }
        if (held.isNotEmpty()) { confirmAll(held); busy = false; return null }
        val found = details()
        val details = found.second ?: return found.first
        val buyer = account()?.takeIf { it.isNotBlank() } ?: return PlayNote.SIGN_IN
        val params = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(details).build()))
            .setObfuscatedAccountId(PlayRules.hash(buyer))
            .build()
        val r = client?.launchBillingFlow(activity, params)?.responseCode ?: return PlayNote.OFFLINE
        if (r == BillingResponseCode.ITEM_ALREADY_OWNED) { confirmAll(purchases()); busy = false; return null }
        // A cancelled launch says nothing, but the button must come back.
        if (r == BillingResponseCode.USER_CANCELED) busy = false
        return PlayRules.note(r)
    }

    /** On opening the app, coming back to it, and switching on: Google's price, and any purchase still unfinished. */
    fun resume() {
        if (!on) return
        scope.launch {
            if (connect() != BillingResponseCode.OK) return@launch
            confirmAll(purchases())
            if (on && price == null) details()
        }
    }

    fun close() { on = false }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) {
        // Off the main thread on some Play versions; state changes belong on it.
        scope.launch {
            when (result.responseCode) {
                BillingResponseCode.OK -> confirmAll(purchases.orEmpty())
                BillingResponseCode.ITEM_ALREADY_OWNED -> confirmAll(purchases())
                else -> note = PlayRules.note(result.responseCode)
            }
            busy = false
        }
    }

    private suspend fun confirmAll(list: List<Purchase>) = lock.withLock { list.forEach { confirm(it) } }

    /** Only the server's "granted" counts; then the purchase is consumed. A failed answer is tried again at once, then at the next [resume]. */
    private suspend fun confirm(p: Purchase) {
        val who = account()
        when (PlayRules.step(PRODUCT in p.products, p.purchaseState, p.accountIdentifiers?.obfuscatedAccountId, who)) {
            PlayRules.Step.IGNORE -> return
            PlayRules.Step.PENDING -> { note = PlayNote.PENDING; return }
            PlayRules.Step.OTHER_ACCOUNT -> { note = PlayNote.OTHER_ACCOUNT; return }
            PlayRules.Step.CONFIRM -> Unit
        }
        for (wait in longArrayOf(0, 3_000, 10_000)) {
            delay(wait)
            if (!on || account() != who) return
            when (PlayRules.verdict(community.playVerify(who!!, p.purchaseToken, PRODUCT))) {
                PlayRules.Verdict.GRANTED -> {
                    consume(p.purchaseToken)
                    if (account() == who) { note = PlayNote.DONE; onGranted() }
                    return
                }
                PlayRules.Verdict.PENDING -> { note = PlayNote.PENDING; return }
                PlayRules.Verdict.REFUSED -> { note = PlayNote.REFUSED; return }
                PlayRules.Verdict.RETRY -> note = PlayNote.UNCONFIRMED
            }
        }
    }

    /** Google's response code. The client is made here, the first time, and only while [on]. */
    private suspend fun connect(): Int {
        if (!on) return BillingResponseCode.SERVICE_DISCONNECTED
        val c = client ?: BillingClient.newBuilder(app).setListener(this)
            .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
            .build().also { client = it }
        if (c.isReady) return BillingResponseCode.OK
        return suspendCancellableCoroutine { k ->
            c.startConnection(object : BillingClientStateListener {
                override fun onBillingSetupFinished(result: BillingResult) { if (k.isActive) k.resume(result.responseCode) }
                override fun onBillingServiceDisconnected() { if (k.isActive) k.resume(BillingResponseCode.SERVICE_DISCONNECTED) }
            })
        }
    }

    /** The product with Google's price, or why there isn't one. */
    private suspend fun details(): Pair<PlayNote, ProductDetails?> {
        val c = client ?: return PlayNote.OFFLINE to null
        val product = QueryProductDetailsParams.Product.newBuilder().setProductId(PRODUCT).setProductType(ProductType.INAPP).build()
        val (code, d) = suspendCancellableCoroutine<Pair<Int, ProductDetails?>> { k ->
            c.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(listOf(product)).build()) { r, found ->
                if (k.isActive) k.resume(r.responseCode to found.productDetailsList.firstOrNull())
            }
        }
        if (on) d?.oneTimePurchaseOfferDetails?.formattedPrice?.let { price = it }
        return (PlayRules.note(code) ?: PlayNote.NOT_FOUND) to d
    }

    private suspend fun purchases(): List<Purchase> {
        val c = client ?: return emptyList()
        return suspendCancellableCoroutine { k ->
            c.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(ProductType.INAPP).build()) { r, list ->
                if (k.isActive) k.resume(if (r.responseCode == BillingResponseCode.OK) list else emptyList())
            }
        }
    }

    /** Tried three times; if it still fails, the next [resume] gets "granted" again for the same purchase and consumes it. */
    private suspend fun consume(token: String) {
        for (wait in longArrayOf(0, 2_000, 5_000)) {
            delay(wait)
            val c = client ?: return
            val code = suspendCancellableCoroutine<Int> { k ->
                c.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(token).build()) { r, _ -> if (k.isActive) k.resume(r.responseCode) }
            }
            if (PlayRules.consumed(code)) return
        }
    }
}
