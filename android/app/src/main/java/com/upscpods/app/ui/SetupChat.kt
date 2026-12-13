package com.upscpods.app.ui

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.upscpods.app.data.Metrics
import com.upscpods.app.data.StagedProfile
import com.upscpods.app.data.SyllabusPaper
import com.upscpods.app.data.SyllabusTopic
import com.upscpods.app.data.nodeId
import java.time.LocalDate
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive

/**
 * Right after onboarding (owner, 4 Dec 2026: "no tour, no conversation, nothing that stimulates interest"): Chotu asks
 * four tap-only questions in a chat, then the syllabus fills in paper by paper with what sits under each, and one
 * topic to start on. It replaced the "first five minutes" screen. Every question can be skipped; no timers or scores.
 */
private data class SetupQ(val key: String, val en: String, val hi: String, val opts: List<Triple<String, String, String>>)

private fun setupQuestions(): List<SetupQ> {
    val y = LocalDate.now().year
    return listOf(
        SetupQ("target_year", "Which year's exam are you aiming for?", "आप किस साल की परीक्षा का लक्ष्य रख रहे हैं?",
            listOf(Triple("${y + 1}", "${y + 1}", "${y + 1}"), Triple("${y + 2}", "${y + 2}", "${y + 2}"), Triple("${y + 3}", "${y + 3}", "${y + 3}"), Triple("unsure", "Not sure yet", "अभी तय नहीं"))),
        SetupQ("stage", "Where are you in the journey?", "आप सफ़र में कहाँ हैं?",
            listOf(Triple("starting", "Just starting", "अभी शुरुआत"), Triple("prelims", "Preparing for Prelims", "प्रीलिम्स की तैयारी"),
                Triple("mains", "On Mains", "मेन्स पर"), Triple("interview", "Interview stage", "इंटरव्यू"), Triple("repeat", "Another attempt", "एक और प्रयास"))),
        SetupQ("optional_subject", "Your Mains optional?", "Mains में आपका optional?",
            listOf(Triple("PSIR", "PSIR", "राजनीति विज्ञान (PSIR)"), Triple("Sociology", "Sociology", "समाजशास्त्र"), Triple("Geography", "Geography", "भूगोल"),
                Triple("Anthropology", "Anthropology", "मानवशास्त्र"), Triple("History", "History", "इतिहास"), Triple("Public Administration", "Public Administration", "लोक प्रशासन"), Triple("other", "Something else", "कोई और"), Triple("not yet", "Not picked yet", "अभी नहीं चुना"))),
        SetupQ("weak_paper", "Which paper worries you most?", "कौन-सा पेपर सबसे ज़्यादा चिंता देता है?",
            listOf(Triple("prelims", "Prelims GS", "प्रीलिम्स GS"), Triple("csat", "CSAT", "CSAT"), Triple("gs1", "GS1", "GS1"), Triple("gs2", "GS2", "GS2"),
                Triple("gs3", "GS3", "GS3"), Triple("gs4", "GS4 Ethics", "GS4 नीतिशास्त्र"), Triple("essay", "Essay", "निबंध"), Triple("unsure", "Not sure", "पता नहीं"))),
    )
}

/** The topic to start on: the worried-about paper's most-asked topic; after the Federalism demo, GS2's next one. */
fun startHere(depths: List<PaperDepth>, weak: String?, fromDemo: Boolean, pyqs: Map<Pair<String, String>, Int>): Pair<SyllabusPaper, SyllabusTopic>? {
    val paperId = weak?.takeIf { w -> depths.any { it.paper.id == w } } ?: if (fromDemo) "gs2" else "prelims"
    val paper = depths.firstOrNull { it.paper.id == paperId }?.paper ?: depths.firstOrNull()?.paper ?: return null
    val topics = paper.topics.filterNot { fromDemo && Regex("federal", RegexOption.IGNORE_CASE).containsMatchIn(it.name) }
    val topic = topics.maxByOrNull { pyqs[paper.id to it.name] ?: 0 } ?: return null
    return paper to topic
}

/**
 * Chotu's answer to "Your Mains optional?" (13 Dec 2026, owner: say loudly that all 48 optionals are here). Geography, PSIR
 * and Sociology are written in full (every syllabus topic, English and Hindi); the other three popular ones are growing.
 */
private fun optionalLine(v: String?, hindi: Boolean): String = when (v) {
    "Geography", "PSIR", "Sociology" ->
        if (hindi) "अच्छी ख़बर: $v का पूरा syllabus ऐप में लिखा हुआ है, हर topic, हिंदी और English में। Optional का अलग course ख़रीदने की ज़रूरत नहीं।"
        else "Good news: the whole $v syllabus is written in the app, every topic, in Hindi and English. No separate optional course to buy."
    "Anthropology", "History", "Public Administration" ->
        if (hindi) "अच्छी ख़बर: $v के topic notes ऐप में हैं, हिंदी और English में, और हर हफ़्ते बढ़ते हैं। Optional का अलग course ख़रीदने की ज़रूरत नहीं।"
        else "Good news: $v topic notes are in the app, in Hindi and English, with more every week. No separate optional course to buy."
    null -> if (hindi) "जब चाहिए: सारे 48 optionals Practice में हैं।" else "Whenever you want it: all 48 optionals are in Practice."
    "not yet" -> if (hindi) "कोई बात नहीं। जब चुनें, सारे 48 optionals यहीं हैं, 23 literature भी।" else "No problem. When you pick one, all 48 optionals are here, the 23 literatures too."
    else -> if (hindi) "Aspiran में सारे 48 optionals हैं, 23 literature भी: दोनों papers, कहाँ से शुरू करें, किताबें और सवाल।"
        else "All 48 optionals are in Aspiran, the 23 literatures too: both papers, where to start, books and questions."
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun SetupChat(
    name: String?,
    hindi: Boolean,
    staged: StagedProfile,
    /** Each paper's depth, worked out from the library and the past papers (ui/PrepHome.kt). */
    depthsFor: (optional: String?) -> List<PaperDepth>,
    pyqs: Map<Pair<String, String>, Int>,
    /** Cards kept in the open demo that came in with this sign-in. */
    demoCards: Int,
    /** A stage answer goes to the server, for pod matching. */
    onSynced: () -> Unit,
    onStartTopic: (paper: String, topic: String) -> Unit,
    onChai: () -> Unit,
    onLater: () -> Unit,
) {
    val qs = remember { setupQuestions() }
    var asked by rememberSaveable { mutableIntStateOf(0) }
    var answers by remember { mutableStateOf(mapOf<String, String>()) }
    val done = asked >= qs.size
    val scroll = rememberScrollState()
    LaunchedEffect(asked) { scroll.animateScrollTo(scroll.maxValue) }
    fun answer(q: SetupQ, v: String?) {
        if (v != null) { staged.set(q.key, v, "asked"); answers = answers + (q.key to v); if (q.key in StagedProfile.SYNCED) onSynced() } else staged.skip(q.key)
        asked++
        if (asked >= qs.size) Metrics.track("setup_done", JsonObject(buildMap {
            answers["stage"]?.let { put("stage", JsonPrimitive(it)) }
            answers["weak_paper"]?.let { put("weak", JsonPrimitive(it)) }
            answers["target_year"]?.let { put("year", JsonPrimitive(it)) }
            answers["optional_subject"]?.let { put("optional", JsonPrimitive(it.lowercase().take(12))) }
            put("from", JsonPrimitive(if (demoCards > 0) "try" else "app"))
        }))
    }
    Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
        Column(Modifier.fillMaxSize().safeDrawingPadding()) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 8.dp), horizontalArrangement = Arrangement.End) {
                if (!done) TextButton(onClick = onLater) { Text(if (hindi) "बाद में" else "Later") }
            }
            Column(Modifier.weight(1f).verticalScroll(scroll).padding(horizontal = 16.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                val hello = name?.takeIf { it.isNotBlank() }
                ChotuSays(
                    if (hindi) "${hello?.let { "नमस्ते $it! " } ?: "नमस्ते! "}मैं छोटू हूँ। चार छोटे सवाल, फिर मैं आपको पूरा सिलेबस दिखाता हूँ, और कहाँ से शुरू करें।"
                    else "${hello?.let { "Hi $it! " } ?: "Hi! "}I'm Chotu. Four quick taps, then I'll show you the whole syllabus and exactly where to start.",
                    ChotuMood.HAPPY, wave = true,
                )
                qs.forEachIndexed { i, q ->
                    if (i > asked) return@forEachIndexed
                    ChotuSays(if (hindi) q.hi else q.en, ChotuMood.CALM, size = 40.dp, puffKey = i) {
                        if (i == asked) FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            q.opts.forEach { (v, en, hi) -> FilterChip(selected = false, onClick = { answer(q, v) }, label = { Text(if (hindi) hi else en) }) }
                            TextButton(onClick = { answer(q, null) }) { Text(if (hindi) "छोड़ें" else "Skip") }
                        }
                    }
                    if (i < asked) {
                        val picked = answers[q.key]?.let { v -> q.opts.firstOrNull { it.first == v }?.let { if (hindi) it.third else it.second } }
                        MyBubble(picked ?: (if (hindi) "छोड़ दिया" else "Skipped"))
                        if (q.key == "optional_subject") ChotuSays(optionalLine(answers[q.key], hindi), ChotuMood.HAPPY, size = 40.dp, puffKey = 100 + i)
                    }
                }
                if (done) Reveal(hindi, depthsFor(answers["optional_subject"]), pyqs, answers["weak_paper"], demoCards, onStartTopic, onChai)
                Spacer(Modifier.height(24.dp))
            }
        }
    }
}

@Composable
private fun MyBubble(text: String) {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
        Box(Modifier.widthIn(max = 280.dp).clip(RoundedCornerShape(16.dp, 16.dp, 4.dp, 16.dp)).background(MaterialTheme.colorScheme.primaryContainer).padding(horizontal = 14.dp, vertical = 10.dp)) {
            Text(text, color = MaterialTheme.colorScheme.onPrimaryContainer, style = MaterialTheme.typography.bodyLarge)
        }
    }
}

/** The syllabus fills in, paper by paper, with its depth; then one topic to start on. */
@Composable
private fun Reveal(
    hindi: Boolean, depths: List<PaperDepth>, pyqs: Map<Pair<String, String>, Int>, weak: String?, demoCards: Int,
    onStartTopic: (String, String) -> Unit, onChai: () -> Unit,
) {
    val still = reducedMotion()
    val pick = remember(depths, weak) { startHere(depths, weak, demoCards > 0, pyqs) }
    ChotuSays(
        if (hindi) "यह रहा पूरा UPSC सिलेबस, आधिकारिक अधिसूचना से। हर टॉपिक के नीचे पिछले सवाल और सीखने के कई तरीके हैं।"
        else "Here's the whole UPSC syllabus, from the official notification. Under every topic: the past questions, and several ways to learn it.",
        ChotuMood.PROUD, size = 40.dp,
    )
    Column(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp))
            .background(Brush.linearGradient(listOf(Color(0xFF1B1030), Color(0xFF2A2350), Color(0xFF1F3F5B)))).padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Text(if (hindi) "आपका सिलेबस" else "YOUR SYLLABUS", color = Color(0xFFFFB547), fontWeight = FontWeight.ExtraBold, fontSize = 11.sp, letterSpacing = 2.sp)
        depths.forEachIndexed { k, d ->
            val enter = remember { Animatable(if (still) 1f else 0f) }
            LaunchedEffect(Unit) { if (!still) enter.animateTo(1f, tween(450, delayMillis = 160 * k, easing = FastOutSlowInEasing)) }
            Row(Modifier.fillMaxWidth().graphicsLayer { alpha = enter.value; translationX = (1f - enter.value) * -60f }, verticalAlignment = Alignment.CenterVertically) {
                Text(d.paper.short, color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 16.sp, modifier = Modifier.width(110.dp))
                Text(
                    listOfNotNull(
                        if (hindi) "${d.topics} टॉपिक" else "${d.topics} topics",
                        d.pyqs.takeIf { it > 0 }?.let { if (hindi) "$it PYQ" else "$it PYQs" },
                        d.pieces.takeIf { it > 0 }?.let { if (hindi) "$it चीज़ें" else "$it pieces" },
                    ).joinToString(" · "),
                    color = Color.White.copy(alpha = .85f), fontSize = 13.sp,
                )
            }
        }
        val total = depths.sumOf { it.pyqs }
        if (total > 0) Text(
            if (hindi) "कुल $total पिछले UPSC सवाल, हर एक अपने टॉपिक के नीचे।" else "$total past UPSC questions in all, each filed under its topic.",
            color = Color(0xFF9FE6C4), fontWeight = FontWeight.SemiBold, fontSize = 13.sp,
        )
    }
    if (demoCards > 0) ChotuSays(
        if (hindi) "डेमो में आपने फ़ेडरलिज़्म किया था। आपके $demoCards कार्ड रिव्यू में हैं, ठीक भूलने से पहले लौटेंगे।"
        else "You did Federalism in the demo. Your $demoCards cards are in Review and will come back just before you'd forget them.",
        ChotuMood.HAPPY, size = 40.dp,
    )
    if (pick != null) {
        val (paper, topic) = pick
        val n = pyqs[paper.id to topic.name] ?: 0
        FlatCard {
            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(if (hindi) "यहाँ से शुरू करें" else "START HERE", style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary, fontWeight = FontWeight.ExtraBold)
                Text(topic.name, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                Text(
                    "${paper.short}" + (if (n > 0) (if (hindi) " · UPSC ने इस पर $n सवाल पूछे हैं" else " · UPSC has asked $n questions on it") else ""),
                    style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Button(onClick = {
                    Metrics.track("start_topic", JsonObject(mapOf("node" to JsonPrimitive(paper.nodeId(topic)), "from" to JsonPrimitive("reveal"))))
                    onStartTopic(paper.id, topic.name)
                }, modifier = Modifier.fillMaxWidth().height(MainActionHeight)) {
                    Text(if (hindi) "शुरू करें" else "Start this topic", fontWeight = FontWeight.Bold)
                }
                OutlinedButton(onClick = onChai, modifier = Modifier.fillMaxWidth()) { Text(if (hindi) "पहले आज की चाय" else "Today's Chai first") }
            }
        }
    } else Button(onClick = onChai, modifier = Modifier.fillMaxWidth().height(MainActionHeight)) { Text(if (hindi) "आज की चाय से शुरू करें" else "Start with today's Chai") }
}
