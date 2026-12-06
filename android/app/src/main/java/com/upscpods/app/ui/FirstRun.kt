package com.upscpods.app.ui

import android.Manifest
import android.os.Build
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.relocation.bringIntoViewRequester
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.upscpods.app.data.Attempt
import com.upscpods.app.data.Brief
import com.upscpods.app.data.Metrics
import com.upscpods.app.data.Nudge
import com.upscpods.app.data.Persona
import com.upscpods.app.data.ReadingLanguage
import com.upscpods.app.data.Stage
import com.upscpods.app.data.StagedProfile
import com.upscpods.app.data.StudyHours
import com.upscpods.app.data.SyllabusMap
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import java.time.LocalDate

/**
 * First open (owner, 5 Dec 2026: "make it super easy to start… sell the moment one installs it", and Sugarman's
 * "the first word makes you read the second"). Three small wins before any form, each one lighting a leaf in the
 * syllabus garden, then two taps about you, then "Save your 3 leaves" (sign-in and 18+ on one screen), then the
 * one daily nudge. It replaces the front door, the web demo, the old three-step onboarding and the setup chat for a
 * new install. "I already have an account" goes straight to sign-in.
 *
 * The three wins use content that ships in the app, so they work offline and before any account:
 *  1. a real UPSC Prelims question (2020, GS Paper I, Q4; official key), node pre-4;
 *  2. a sort Bite (rivers of India, from content/bites/05-prelims.txt), node pre-3;
 *  3. the bundled Chai card and its exam question, node gs2-2 (Federalism) for the Governor card.
 * Right or wrong, each lights its topic as Met (QuickWins' honest leaves): a miss comes back tomorrow.
 */
private enum class FR { SPLASH, WIN1, WIN2, WIN3, ABOUT, SAVE, NUDGE }

/** One win's MCQ in both languages. */
private class FirstQ(val label: String, val labelHi: String, val q: String, val qHi: String, val options: List<String>, val optionsHi: List<String>,
                     val answer: Int, val why: String, val whyHi: String, val node: String)

private val WIN_PYQ = FirstQ(
    "UPSC Prelims 2020 · GS Paper I", "UPSC प्रारंभिक परीक्षा 2020 · सामान्य अध्ययन I",
    "Which one of the following categories of Fundamental Rights incorporates protection against untouchability as a form of discrimination?",
    "मौलिक अधिकारों की निम्नलिखित में से किस श्रेणी में भेदभाव के एक रूप के रूप में अस्पृश्यता के विरुद्ध संरक्षण शामिल है?",
    listOf("Right against Exploitation", "Right to Freedom", "Right to Constitutional Remedies", "Right to Equality"),
    listOf("शोषण के विरुद्ध अधिकार", "स्वतंत्रता का अधिकार", "संवैधानिक उपचारों का अधिकार", "समता का अधिकार"),
    3,
    "Article 17 abolishes untouchability, and it sits in the Right to Equality (Articles 14 to 18). UPSC keeps asking where a right lives, not only what it says.",
    "अनुच्छेद 17 अस्पृश्यता का अंत करता है, और यह समता के अधिकार (अनुच्छेद 14 से 18) में आता है। UPSC बार-बार पूछता है कि कौन-सा अधिकार कहाँ है, सिर्फ़ यह नहीं कि वह क्या कहता है।",
    "pre-4",
)

/** Rivers: 1 = Bay of Bengal, 2 = Arabian Sea. */
private val RIVERS = listOf("Godavari" to 1, "Narmada" to 2, "Krishna" to 1, "Tapi" to 2, "Mahanadi" to 1, "Sabarmati" to 2)
private val RIVERS_HI = mapOf("Godavari" to "गोदावरी", "Narmada" to "नर्मदा", "Krishna" to "कृष्णा", "Tapi" to "तापी", "Mahanadi" to "महानदी", "Sabarmati" to "साबरमती")

/** The leaf colour of a lit topic, as in the garden. */
private val LEAF = Color(0xFF2E9E8F)
private val LEAF_OFF = Color(0x332E9E8F)

/** The node a Chai card's topic lights: Federalism for the bundled Governor card, else Polity's first topic. */
private fun chaiNode(topic: String): String = when {
    topic.contains("federal", true) || topic.contains("governor", true) -> "gs2-2"
    topic.contains("econom", true) || topic.contains("bank", true) || topic.contains("rate", true) -> "pre-5"
    topic.contains("cyclone", true) || topic.contains("disaster", true) -> "gs1-9"
    else -> "gs2-1"
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun FirstRunScreen(
    brief: Brief,
    staged: StagedProfile,
    map: SyllabusMap,
    /** Null when the server doesn't need a sign-in (debug, or sign-in switched off). */
    signIn: (@Composable (onDone: () -> Unit) -> Unit)?,
    signedIn: () -> Boolean,
    onFinish: (consented: Boolean, persona: Persona?) -> Unit,
) {
    val context = LocalContext.current
    var step by rememberSaveable { mutableStateOf(FR.SPLASH) }
    var hindi by rememberSaveable { mutableStateOf(false) }
    var leaves by rememberSaveable { mutableIntStateOf(0) }
    var year by rememberSaveable { mutableStateOf<String?>(null) }
    var adult by rememberSaveable { mutableStateOf(false) }
    // "I already have an account": no wins to save, so the save screen reads as a plain sign-in.
    var returning by rememberSaveable { mutableStateOf(false) }
    val wins = remember { QuickWins(context, map) }
    val today = LocalDate.now()
    fun lit(node: String, right: Boolean) {
        wins.light(node, right, today)
        leaves++
        // Existing event names only (server metrics.ts allowlist): the first run's wins are quick wins of kind "first".
        Metrics.track("quick_win", JsonObject(mapOf("node" to JsonPrimitive(node), "right" to JsonPrimitive(right), "kind" to JsonPrimitive("first"), "why" to JsonPrimitive("firstrun"))))
    }
    fun go(s: FR) { step = s; Metrics.track("front_door", JsonObject(mapOf("pick" to JsonPrimitive(s.name.lowercase())))) }
    fun persona() = Persona(name = "", stage = Stage.STARTING, attempt = Attempt.FIRST,
        language = if (hindi) ReadingLanguage.HINDI else ReadingLanguage.ENGLISH, hours = StudyHours.TWO_TO_4)
    fun finish() {
        year?.let { staged.set("target_year", it, "told") }
        // The setup chat's questions are asked later, one at a time, where they help (Me → Profile, Today's ask card).
        staged.toured = true
        onFinish(true, persona())
    }
    BackHandler(enabled = step != FR.SPLASH) {
        step = when (step) { FR.WIN1 -> FR.SPLASH; FR.SAVE -> if (returning) FR.SPLASH else FR.ABOUT; FR.ABOUT -> FR.WIN3; else -> step }
    }

    Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.surface) {
        Column(Modifier.fillMaxSize().safeDrawingPadding()) {
            if (step in setOf(FR.WIN1, FR.WIN2, FR.WIN3)) WinBar(step.ordinal, leaves, hindi)
            AnimatedContent(step, transitionSpec = { fadeIn(tween(220)) togetherWith fadeOut(tween(150)) }, label = "firstrun", modifier = Modifier.weight(1f)) { s ->
                Column(
                    Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 20.dp, vertical = 12.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp),
                ) {
                    when (s) {
                        FR.SPLASH -> {
                            Spacer(Modifier.height(36.dp))
                            Kulhad(ChotuMood.HAPPY, 72.dp, lively = true)
                            Text(if (hindi) "Aspiran · UPSC की तैयारी जो याद रहे" else "Aspiran · UPSC prep that sticks",
                                style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
                            Text(if (hindi) "एक सवाल। बीस सेकंड।" else "One question. Twenty seconds.",
                                style = MaterialTheme.typography.displaySmall, fontWeight = FontWeight.ExtraBold)
                            Text(if (hindi) "देखते हैं आप पहले से क्या जानते हैं। अभी कोई साइन-अप नहीं।" else "Let's see what you already know. No sign-up yet.", style = ReadingText)
                            Spacer(Modifier.height(8.dp))
                            BigButton(if (hindi) "पूछिए" else "Ask me") { go(FR.WIN1) }
                            TextButton(onClick = { returning = true; go(FR.SAVE) }, modifier = Modifier.fillMaxWidth()) {
                                Text(if (hindi) "मेरा अकाउंट पहले से है" else "I already have an account")
                            }
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Center) {
                                FilterChip(selected = !hindi, onClick = { hindi = false }, label = { Text("English") })
                                Spacer(Modifier.size(8.dp))
                                FilterChip(selected = hindi, onClick = { hindi = true }, label = { Text("हिंदी") })
                            }
                        }
                        FR.WIN1 -> WinMcq(
                            label = if (hindi) WIN_PYQ.labelHi else WIN_PYQ.label, title = null, body = null,
                            q = if (hindi) WIN_PYQ.qHi else WIN_PYQ.q, options = if (hindi) WIN_PYQ.optionsHi else WIN_PYQ.options,
                            answer = WIN_PYQ.answer, why = if (hindi) WIN_PYQ.whyHi else WIN_PYQ.why, hindi = hindi,
                            after = if (hindi) "2020 के पेपर का असली सवाल। आपका पहला पत्ता: मौलिक अधिकार।" else "A real question from the 2020 paper. Your first leaf: Fundamental Rights.",
                            next = if (hindi) "एक और, 30 सेकंड →" else "One more, 30 seconds →",
                            onAnswered = { lit(WIN_PYQ.node, it) }, onNext = { go(FR.WIN2) },
                        )
                        FR.WIN2 -> RiverBite(hindi, onDone = { right -> lit("pre-3", right >= 4) }, onNext = { go(FR.WIN3) })
                        FR.WIN3 -> {
                            val card = brief.items.firstOrNull { it.text(hindi).mcq != null } ?: brief.items.firstOrNull()
                            val v = card?.text(hindi)
                            val m = v?.mcq
                            if (card == null || v == null || m == null) { LaunchedEffect1 { go(FR.ABOUT) } } else WinMcq(
                                label = if (hindi) "आज सुबह की चाय" else "Chai · ${card.topic}", title = v.headline, body = v.summary,
                                q = m.question, options = m.options, answer = m.answerIndex, why = m.explanation, hindi = hindi,
                                after = if (hindi) "हर सुबह 7 बजे ऐसे 3 कार्ड आते हैं, हर एक के साथ एक परीक्षा-सवाल।" else "Three cards like this land every morning at 7, each with an exam question.",
                                next = if (hindi) "आगे →" else "Next →",
                                onAnswered = { lit(chaiNode(card.topic), it) }, onNext = { go(FR.ABOUT) },
                            )
                        }
                        FR.ABOUT -> {
                            Text(if (hindi) "दो मिनट में $leaves पत्ते जले" else "$leaves leaves lit in two minutes",
                                style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
                            Text(if (hindi) "दो टैप, ताकि कल का दिन आपके हिसाब से हो" else "Two taps so tomorrow fits you",
                                style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.ExtraBold)
                            Text(if (hindi) "आपकी प्रारंभिक परीक्षा कब है?" else "When is your Prelims?", fontWeight = FontWeight.Bold)
                            val y = today.year
                            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                listOf("${y + 1}" to "${y + 1}", "${y + 2}" to "${y + 2}", "${y + 3}" to (if (hindi) "${y + 3} या बाद में" else "${y + 3} or later"),
                                    "unsure" to (if (hindi) "अभी देख रहे हैं" else "Just exploring")).forEach { (k, l) ->
                                    FilterChip(selected = year == k, onClick = { year = k }, label = { Text(l) })
                                }
                            }
                            Text(if (hindi) "पढ़ने की भाषा" else "Read in", fontWeight = FontWeight.Bold)
                            Row {
                                FilterChip(selected = !hindi, onClick = { hindi = false }, label = { Text("English") })
                                Spacer(Modifier.size(8.dp))
                                FilterChip(selected = hindi, onClick = { hindi = true }, label = { Text("हिंदी") })
                            }
                            Spacer(Modifier.height(8.dp))
                            BigButton(if (hindi) "आगे बढ़ें" else "Continue") { go(FR.SAVE) }
                        }
                        FR.SAVE -> {
                            if (returning) {
                                Text(if (hindi) "वापसी पर स्वागत है" else "Welcome back", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.ExtraBold)
                                Text(if (hindi) "साइन इन करें, आपका बगीचा, पॉड और स्टैम्प वहीं मिलेंगे।" else "Sign in and your garden, pod and stamps are right where you left them.", style = ReadingText)
                            } else {
                                Text(if (hindi) "आपका बगीचा" else "Your garden", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
                                Text(if (hindi) "अपने $leaves पत्ते सेव करें" else "Save your $leaves leaves", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.ExtraBold)
                                LeafRow(leaves, 24)
                                Text(if (hindi) "साइन इन करें ताकि कल भी ये यहीं हों, किसी भी फ़ोन पर। मुफ़्त, कोई कार्ड नहीं।"
                                    else "Sign in so they're still here tomorrow, on any phone. Free, no card.", style = ReadingText)
                            }
                            Consent(adult) { adult = it }
                            if (signIn == null || signedIn()) {
                                BigButton(if (hindi) "आगे बढ़ें" else "Continue", enabled = adult) { if (returning) finish() else go(FR.NUDGE) }
                            } else if (!adult) {
                                Text(if (hindi) "ऊपर का बॉक्स टिक करें, फिर साइन इन करें।" else "Tick the box above, then sign in.",
                                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            } else signIn { if (returning) finish() else go(FR.NUDGE) }
                        }
                        FR.NUDGE -> {
                            Spacer(Modifier.height(24.dp))
                            Kulhad(ChotuMood.PROUD, 64.dp)
                            Text(if (hindi) "चाय सुबह 7 बजे आती है" else "Chai lands at 7 am", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.ExtraBold)
                            Text(if (hindi) "तीन करंट-अफ़ेयर्स कार्ड, लगभग 4 मिनट, हर एक के साथ एक परीक्षा-सवाल। दिन में एक याद दिलाना, “चाय तैयार है”, बस।"
                                else "Three current-affairs cards, about 4 minutes, each with an exam question. One nudge a day, \"Chai's ready\", nothing else.", style = ReadingText)
                            var time by remember { mutableStateOf<String?>("07:00") }
                            ChaiTimePicker(time, hindi) { time = it }
                            // The 7 am chip starts picked, so the permission is asked here, on "Yes", and the app moves on after.
                            val ask = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { finish() }
                            BigButton(if (time != null) (if (hindi) "हाँ, याद दिलाएँ" else "Yes, nudge me") else (if (hindi) "आगे बढ़ें" else "Continue")) {
                                Nudge.set(context, time)
                                if (time != null && Build.VERSION.SDK_INT >= 33 && !Nudge.canNotify(context)) ask.launch(Manifest.permission.POST_NOTIFICATIONS) else finish()
                            }
                            TextButton(onClick = { Nudge.set(context, null); finish() }, modifier = Modifier.fillMaxWidth()) { Text(if (hindi) "अभी नहीं" else "Not now") }
                        }
                    }
                }
            }
        }
    }
}

/** Runs [block] once, for a step with nothing to show. */
@Composable
private fun LaunchedEffect1(block: () -> Unit) { androidx.compose.runtime.LaunchedEffect(Unit) { block() } }

@Composable
private fun BigButton(label: String, enabled: Boolean = true, onClick: () -> Unit) {
    Button(onClick = onClick, enabled = enabled, modifier = Modifier.fillMaxWidth().height(MainActionHeight)) {
        Text(label, fontWeight = FontWeight.Bold, fontSize = 17.sp)
    }
}

/** Three segments for the three wins, and the leaves lit so far. */
@Composable
private fun WinBar(at: Int, leaves: Int, hindi: Boolean) {
    Column(Modifier.padding(horizontal = 20.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            (1..3).forEach { i ->
                Box(Modifier.weight(1f).height(6.dp).clip(RoundedCornerShape(3.dp))
                    .background(if (i <= at) MaterialTheme.colorScheme.tertiary else MaterialTheme.colorScheme.surfaceVariant))
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            LeafRow(leaves, 3)
            Text(if (hindi) "3 में से $leaves " + (if (leaves == 1) "पत्ता" else "पत्ते") else "$leaves of 3 leaves", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
        }
    }
}

/** Leaves in a row: [lit] filled, up to [total]. The newest one grows in. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun LeafRow(lit: Int, total: Int, due: Int = 0) {
    FlowRow(Modifier.semantics { contentDescription = "$lit leaves lit" }, horizontalArrangement = Arrangement.spacedBy(3.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
        repeat(total) { i ->
            val on = i < lit
            val grow by animateFloatAsState(if (on) 1f else .0f, tween(if (reducedMotion()) 0 else 600), label = "leaf")
            Box(Modifier.size(12.dp).clip(RoundedCornerShape(topStart = 3.dp, topEnd = 9.dp, bottomStart = 9.dp, bottomEnd = 3.dp))
                .background(LEAF_OFF)) {
                if (on) Box(Modifier.fillMaxSize().clip(RoundedCornerShape(topStart = 3.dp, topEnd = 9.dp, bottomStart = 9.dp, bottomEnd = 3.dp))
                    .background((if (i >= lit - due) Color(0xFFE0B64A) else LEAF).copy(alpha = grow)))
            }
        }
    }
}

@OptIn(androidx.compose.foundation.ExperimentalFoundationApi::class)
@Composable
private fun WinMcq(label: String, title: String?, body: String?, q: String, options: List<String>, answer: Int, why: String, hindi: Boolean,
                   after: String, next: String, onAnswered: (Boolean) -> Unit, onNext: () -> Unit) {
    var picked by rememberSaveable(q) { mutableStateOf(-1) }
    val haptic = LocalHapticFeedback.current
    Text(label, style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
    title?.let { Text(it, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold) }
    body?.let { Text(it, style = ReadingText) }
    if (title != null) Text(if (hindi) "परीक्षा कोना" else "Exam corner", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
    Text(q, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
    options.forEachIndexed { i, o ->
        val shown = picked >= 0
        val bg = when { shown && i == answer -> Color(0x332E9E8F); shown && i == picked -> Color(0x22B3261E); else -> MaterialTheme.colorScheme.surface }
        val edge = when { shown && i == answer -> MaterialTheme.colorScheme.tertiary; shown && i == picked -> MaterialTheme.colorScheme.error; else -> MaterialTheme.colorScheme.outlineVariant }
        Box(Modifier.fillMaxWidth().heightIn(min = 52.dp).clip(RoundedCornerShape(14.dp)).background(bg).border(1.5.dp, edge, RoundedCornerShape(14.dp))
            .clickable(enabled = !shown, role = Role.Button) {
                picked = i
                haptic.performHapticFeedback(HapticFeedbackType.LongPress)
                onAnswered(i == answer)
            }.padding(horizontal = 14.dp, vertical = 12.dp), contentAlignment = Alignment.CenterStart) {
            Text((if (shown && i == answer) "✓ " else if (shown && i == picked) "✕ " else "") + o, style = MaterialTheme.typography.bodyLarge)
        }
    }
    if (picked >= 0) {
        val right = picked == answer
        // The verdict and Next scroll into view: on a long Chai card they would sit below the fold, and nothing would seem to happen.
        val seen = remember { androidx.compose.foundation.relocation.BringIntoViewRequester() }
        androidx.compose.runtime.LaunchedEffect(Unit) { kotlinx.coroutines.delay(120); seen.bringIntoView() }
        Surface(color = if (right) Color(0x332E9E8F) else MaterialTheme.colorScheme.secondaryContainer, shape = RoundedCornerShape(16.dp)) {
            Column(Modifier.fillMaxWidth().padding(14.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(if (right) (if (hindi) "सही।" else "Right.") else (if (hindi) "इस बार नहीं, पर अब यह भूलेगा नहीं।" else "Not this time, and now you won't forget it."), fontWeight = FontWeight.Bold)
                Text(why, style = MaterialTheme.typography.bodyLarge)
            }
        }
        Text(after, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Box(Modifier.bringIntoViewRequester(seen)) { BigButton(next, onClick = onNext) }
    }
}

/** Win 2: a 30-second sort, tap a river then a sea. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun RiverBite(hindi: Boolean, onDone: (right: Int) -> Unit, onNext: () -> Unit) {
    var pick by rememberSaveable { mutableStateOf<String?>(null) }
    val placed = remember { androidx.compose.runtime.mutableStateMapOf<String, Int>() }
    val done = placed.size == RIVERS.size
    val right = RIVERS.count { (r, sea) -> placed[r] == sea }
    var reported by rememberSaveable { mutableStateOf(false) }
    androidx.compose.runtime.LaunchedEffect(done) { if (done && !reported) { reported = true; onDone(right) } }
    fun name(r: String) = if (hindi) RIVERS_HI[r] ?: r else r
    Text(if (hindi) "बाइट · भारत की नदियाँ · 30 सेकंड" else "Bite · Rivers of India · 30 seconds", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
    Text(if (hindi) "हर नदी पर टैप करें: यह बंगाल की खाड़ी में गिरती है या अरब सागर में?" else "Tap each river: does it flow into the Bay of Bengal or the Arabian Sea?",
        style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        RIVERS.filter { it.first !in placed }.forEach { (r, _) -> FilterChip(selected = pick == r, onClick = { pick = r }, label = { Text(name(r)) }) }
    }
    if (!done) Text(if (pick == null) (if (hindi) "पहले नदी चुनें, फिर समुद्र।" else "Pick a river, then a sea.") else (if (hindi) "अब समुद्र पर टैप करें।" else "Now tap a sea."),
        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        listOf(1 to (if (hindi) "बंगाल की खाड़ी" else "Bay of Bengal"), 2 to (if (hindi) "अरब सागर" else "Arabian Sea")).forEach { (sea, label) ->
            Column(Modifier.weight(1f).heightIn(min = 120.dp).clip(RoundedCornerShape(14.dp))
                .border(2.dp, if (pick != null) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outlineVariant, RoundedCornerShape(14.dp))
                .clickable(enabled = pick != null && !done, role = Role.Button) { pick?.let { placed[it] = sea }; pick = null }
                .padding(10.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(label, fontWeight = FontWeight.Bold)
                RIVERS.filter { placed[it.first] == sea }.forEach { (r, truth) ->
                    Text((if (truth == sea) "✓ " else "✕ ") + name(r), color = if (truth == sea) MaterialTheme.colorScheme.tertiary else MaterialTheme.colorScheme.error)
                }
            }
        }
    }
    if (done) {
        Surface(color = Color(0x332E9E8F), shape = RoundedCornerShape(16.dp)) {
            Text((if (hindi) "6 में से $right। " else "$right of 6. ") +
                (if (hindi) "नर्मदा और तापी रिफ्ट घाटियों से होकर पश्चिम की ओर बहती हैं; ज़्यादातर प्रायद्वीपीय नदियाँ पूर्व की ओर।"
                else "Narmada and Tapi flow west through rift valleys; most peninsular rivers flow east."),
                style = MaterialTheme.typography.bodyLarge, modifier = Modifier.padding(14.dp))
        }
        BigButton(if (hindi) "आख़िरी: एक चाय कार्ड →" else "Last one: a Chai card →", onClick = onNext)
    }
}
