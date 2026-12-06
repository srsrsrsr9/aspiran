@file:OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)

package com.upscpods.app.ui

import android.content.Context
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.keyframes
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.border
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.scale
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.upscpods.app.data.Fsrs
import com.upscpods.app.data.MapNode
import com.upscpods.app.data.MapState
import com.upscpods.app.data.Metrics
import com.upscpods.app.data.Pyq
import com.upscpods.app.data.SYLLABUS
import com.upscpods.app.data.SyllabusMap
import com.upscpods.app.data.nodeId
import com.upscpods.app.data.syllabusNode
import kotlinx.serialization.Serializable
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put
import java.time.LocalDate
import java.time.temporal.ChronoUnit

/*
 * The 60-second win (owner, 4-5 Dec 2026). Today opens on one real UPSC Prelims question tied to its syllabus topic.
 * One tap lights that topic's leaves in the garden. The web copy is server/public/app/win.js; keep the two in step.
 *
 * - Trigger: last night's guess (Close the Day), the topic picked for today, or a topic due a recall check.
 * - Action: one tap. Three a day at most, then it ends.
 * - Reward: the leaf blooms (0.6 s, none when animations are off, one light buzz) and a reveal that changes each time,
 *   always an exam fact. What varies is what you learn, never what you earn.
 * - Investment: honest leaves. A new topic answered becomes Met, right or wrong, and comes back for a recall check;
 *   a pass a week or more later turns it deep green. Then you pick tomorrow's topic.
 * No streaks, timers, scores or "AI".
 */

@Serializable
data class WinEntry(
    val id: String, val node: String, val why: String, val guessed: Int? = null,
    val pick: Int? = null, val right: Boolean? = null, val before: String? = null, val after: String? = null, val kind: String? = null,
)

@Serializable
data class WinDay(val list: List<WinEntry> = emptyList(), val go: Boolean = false, val finished: Boolean = false)

@Serializable
data class WinPick(val node: String, val forDay: String)

@Serializable
data class WinGuess(val forDay: String, val node: String, val id: String, val pick: Int)

class QuickWins(context: Context, private val map: SyllabusMap) {
    private val prefs = context.getSharedPreferences("quick_win", Context.MODE_PRIVATE)
    /** Wins count as answered questions on Me and in the weekly numbers, like any other question. */
    private val effort = com.upscpods.app.data.EffortLog(context)
    private val json = Json { ignoreUnknownKeys = true }
    private inline fun <reified T> read(key: String): T? = prefs.getString(key, null)?.let { runCatching { json.decodeFromString<T>(it) }.getOrNull() }
    private inline fun <reified T> write(key: String, v: T?) = prefs.edit().apply { if (v == null) remove(key) else putString(key, json.encodeToString(v)) }.apply()

    fun day(d: LocalDate): WinDay = read<WinDay>("day:$d") ?: WinDay()
    fun saveDay(d: LocalDate, w: WinDay) { write("day:$d", w); prefs.edit().remove("day:${d.minusDays(3)}").apply() }
    var seen: List<String>
        get() = read<List<String>>("seen") ?: emptyList()
        set(v) = write("seen", v.takeLast(600))
    var next: WinPick?
        get() = read<WinPick>("next")
        set(v) = write("next", v)
    var guess: WinGuess?
        get() = read<WinGuess>("guess")
        set(v) = write("guess", v)

    fun state(node: String, day: LocalDate) = map.nodes()[node]?.state(day) ?: MapState.NONE
    fun nodes() = map.nodes()

    /** Answering: a new topic becomes Met either way (a miss brings it back tomorrow); a met one gets a recall check. */
    fun light(node: String, right: Boolean, day: LocalDate) {
        val n = map.nodes()[node]
        if (n == null) {
            val f = Fsrs.review(null, if (right) Fsrs.GOOD else Fsrs.AGAIN, day)
            map.putNode(node, MapNode(day.toString(), "", f.stability, f.difficulty, f.last.toString(), f.due.toString()))
        } else map.putNode(node, n.check(if (right) Fsrs.GOOD else Fsrs.AGAIN, day))
        effort.answer(node, right, day)
    }
}

/** The past questions that work as a one-tap win, by topic node: Prelims, official answer, four options, phone-sized. */
class WinBank(all: List<Pyq>) {
    val byNode: Map<String, List<Pyq>> = buildMap<String, MutableList<Pyq>> {
        all.forEach { pq -> pq.q.nodes.mapNotNull { id -> syllabusNode(id)?.let { (p, t) -> t?.let { p.nodeId(it) } } }.distinct().forEach { getOrPut(it) { mutableListOf() }.add(pq) } }
    }
    private val usableByNode = byNode.mapValues { (_, l) -> l.filter(::usable) }
    private fun usable(pq: Pyq): Boolean {
        val a = pq.paper.answerOf(pq.q)
        return !pq.paper.mains && a != null && a in 0..3 && pq.q.en.options.size == 4 && pq.q.passage == null && pq.q.en.q.length <= 420
    }
    fun rows(node: String) = usableByNode[node].orEmpty()
    fun find(node: String, id: String) = rows(node).firstOrNull { it.id == id } ?: byNode[node]?.firstOrNull { it.id == id }
    fun isEmpty() = usableByNode.values.all { it.isEmpty() }
}

private val WIN_PAPERS = listOf("prelims", "gs1", "gs2", "gs3")
const val WINS_PER_DAY = 3

/** Topics not yet met with questions to ask, most-asked first, round the papers in turn. */
fun nextTopics(bank: WinBank, wins: QuickWins, day: LocalDate, n: Int = 3): List<String> {
    val lists = WIN_PAPERS.mapNotNull { id -> SYLLABUS.firstOrNull { it.id == id } }.map { p ->
        p.topics.map { p.nodeId(it) }.filter { bank.rows(it).isNotEmpty() && wins.state(it, day) == MapState.NONE }.sortedByDescending { bank.byNode[it]?.size ?: 0 }
    }
    val out = mutableListOf<String>()
    var i = 0
    while (out.size < n && lists.any { it.size > i }) { lists.forEach { l -> l.getOrNull(i)?.let { if (out.size < n) out += it } }; i++ }
    return out
}

private fun fresh(bank: WinBank, wins: QuickWins, node: String, skip: Set<String>): Pyq? {
    val seen = wins.seen.toSet()
    return bank.rows(node).firstOrNull { it.id !in seen && it.id !in skip }
}

/** The next win: last night's guess, a topic due a recall check, the topic picked for today, then the most-asked new one. */
private fun pickNext(bank: WinBank, wins: QuickWins, day: LocalDate, taken: List<WinEntry>): WinEntry? {
    val skip = taken.map { it.id }.toSet()
    wins.guess?.takeIf { it.forDay == day.toString() && it.id !in skip }?.let { g -> bank.find(g.node, g.id)?.let { return WinEntry(it.id, g.node, "guess", guessed = g.pick) } }
    wins.nodes().filter { (id, n) -> n.isDue(day) && syllabusNode(id) != null && taken.none { it.node == id } }.entries.sortedBy { it.value.due }
        .forEach { (node, _) -> fresh(bank, wins, node, skip)?.let { return WinEntry(it.id, node, "due") } }
    wins.next?.takeIf { it.forDay <= day.toString() && taken.none { t -> t.node == it.node } }?.let { p -> fresh(bank, wins, p.node, skip)?.let { return WinEntry(it.id, p.node, "picked") } }
    nextTopics(bank, wins, day, 4).filter { n -> taken.none { it.node == n } }.forEach { node -> fresh(bank, wins, node, skip)?.let { return WinEntry(it.id, node, "new") } }
    return null
}

/** Today's wins, growing by one only when "One more" is pressed. */
private fun dayWins(bank: WinBank, wins: QuickWins, day: LocalDate): WinDay {
    var d = wins.day(day)
    val last = d.list.lastOrNull()
    if ((last == null || (last.pick != null && d.go)) && d.list.size < WINS_PER_DAY) {
        d = d.copy(list = d.list + listOfNotNull(pickNext(bank, wins, day, d.list)), go = false)
        wins.saveDay(day, d)
    }
    return d
}

private fun topicName(node: String) = syllabusNode(node)?.second?.name ?: node
private fun shortName(name: String) = name.split(':', ',').first().trim()
private fun paperShort(node: String) = syllabusNode(node)?.first?.short ?: ""
private val LETTER = "abcd"

private fun rewardKind(pq: Pyq, bank: WinBank, list: List<WinEntry>, at: Int, node: String, day: LocalDate): String {
    val last = list.take(at).mapNotNull { it.kind }.lastOrNull()
    val kinds = listOfNotNull("asked", "again".takeIf { bank.byNode[node].orEmpty().any { it.paper.year != pq.paper.year } }, "progress").filter { it != last }
    return kinds[((day.toEpochDay() + at * 7 + pq.id.length) % kinds.size).toInt()]
}

private fun reveal(e: WinEntry, pq: Pyq, bank: WinBank, wins: QuickWins, day: LocalDate): Pair<String, String> {
    val all = bank.byNode[e.node].orEmpty(); val short = shortName(topicName(e.node))
    return when (e.kind) {
        "again" -> all.first { it.paper.year != pq.paper.year && it.id != pq.id }.let { o -> "UPSC came back to $short in ${o.paper.year}" to "“${o.q.en.q.lineSequence().first().take(180)}”" }
        "progress" -> {
            val p = syllabusNode(e.node)!!.first
            val lit = p.topics.count { wins.state(p.nodeId(it), day) != MapState.NONE }
            "${p.short}: $lit of ${p.topics.size} topics lit" to if (lit == p.topics.size) "The whole paper is lit. Now make it deep green." else "${p.topics.size - lit} to go. Every one has questions waiting."
        }
        else -> "Asked by UPSC" to "${pq.label}.${if (all.size > 1) " $short has had ${all.size} questions in the papers we hold." else ""}"
    }
}

private fun leafLine(e: WinEntry, pq: Pyq, wins: QuickWins, day: LocalDate): String {
    val short = shortName(topicName(e.node))
    val due = wins.nodes()[e.node]?.due?.let { LocalDate.parse(it) }
    val gap = due?.let { ChronoUnit.DAYS.between(day, it) } ?: 1L
    val whenText = if (gap <= 1) "tomorrow" else "in $gap days"
    val ans = LETTER[pq.paper.answerOf(pq.q) ?: 0]
    return when {
        e.before == MapState.NONE.name && e.right == true -> "Right. $short is lit: Met. It comes back $whenText for a recall check."
        e.before == MapState.NONE.name -> "It's ($ans). You've met $short now, so it's lit light green. It comes back $whenText."
        e.after != e.before && (e.after == MapState.RECALL.name || e.after == MapState.USE.name) -> "Recalled after a gap. $short just turned deep green: that's real memory."
        e.right == true -> "Right. $short stays ${MapState.valueOf(e.after ?: "MET").label}; next check $whenText."
        else -> "It's ($ans). $short comes back $whenText. Getting it then counts more than getting it now."
    }
}

/** A leaf in the garden's colours; it blooms once when [bloom] is set, unless animations are off. */
@Composable
private fun WinLeaf(state: String?, bloom: Boolean) {
    val reduced = reducedMotion()
    val s = remember { Animatable(if (bloom && !reduced) 0.3f else 1f) }
    LaunchedEffect(bloom) { if (bloom && !reduced) s.animateTo(1f, keyframes { durationMillis = 600; 1.35f at 360 }) }
    val fill = when (state) { MapState.MET.name -> Color(0xFF8FD19E); MapState.RECALL.name, MapState.USE.name -> Color(0xFF2F8F4E); else -> Color.Transparent }
    Canvas(Modifier.size(30.dp, 22.dp).scale(s.value)) {
        val w = size.width; val h = size.height
        val p = Path().apply { moveTo(w * .07f, h / 2); quadraticTo(w / 2, -h * .1f, w * .93f, h / 2); quadraticTo(w / 2, h * 1.1f, w * .07f, h / 2); close() }
        drawPath(p, fill); drawPath(p, Color(0xFF5C9A6A), style = Stroke(1.5f * density))
        drawLine(Color(0xFF3D6B48), Offset(w * .18f, h / 2), Offset(w * .8f, h / 2), strokeWidth = density)
        if (state == MapState.USE.name) drawCircle(Color(0xFFF2A93B), radius = 3.2f * density, center = Offset(w * .9f, h * .2f))
    }
}

/** The card at the top of Today. [onLit] refreshes the garden below. */
@Composable
fun QuickWinCard(bank: WinBank, wins: QuickWins, onLit: () -> Unit, onOpenTopic: (String) -> Unit) {
    if (bank.isEmpty()) return
    var tick by remember { mutableIntStateOf(0) }
    val haptics = LocalHapticFeedback.current
    val day = LocalDate.now()
    val d = remember(tick) { dayWins(bank, wins, day) }
    val e = d.list.lastOrNull() ?: return
    val done = d.list.count { it.pick != null }
    val accent = MaterialTheme.colorScheme.primary
    val save = { nd: WinDay -> wins.saveDay(day, nd); tick++ }
    if (d.finished) return WinDoneCard(bank, wins, d, day) { tick++ }
    val pq = bank.find(e.node, e.id) ?: return
    val answer = pq.paper.answerOf(pq.q) ?: return
    val more = e.pick != null && done < WINS_PER_DAY && pickNext(bank, wins, day, d.list) != null
    FlatCard(Modifier.border(1.dp, accent.copy(alpha = 0.35f), RoundedCornerShape(12.dp))) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(when { e.why == "due" -> "Back for a recall check"; e.why == "guess" -> "Last night's guess"; d.list.indexOf(e) == 0 -> "Your 60-second win"; else -> "One more, about 40 seconds" },
                    style = MaterialTheme.typography.labelLarge, color = accent, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                Text("${minOf(done + if (e.pick == null) 1 else 0, WINS_PER_DAY)} / $WINS_PER_DAY", style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            Text("${paperShort(e.node)} · ${shortName(topicName(e.node))}", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (e.why == "guess" && e.guessed != null && e.pick == null) Text("Last night you guessed (${LETTER[e.guessed]}). Now answer it for real.", style = MaterialTheme.typography.bodySmall)
            Text(pq.q.en.q, fontFamily = ReadingFont, style = MaterialTheme.typography.bodyLarge)
            pq.q.en.options.forEachIndexed { i, o ->
                val mark = when { e.pick == null -> null; i == answer -> "✓ "; i == e.pick -> "○ "; else -> null }
                OutlinedButton(
                    onClick = click@{
                        if (e.pick != null) return@click
                        val right = i == answer
                        val before = wins.state(e.node, day)
                        wins.light(e.node, right, day)
                        val at = d.list.indexOf(e)
                        val done1 = e.copy(pick = i, right = right, before = before.name, after = wins.state(e.node, day).name, kind = rewardKind(pq, bank, d.list, at, e.node, day))
                        wins.seen = wins.seen + pq.id
                        haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                        Metrics.track("quick_win", buildJsonObject { put("node", e.node); put("right", if (right) 1 else 0); put("kind", done1.kind); put("why", e.why) })
                        save(d.copy(list = d.list.toMutableList().also { it[at] = done1 }))
                        onLit()
                    },
                    enabled = e.pick == null || i == answer || i == e.pick,
                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                ) { Text("${mark ?: ""}(${LETTER[i]}) $o", modifier = Modifier.fillMaxWidth()) }
            }
            if (e.pick != null) {
                Column(
                    Modifier.fillMaxWidth().background(Color(0xFF8FD19E).copy(alpha = 0.14f), RoundedCornerShape(12.dp)).padding(12.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        WinLeaf(e.after, bloom = true)
                        Text(leafLine(e, pq, wins, day), fontWeight = FontWeight.Bold, style = MaterialTheme.typography.bodyMedium)
                    }
                    val (k, v) = reveal(e, pq, bank, wins, day)
                    Text("$k: $v", style = MaterialTheme.typography.bodyMedium)
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                        if (more) Button(onClick = { save(wins.day(day).copy(go = true)) }, modifier = Modifier.height(MainActionHeight)) { Text(if (done == WINS_PER_DAY - 1) "Last one" else "One more") }
                        else Button(onClick = { save(wins.day(day).copy(finished = true)) }, modifier = Modifier.height(MainActionHeight)) { Text("See today's garden") }
                        TextButton(onClick = { onOpenTopic(e.node) }) { Text("Open the topic") }
                    }
                }
            }
        }
    }
}

@Composable
private fun WinDoneCard(bank: WinBank, wins: QuickWins, d: WinDay, day: LocalDate, onPick: () -> Unit) {
    val lit = d.list.filter { it.pick != null }
    val deeper = lit.count { it.after != it.before }
    val tomorrow = day.plusDays(1).toString()
    val picked = wins.next
    val choices = remember(d) { nextTopics(bank, wins, day, 3) }
    FlatCard {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) { lit.forEach { WinLeaf(it.after, bloom = false) } }
            Text("Today's three are done.", style = MaterialTheme.typography.titleLarge)
            Text(if (deeper > 0) "$deeper topic${if (deeper == 1) "" else "s"} grew a shade in the garden today. They stay lit." else "Every one of them comes back just before you'd forget it.",
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (choices.isNotEmpty()) {
                Text("Which topic should tomorrow grow?", style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold)
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    choices.forEach { node ->
                        FilterChip(selected = picked?.node == node && picked?.forDay == tomorrow,
                            onClick = { wins.next = WinPick(node, tomorrow); Metrics.track("quick_win_pick", buildJsonObject { put("node", node) }); onPick() },
                            label = { Text("${paperShort(node)} · ${shortName(topicName(node))}") })
                    }
                }
                picked?.takeIf { it.forDay == tomorrow }?.let { p ->
                    Text("Tomorrow opens with ${shortName(topicName(p.node))}. Close the Day tonight for a guess at it.",
                        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }
        }
    }
}

/** Close the Day: one optional guess at tomorrow's first question. No answer tonight (pretesting). */
@Composable
fun WinGuessSection(bank: WinBank, wins: QuickWins) {
    if (bank.isEmpty()) return
    var tick by remember { mutableIntStateOf(0) }
    val tomorrow = LocalDate.now().plusDays(1)
    val g = remember(tick) { wins.guess?.takeIf { it.forDay == tomorrow.toString() } }
    val node = g?.node ?: wins.next?.takeIf { it.forDay == tomorrow.toString() }?.node ?: nextTopics(bank, wins, LocalDate.now(), 1).firstOrNull() ?: return
    val pq = (g?.let { bank.find(it.node, it.id) } ?: fresh(bank, wins, node, emptySet())) ?: return
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Text("A guess for tomorrow (optional)", style = MaterialTheme.typography.titleMedium)
        Text("Guess now, find out in the morning. A guess before you learn makes the answer stick better.", style = MaterialTheme.typography.bodySmall)
        Text(pq.q.en.q, fontFamily = ReadingFont, style = MaterialTheme.typography.bodyMedium)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            pq.q.en.options.forEachIndexed { i, o ->
                FilterChip(selected = g?.pick == i, onClick = { wins.guess = WinGuess(tomorrow.toString(), node, pq.id, i); tick++ }, label = { Text("(${LETTER[i]}) $o") })
            }
        }
        if (g != null) Text("Saved. The answer's in tomorrow's first win.", style = MaterialTheme.typography.bodySmall)
    }
}
