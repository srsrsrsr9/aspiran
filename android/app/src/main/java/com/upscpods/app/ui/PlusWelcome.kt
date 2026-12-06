package com.upscpods.app.ui

import android.content.Context
import android.view.HapticFeedbackConstants
import androidx.activity.compose.BackHandler
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.upscpods.app.Brand
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale
import kotlin.math.PI
import kotlin.math.sin
import kotlin.random.Random
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive

// Plus that feels like Plus (owner, 5 Dec 2026: "after buying Plus nothing visibly changes"). A one-time "Welcome to
// Plus" moment, then a quiet gold identity: the pill in the tab headers, Chotu's gilded rim, the Me card and the
// member's own Plus page. Gold only ever means "you have Plus". No sound; reduced motion shows everything at once.

/** Where a Plus perk opens. NONE: nothing to open (it works in the background). */
enum class PerkGo { MOCKS, INSIGHTS, REVISE, WEEKLY, COMPILE, STUDIO, CHOTU, JEETU, CA, NONE }

/**
 * What Plus adds, from "See what Plus adds" (PrepScreens PlusShowcase and PLAN_ROWS) and the Plus gates in the app
 * (current-affairs scenes, Chotu on the phone, Jeetu, the study profile). One line each, English
 * and Hindi.
 */
enum class PlusPerk(val icon: String, val en: String, val hi: String, val enLine: String, val hiLine: String, val go: PerkGo) {
    MOCKS("📝", "Every mock paper", "हर मॉक पेपर", "All the full papers, not one a month", "सारे पूरे पेपर, महीने में सिर्फ़ एक नहीं", PerkGo.MOCKS),
    INSIGHTS("📊", "Mock insights", "मॉक इनसाइट्स", "Every paper broken down by topic, with your trend", "हर पेपर का विषयवार हिसाब, आपके ट्रेंड के साथ", PerkGo.INSIGHTS),
    REVISE("🔁", "Revise my misses", "मेरी ग़लतियाँ दोहराएँ", "Every question you got wrong, any time", "हर ग़लत सवाल, जब चाहें", PerkGo.REVISE),
    WEEKLY("☕", "Weekly Chai test", "हफ़्ते का Chai टेस्ट", "The week's current affairs as one test", "पूरे हफ़्ते के करेंट अफ़ेयर्स, एक टेस्ट में", PerkGo.WEEKLY),
    COMPILE("📚", "Monthly compilation", "महीने का संकलन", "The month's Chai questions by topic, to keep", "महीने के Chai सवाल विषय के हिसाब से, रखने के लिए", PerkGo.COMPILE),
    SCENES("🎬", "Every current-affairs scene", "करेंट अफ़ेयर्स का हर दृश्य", "The whole Sunday story, not just the first scene", "रविवार की पूरी कहानी, सिर्फ़ पहला दृश्य नहीं", PerkGo.CA),
    ANSWERS("🖊", "Answer feedback, no limit", "उत्तर पर फ़ीडबैक, बिना सीमा", "Deeper feedback on every answer you write", "आपके हर उत्तर पर गहरा फ़ीडबैक", PerkGo.STUDIO),
    CHOTU("💬", "${Brand.MASCOT_SHORT}, 100 a day", "${Brand.MASCOT_SHORT}, दिन में 100 बार", "Up to 100 conversations a day, not 15", "दिन में 15 नहीं, 100 तक बातचीत", PerkGo.CHOTU),
    PHONE("📱", "${Brand.MASCOT_SHORT} on your phone", "आपके फ़ोन पर ${Brand.MASCOT_SHORT}", "Download once, then ask without internet", "एक बार डाउनलोड करें, फिर बिना इंटरनेट पूछें", PerkGo.CHOTU),
    JEETU("🧭", "Jeetu, your method coach", "Jeetu, आपके तरीक़े के कोच", "Ask how to study, not just what", "क्या पढ़ें ही नहीं, कैसे पढ़ें भी पूछें", PerkGo.JEETU),
    PROFILE("🧩", "Your study profile", "आपकी स्टडी प्रोफ़ाइल", "${Brand.MASCOT_SHORT} remembers how you study, from your practice and chats", "${Brand.MASCOT_SHORT} आपके अभ्यास और बातचीत से याद रखता है कि आप कैसे पढ़ते हैं", PerkGo.NONE);

    fun title(hindi: Boolean) = if (hindi) hi else en
    fun line(hindi: Boolean) = if (hindi) hiLine else enLine

    companion object {
        /** The perks to show: Jeetu only while he's switched on. */
        fun shown(jeetuOn: Boolean): List<PlusPerk> = entries.filter { it != JEETU || jeetuOn }
    }
}

private val IST: ZoneId = ZoneId.of("Asia/Kolkata")

/** The last day of the member's Plus, from /plus/status's plan (server plus.ts: endsAt, an ISO time). Null when unknown. */
fun plusEndDate(plan: JsonObject?): LocalDate? =
    (plan?.get("endsAt") as? JsonPrimitive)?.takeIf { it.isString }?.content
        ?.let { runCatching { Instant.parse(it).atZone(IST).toLocalDate() }.getOrNull() }

/** How the member got Plus (play, cashfree, gift, trial, ...), or null. */
fun plusSource(plan: JsonObject?): String? = (plan?.get("source") as? JsonPrimitive)?.takeIf { it.isString }?.content

/** "5 Dec 2027" or "5 दिसंबर 2027". */
fun plusDate(d: LocalDate, hindi: Boolean): String =
    if (hindi) d.format(DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.forLanguageTag("hi-IN")))
    else d.format(DateTimeFormatter.ofPattern("d MMM yyyy", Locale.ENGLISH))

/** "Until 5 Dec 2027" / "5 दिसंबर 2027 तक". */
fun plusUntil(d: LocalDate, hindi: Boolean): String = if (hindi) "${plusDate(d, hindi)} तक" else "Until ${plusDate(d, hindi)}"

/** The line under the date: Plus never renews by itself, however it came. */
fun plusRenewLine(source: String?, hindi: Boolean): String = when (source) {
    "play", "cashfree", "test-purchase" -> if (hindi) "एक बार का भुगतान। यह अपने-आप रिन्यू नहीं होता।" else "Paid once. It doesn't renew by itself."
    "gift" -> if (hindi) "एक तोहफ़ा। यह अपने-आप रिन्यू नहीं होता।" else "A gift. It doesn't renew by itself."
    "trial" -> if (hindi) "मुफ़्त ट्रायल। यह अपने-आप रिन्यू नहीं होता।" else "A free trial. It doesn't renew by itself."
    else -> if (hindi) "यह अपने-आप रिन्यू नहीं होता।" else "It doesn't renew by itself."
}

/**
 * The welcome shows once per account: right after a purchase is granted, and once for anyone already on Plus when
 * they open this version. Never while Plus is still loading, during the tour, or in a result week.
 */
object PlusWelcome {
    private fun prefs(c: Context) = c.getSharedPreferences("plus_feel", Context.MODE_PRIVATE)
    fun seen(c: Context, account: String): Boolean = prefs(c).getBoolean("welcomed:$account", false)
    fun markSeen(c: Context, account: String) { prefs(c).edit().putBoolean("welcomed:$account", true).apply() }

    fun due(member: Boolean, loading: Boolean, seen: Boolean, touring: Boolean, resultWeek: Boolean, account: String?): Boolean =
        member && !loading && !seen && !touring && !resultWeek && !account.isNullOrBlank()
}

// --- Small always-on pieces ---------------------------------------------------------------------------------

/** The gold "PLUS" pill beside a tab's title. Taps to Me → Plus. */
@Composable
fun PlusPill(hindi: Boolean, onClick: () -> Unit) {
    val g = plusGold()
    Box(
        Modifier.clip(RoundedCornerShape(999.dp)).clickable(role = Role.Button, onClick = onClick)
            .semantics { contentDescription = if (hindi) "Plus: अपना प्लान देखें" else "Plus: see your plan" }
            .heightIn(min = 48.dp).padding(horizontal = 4.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            "PLUS", color = g.onFill, fontWeight = FontWeight.ExtraBold, fontSize = 12.sp, letterSpacing = 1.5.sp,
            modifier = Modifier.clip(RoundedCornerShape(999.dp))
                .background(Brush.horizontalGradient(listOf(g.fill, g.fill.copy(alpha = .88f))))
                .padding(horizontal = 9.dp, vertical = 3.dp),
        )
    }
}

/** For members without Plus: a small gold-outlined "Get Plus" in the top bar, the one door to Plus that never hides. */
@Composable
fun GetPlusPill(hindi: Boolean, onClick: () -> Unit) {
    val g = plusGold()
    Box(
        Modifier.clip(RoundedCornerShape(999.dp)).clickable(role = Role.Button, onClick = onClick)
            .semantics { contentDescription = if (hindi) "Plus लें" else "Get Plus" }
            .heightIn(min = 48.dp).padding(horizontal = 4.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            if (hindi) "PLUS लें" else "GET PLUS", color = g.fill, fontWeight = FontWeight.ExtraBold, fontSize = 12.sp, letterSpacing = 1.5.sp,
            modifier = Modifier.clip(RoundedCornerShape(999.dp)).border(1.dp, g.fill, RoundedCornerShape(999.dp))
                .padding(horizontal = 9.dp, vertical = 3.dp),
        )
    }
}

/** The small gold "Plus" tag a member sees on the tools Plus opened for them. */
@Composable
fun PlusGoldTag(modifier: Modifier = Modifier) {
    val g = plusGold()
    Text("Plus", modifier.background(g.fill, RoundedCornerShape(6.dp)).padding(horizontal = 6.dp, vertical = 2.dp),
        color = g.onFill, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold)
}

/** Me home: the Plus row, as a gold card. */
@Composable
fun PlusMeCard(until: LocalDate?, hindi: Boolean, onClick: () -> Unit) {
    val g = plusGold()
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp))
            .background(Brush.linearGradient(listOf(g.container, g.gradBottom.copy(alpha = .55f))))
            .border(1.dp, g.rim, RoundedCornerShape(12.dp))
            .clickable(role = Role.Button, onClick = onClick).padding(16.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Kulhad(ChotuMood.HAPPY, 40.dp, rimColor = g.rim)
        Column(Modifier.weight(1f)) {
            Text("Aspiran Plus" + (until?.let { " · " + (if (hindi) "${plusDate(it, true)} तक" else "until ${plusDate(it, false)}") } ?: ""),
                color = g.onContainer, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            Text(if (hindi) "आपके लिए क्या-क्या खुला है, देखें" else "See everything that's yours", color = g.sub, style = MaterialTheme.typography.bodySmall)
        }
        Text("→", color = g.accent, fontWeight = FontWeight.Bold)
    }
}

/** Me → Plus for members: the gold header with the end date, then what's theirs, each one tappable. */
@Composable
fun ColumnScope.PlusMemberPage(until: LocalDate?, source: String?, hindi: Boolean, perks: List<PlusPerk>, onPerk: (PlusPerk) -> Unit) {
    val g = plusGold()
    Column(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp))
            .background(Brush.verticalGradient(listOf(g.gradTop, g.gradBottom)))
            .border(1.dp, g.rim, RoundedCornerShape(16.dp)).padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            Kulhad(ChotuMood.HAPPY, 52.dp, rimColor = g.rim)
            Column {
                Text("ASPIRAN PLUS", color = g.accent, fontWeight = FontWeight.ExtraBold, fontSize = 12.sp, letterSpacing = 2.sp)
                Text(if (hindi) "आप Plus पर हैं" else "You're on Plus", color = g.onContainer, style = MaterialTheme.typography.headlineSmall,
                    modifier = Modifier.semantics { heading() })
            }
        }
        until?.let { Text(plusUntil(it, hindi), color = g.onContainer, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold) }
        Text(plusRenewLine(source, hindi), color = g.sub, style = MaterialTheme.typography.bodyMedium)
    }
    Text(if (hindi) "अब यह सब आपका है" else "What's yours now", style = MaterialTheme.typography.titleLarge, modifier = Modifier.padding(top = 8.dp).semantics { heading() })
    perks.forEach { p -> PerkRow(p, hindi, onPerk) }
    Text(if (hindi) "Adda, आपका pod और Free Shelf हमेशा की तरह मुफ़्त हैं।" else "The Adda, your pod and the Free Shelf stay free, as always.",
        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
}

@Composable
private fun PerkRow(p: PlusPerk, hindi: Boolean, onPerk: (PlusPerk) -> Unit) {
    val g = plusGold()
    val tappable = p.go != PerkGo.NONE
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(MaterialTheme.colorScheme.surfaceContainerLow)
            .then(if (tappable) Modifier.clickable(role = Role.Button) { onPerk(p) } else Modifier)
            .heightIn(min = 56.dp).padding(horizontal = 14.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        PerkIcon(p.icon, 36)
        Column(Modifier.weight(1f)) {
            Text(p.title(hindi), style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold)
            Text(p.line(hindi), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        if (tappable) Text("→", color = g.accent, fontWeight = FontWeight.Bold)
    }
}

@Composable
private fun PerkIcon(icon: String, size: Int) {
    val g = plusGold()
    Box(Modifier.size(size.dp).clip(CircleShape).background(g.container).border(1.5.dp, g.rim, CircleShape).clearAndSetSemantics { },
        contentAlignment = Alignment.Center) { Text(icon, fontSize = (size * 0.45f).sp) }
}

// --- The welcome moment -----------------------------------------------------------------------------------

private const val TILE_GAP_MS = 120
private const val SHOWER_MS = 1500

/**
 * "You're on Plus": a warm gold page, Chotu with a gold rim, the end date, and the perks arriving one by one with a
 * short shower of gold leaves and one light haptic tick. No sound. With reduced motion everything is simply there.
 */
@Composable
fun PlusWelcomeScreen(until: LocalDate?, hindi: Boolean, perks: List<PlusPerk>, onStart: () -> Unit, onSeeAll: () -> Unit, onPerk: (PlusPerk) -> Unit) {
    val g = plusGold()
    val still = reducedMotion()
    val view = LocalView.current
    BackHandler(onBack = onStart)
    val hero = remember { Animatable(if (still) 1f else 0f) }
    val shower = remember { Animatable(if (still) 1f else 0f) }
    LaunchedEffect(Unit) {
        view.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
        if (!still) {
            hero.animateTo(1f, tween(450, easing = FastOutSlowInEasing))
        }
    }
    LaunchedEffect(Unit) { if (!still) shower.animateTo(1f, tween(SHOWER_MS, easing = LinearEasing)) }
    Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(g.gradTop, g.gradBottom)))) {
        Column(
            Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding().verticalScroll(rememberScrollState()).padding(horizontal = 20.dp, vertical = 24.dp),
            horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Box(Modifier.graphicsLayer { alpha = hero.value; scaleX = .8f + .2f * hero.value; scaleY = .8f + .2f * hero.value }, contentAlignment = Alignment.Center) {
                Box(Modifier.size(112.dp).clip(CircleShape).background(Brush.radialGradient(listOf(g.rim.copy(alpha = .35f), Color.Transparent))))
                Box(Modifier.size(96.dp).border(2.5.dp, g.rim, CircleShape), contentAlignment = Alignment.Center) {
                    Kulhad(ChotuMood.HAPPY, 72.dp, rimColor = g.rim)
                }
            }
            Text("ASPIRAN PLUS", color = g.accent, fontWeight = FontWeight.ExtraBold, fontSize = 12.sp, letterSpacing = 2.sp,
                modifier = Modifier.graphicsLayer { alpha = hero.value })
            Text(if (hindi) "आप Plus पर हैं" else "You're on Plus", color = g.onContainer, fontSize = 32.sp, lineHeight = 40.sp,
                fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center, style = MaterialTheme.typography.headlineLarge,
                modifier = Modifier.graphicsLayer { alpha = hero.value }.semantics { heading() })
            until?.let {
                Text(plusUntil(it, hindi), color = g.sub, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold,
                    modifier = Modifier.graphicsLayer { alpha = hero.value })
            }
            Text(if (hindi) "आपके लिए अब यह सब खुल गया है:" else "Here's what just opened for you:", color = g.onContainer,
                style = MaterialTheme.typography.bodyLarge, textAlign = TextAlign.Center, modifier = Modifier.padding(top = 8.dp))
            perks.chunked(2).forEachIndexed { row, pair ->
                Row(Modifier.fillMaxWidth().height(IntrinsicSize.Min), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    pair.forEachIndexed { col, p -> WelcomeTile(p, hindi, row * 2 + col, still, Modifier.weight(1f).fillMaxHeight(), onPerk) }
                    if (pair.size == 1) Spacer(Modifier.weight(1f))
                }
            }
            Spacer(Modifier.height(6.dp))
            Button(onClick = onStart, modifier = Modifier.fillMaxWidth().height(MainActionHeight),
                colors = ButtonDefaults.buttonColors(containerColor = g.fill, contentColor = g.onFill)) {
                Text(if (hindi) "चलिए शुरू करें" else "Let's start", fontWeight = FontWeight.Bold)
            }
            OutlinedButton(onClick = onSeeAll, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, g.rim),
                colors = ButtonDefaults.outlinedButtonColors(contentColor = g.onContainer)) {
                Text(if (hindi) "Plus में सब कुछ देखें" else "See everything in Plus")
            }
        }
        if (!still && shower.value < 1f) GoldShower(shower.value, g.rim, g.fill)
    }
}

@Composable
private fun WelcomeTile(p: PlusPerk, hindi: Boolean, index: Int, still: Boolean, modifier: Modifier, onPerk: (PlusPerk) -> Unit) {
    val g = plusGold()
    val a = remember { Animatable(if (still) 1f else 0f) }
    // The hero lands first (about 450 ms), then a tile every 120 ms. tween's delay follows the phone's animation speed.
    LaunchedEffect(Unit) { if (!still) a.animateTo(1f, tween(320, delayMillis = 380 + index * TILE_GAP_MS, easing = FastOutSlowInEasing)) }
    val tappable = p.go != PerkGo.NONE
    Column(
        modifier.graphicsLayer { alpha = a.value; scaleX = .86f + .14f * a.value; scaleY = .86f + .14f * a.value }
            .clip(RoundedCornerShape(14.dp)).background(g.container).border(1.dp, g.rim.copy(alpha = .7f), RoundedCornerShape(14.dp))
            .then(if (tappable) Modifier.clickable(role = Role.Button) { onPerk(p) } else Modifier)
            .padding(12.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        PerkIcon(p.icon, 34)
        Text(p.title(hindi), color = g.onContainer, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold)
        Text(p.line(hindi), color = g.sub, style = MaterialTheme.typography.bodySmall)
    }
}

/** About 1.5 s of gold leaves and sparkles drifting down, then gone. Decorative: screen readers skip it. */
@Composable
private fun GoldShower(t: Float, leaf: Color, spark: Color) {
    val bits = remember {
        val r = Random(42)
        List(34) { FloatArray(6) { r.nextFloat() } }
    }
    Canvas(Modifier.fillMaxSize().clearAndSetSemantics { }) {
        val w = size.width; val h = size.height
        bits.forEachIndexed { i, b ->
            // Each bit starts a little later than the last and falls the height of the screen, swaying as it goes.
            val start = b[0] * .35f
            val p = ((t - start) / (1f - start)).coerceIn(0f, 1f)
            if (p <= 0f || p >= 1f) return@forEachIndexed
            val x = w * b[1] + sin((p * 2.5f + b[2]) * 2 * PI).toFloat() * 18.dp.toPx()
            val y = -20.dp.toPx() + p * (h * (.55f + .45f * b[3]))
            val fade = if (p > .75f) (1f - p) / .25f else 1f
            if (i % 3 == 0) {
                // A sparkle: a small four-point star.
                val s = (3 + b[4] * 3).dp.toPx()
                drawLine(spark, Offset(x - s, y), Offset(x + s, y), 1.5.dp.toPx(), alpha = fade)
                drawLine(spark, Offset(x, y - s), Offset(x, y + s), 1.5.dp.toPx(), alpha = fade)
            } else {
                // A leaf: a small tilted oval, turning as it falls.
                val lw = (6 + b[4] * 5).dp.toPx(); val lh = lw * .45f
                rotate((b[5] * 360f + p * 220f), Offset(x, y)) {
                    drawOval(leaf, Offset(x - lw / 2, y - lh / 2), Size(lw, lh), alpha = .9f * fade)
                }
            }
        }
    }
}
