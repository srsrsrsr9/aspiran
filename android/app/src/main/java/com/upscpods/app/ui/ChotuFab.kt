package com.upscpods.app.ui

import android.content.Context
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.upscpods.app.Brand
import com.upscpods.app.data.Jeetu
import com.upscpods.app.data.Metrics
import com.upscpods.app.data.SyllabusPaper
import com.upscpods.app.data.SyllabusTopic
import com.upscpods.app.data.nodeId
import com.upscpods.app.data.syllabusFor
import java.time.LocalDate
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive

/** One topic Chotu points at today, with how many past UPSC questions sit under it. */
data class ChotuHint(val paper: SyllabusPaper, val topic: SyllabusTopic, val pyqs: Int)

/**
 * Today's pointer (owner, 4 Dec 2026: "a tour can't stay fresh after a month"): a different syllabus topic each day,
 * from the paper the member worries about most when they've said, among topics UPSC has asked at least 3 times.
 */
fun chotuHint(optional: String?, weakPaper: String?, pyqs: Map<Pair<String, String>, Int>, day: LocalDate = LocalDate.now()): ChotuHint? {
    val all = syllabusFor(optional).flatMap { p -> p.topics.map { t -> ChotuHint(p, t, pyqs[p.id to t.name] ?: 0) } }.filter { it.pyqs >= 3 }
    // Two days in three from the worried-about paper, so the rest of the syllabus still shows up.
    val weak = all.filter { it.paper.id == weakPaper }
    val pool = if (weak.isNotEmpty() && day.toEpochDay() % 3 != 0L) weak else all
    if (pool.isEmpty()) return null
    return pool[Math.floorMod(day.toEpochDay() * 7919, pool.size.toLong()).toInt()]
}

private fun hintPrefs(context: Context) = context.getSharedPreferences("chotu_hint", Context.MODE_PRIVATE)

/**
 * Chotu, on every study screen: the cup in the corner opens the chat. Once a day a bubble beside it names a topic and
 * its past questions; tapping it opens that topic. Gone for the day once tapped or closed. Never from 23:30 to 07:00
 * (Chotu's quiet hours) and never when [quiet] (result days, paused days). A Plus member's cup has a gold rim.
 */
@Composable
fun ChotuFab(hint: ChotuHint?, hindi: Boolean, quiet: Boolean, onOpenChat: () -> Unit, onOpenTopic: (ChotuHint) -> Unit, plus: Boolean = false) {
    val context = LocalContext.current
    val today = LocalDate.now().toString()
    var closed by remember(today) { mutableStateOf(hintPrefs(context).getString("closed", null) == today) }
    val show = hint != null && !closed && !quiet && !Jeetu.quietNow()
    LaunchedEffect(show, today) {
        if (show && hintPrefs(context).getString("shown", null) != today) {
            hintPrefs(context).edit().putString("shown", today).apply()
            Metrics.track("chotu_hint", JsonObject(mapOf("node" to JsonPrimitive(hint!!.paper.nodeId(hint.topic)), "act" to JsonPrimitive("shown"))))
        }
    }
    fun close() { hintPrefs(context).edit().putString("closed", today).apply(); closed = true }
    Column(horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (show) Surface(
            shape = RoundedCornerShape(16.dp, 16.dp, 4.dp, 16.dp), tonalElevation = 4.dp, shadowElevation = 4.dp,
            color = MaterialTheme.colorScheme.surface, modifier = Modifier.widthIn(max = 260.dp),
        ) {
            Row(verticalAlignment = Alignment.Top) {
                Column(Modifier.weight(1f, fill = false).clickable {
                    Metrics.track("chotu_hint", JsonObject(mapOf("node" to JsonPrimitive(hint!!.paper.nodeId(hint.topic)), "act" to JsonPrimitive("tap"))))
                    close(); onOpenTopic(hint)
                }.padding(start = 12.dp, top = 10.dp, bottom = 10.dp)) {
                    Text("${hint!!.paper.short} · ${hint.topic.name}", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.primary, maxLines = 2)
                    Text(
                        if (hindi) "UPSC ने इस पर ${hint.pyqs} सवाल पूछे हैं। देखें? →" else "UPSC has asked ${hint.pyqs} questions on this. Have a look? →",
                        style = MaterialTheme.typography.bodyMedium,
                    )
                }
                TextButton(onClick = { close() }, modifier = Modifier.semantics { contentDescription = if (hindi) "बंद करें" else "Close" }) { Text("✕") }
            }
        }
        val gold = plusGold()
        Box(
            Modifier.size(60.dp).shadow(6.dp, CircleShape).clip(CircleShape).background(MaterialTheme.colorScheme.primaryContainer)
                .then(if (plus) Modifier.border(2.5.dp, gold.rim, CircleShape) else Modifier)
                .clickable(onClick = onOpenChat).semantics { contentDescription = if (hindi) "${Brand.MASCOT_SHORT} से बात करें" else "Talk to ${Brand.MASCOT_SHORT}" },
            contentAlignment = Alignment.Center,
        ) { Kulhad(ChotuMood.HAPPY, 44.dp, rimColor = if (plus) gold.rim else null) }
    }
}
