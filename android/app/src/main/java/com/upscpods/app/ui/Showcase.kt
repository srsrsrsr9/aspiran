package com.upscpods.app.ui

import android.content.Context
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.upscpods.app.data.Memory
import com.upscpods.app.data.StagedProfile
import java.time.LocalDate
import java.time.temporal.ChronoUnit

/*
 * The pieces of the 5 Dec 2026 redesign that bring people back (owner: "small wins… time investment and achievements…
 * to come back again"): the garden's stage, private time invested, progress stamps, the first week (one new thing a
 * day), the shelf of everything inside, and the one Plus card on Today. All private, all "you against you": no
 * streaks, timers or public scores (content rules).
 */

private val PLUS_GOLD = Color(0xFFFFB547)
private val PLUS_DEEP = Color(0xFF2A1A10)

/** Garden stages by topics lit (the common papers have 59 topics). */
enum class GardenStage(val en: String, val hi: String, val from: Int) {
    SEED("Seed", "बीज", 0), SPROUT("Sprout", "अंकुर", 1), SAPLING("Sapling", "पौधा", 10), YOUNG_TREE("Young tree", "नया पेड़", 30), BANYAN("Banyan", "बरगद", 59);
    fun label(hindi: Boolean) = if (hindi) hi else en
    val next: GardenStage? get() = entries.getOrNull(ordinal + 1)
    companion object { fun of(lit: Int) = entries.last { lit >= it.from } }
}

/** Minutes with the app open, kept on this phone only. A session counts at most 30 minutes (a phone left open). */
object TimeInvested {
    private const val PREFS = "time_invested"
    private var since = 0L
    fun resume() { since = System.currentTimeMillis() }
    fun pause(context: Context) {
        if (since == 0L) return
        val mins = ((System.currentTimeMillis() - since) / 60_000L).coerceIn(0, 30)
        since = 0L
        if (mins == 0L) return
        val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        p.edit().putLong("total", p.getLong("total", 0L) + mins).apply()
    }
    /** Saved minutes plus the session running now, so Me isn't stuck at 0 until the app is first closed. */
    fun minutes(context: Context): Long = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getLong("total", 0L) +
        (if (since == 0L) 0L else ((System.currentTimeMillis() - since) / 60_000L).coerceIn(0, 30))
    fun label(m: Long, hindi: Boolean): String = when {
        m < 60 -> if (hindi) "$m मिनट" else "$m min"
        else -> if (hindi) "${m / 60} घंटे ${m % 60} मिनट" else "${m / 60} h ${m % 60} min"
    }
}

/** Stamps for progress, checked whenever what the person has done changes. Each is given once and never taken back. */
fun progressStamps(staged: StagedProfile, m: Memory, minutes: Long) {
    if (m.topicsMet >= 1) staged.award("first_leaf")
    if (m.topicsMet >= 10) staged.award("ten_leaves")
    if (m.topicsMet >= 30) staged.award("young_tree")
    if (m.chaiDone) staged.award("first_chai")
    if (m.answers >= 1) staged.award("first_answer")
    if (m.mocks >= 1) staged.award("first_mock")
    if (m.questions >= 100) staged.award("hundred_qs")
    if (minutes >= 60) staged.award("first_hour")
    // "In a pod" is awarded on the Pod tab (MainActivity): the automatic join at sign-in is not something they did.
}

/** The first week: one new part of Aspiran a day, so tomorrow always has something waiting. */
enum class WeekStep(val key: String, val en: String, val hi: String, val lineEn: String, val lineHi: String) {
    CHAI("chai", "Chai", "चाय", "Three news cards, each with an exam question", "तीन ख़बर-कार्ड, हर एक के साथ परीक्षा-सवाल"),
    LEARN("learn", "Learn", "सीखें", "Explainers, games and labs: learn by doing", "एक्सप्लेनर, गेम और लैब: करके सीखें"),
    MARKS("marks", "Marks", "अंक", "Get a Mains answer marked out of 10", "मेन्स उत्तर पर 10 में से अंक पाएँ"),
    PYQ("pyq", "PYQs", "PYQ", "Every UPSC paper since 2011, by topic", "2011 से हर UPSC पेपर, विषय के हिसाब से"),
    MOCK("mock", "Mock", "मॉक", "A quick mock in about 10 minutes", "लगभग 10 मिनट का क्विक मॉक"),
    GAME("game", "Game", "गेम", "District Dispatch: run a district", "डिस्ट्रिक्ट डिस्पैच: एक ज़िला चलाइए"),
    WEEK("week", "Week", "हफ़्ता", "See your first week in your own numbers", "अपना पहला हफ़्ता अपने आँकड़ों में देखें");
    fun label(hindi: Boolean) = if (hindi) hi else en
    fun line(hindi: Boolean) = if (hindi) lineHi else lineEn
}

class FirstWeek(context: Context) {
    private val prefs = context.applicationContext.getSharedPreferences("first_week", Context.MODE_PRIVATE)
    val start: LocalDate = prefs.getString("start", null)?.let { runCatching { LocalDate.parse(it) }.getOrNull() }
        ?: LocalDate.now().also { prefs.edit().putString("start", it.toString()).apply() }
    /** 0 on the first day. */
    fun dayIndex(today: LocalDate = LocalDate.now()) = ChronoUnit.DAYS.between(start, today).toInt().coerceAtLeast(0)
    fun done(): Set<String> = prefs.getStringSet("done", emptySet()).orEmpty()
    fun mark(step: WeekStep) { if (step.key !in done()) prefs.edit().putStringSet("done", done() + step.key).apply() }
    /** Shown for the first ten days, or until every step is done. */
    fun showing(today: LocalDate = LocalDate.now()) = dayIndex(today) < 10 && done().size < WeekStep.entries.size
    /** Today's spotlight: the first step not done whose day has come. */
    fun spotlight(today: LocalDate = LocalDate.now()): WeekStep? =
        WeekStep.entries.filterIndexed { i, _ -> i <= dayIndex(today) }.firstOrNull { it.key !in done() }
}

@Composable
fun FirstWeekCard(week: FirstWeek, tick: Int, hindi: Boolean, onOpen: (WeekStep) -> Unit) {
    val today = LocalDate.now()
    val done = androidx.compose.runtime.remember(tick) { week.done() }
    if (!week.showing(today)) return
    val day = week.dayIndex(today)
    val spot = week.spotlight(today)
    val tomorrow = WeekStep.entries.getOrNull(day + 1)?.takeIf { it.key !in done }
    FlatCard {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(if (hindi) "आपका पहला हफ़्ता · दिन ${minOf(day + 1, 7)} / 7" else "Your first week · day ${minOf(day + 1, 7)} of 7",
                style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                WeekStep.entries.forEachIndexed { i, s ->
                    val isDone = s.key in done
                    val isSpot = s == spot
                    val bg = when { isDone -> MaterialTheme.colorScheme.tertiary; isSpot -> MaterialTheme.colorScheme.primaryContainer; else -> MaterialTheme.colorScheme.surfaceVariant }
                    val fg = when { isDone -> MaterialTheme.colorScheme.onTertiary; isSpot -> MaterialTheme.colorScheme.onPrimaryContainer; else -> MaterialTheme.colorScheme.onSurfaceVariant }
                    Column(
                        Modifier.weight(1f).heightIn(min = 52.dp).clip(RoundedCornerShape(10.dp)).background(bg)
                            .then(if (isSpot) Modifier.border(2.dp, MaterialTheme.colorScheme.primary, RoundedCornerShape(10.dp)) else Modifier)
                            .clickable(role = Role.Button) { onOpen(s) }.padding(vertical = 6.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        Text(if (isDone) "✓" else "${i + 1}", color = fg, fontWeight = FontWeight.ExtraBold)
                        Text(s.label(hindi), color = fg, fontSize = 11.sp, maxLines = 1, overflow = TextOverflow.Clip)
                    }
                }
            }
            if (spot != null) {
                // One loud button on Today is enough (the Next card): this one is a quiet link (P, 6 Dec).
                Text((if (hindi) "आज: " else "Today: ") + spot.line(hindi) + "\u00A0→", style = MaterialTheme.typography.titleSmall,
                    color = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(8.dp)).clickable(role = Role.Button) { onOpen(spot) }.padding(vertical = 8.dp))
            }
            tomorrow?.let {
                Text((if (hindi) "कल खुलेगा: " else "Tomorrow: ") + it.label(hindi) + " · " + it.line(hindi),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}

/** The small line drawing on each shelf tile (P, 6 Dec: pictures, not coloured blocks). */
enum class ShelfIcon { CUP, PAPER, PLAY, PEN, BOOKS, MOCK, READ, AUDIO, MAP }

/** One tile on the "Everything inside" shelf. [plus] tiles carry the gold tag and open their free preview. */
class ShelfTile(val count: String, val label: String, val icon: ShelfIcon, val plus: Boolean = false, val onOpen: () -> Unit)

@Composable
fun EverythingShelf(tiles: List<ShelfTile>, hindi: Boolean) {
    if (tiles.isEmpty()) return
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(if (hindi) "Aspiran में सब कुछ" else "Everything inside Aspiran", style = MaterialTheme.typography.titleMedium)
        Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            tiles.forEach { t ->
                // One calm surface for every tile; the picture and the number do the work, and only Plus gets colour.
                Column(
                    Modifier.width(132.dp).height(150.dp).clip(RoundedCornerShape(16.dp)).background(MaterialTheme.colorScheme.surfaceVariant)
                        .then(if (t.plus) Modifier.border(1.dp, PLUS_GOLD, RoundedCornerShape(16.dp)) else Modifier)
                        .clickable(role = Role.Button, onClick = t.onOpen).padding(12.dp),
                    verticalArrangement = Arrangement.SpaceBetween,
                ) {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top) {
                        ShelfPicture(t.icon, if (t.plus) PLUS_GOLD else MaterialTheme.colorScheme.tertiary, Modifier.size(40.dp))
                        if (t.plus) {
                            androidx.compose.foundation.layout.Spacer(Modifier.weight(1f))
                            Text("PLUS", color = PLUS_DEEP, fontSize = 10.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 1.sp,
                                modifier = Modifier.clip(RoundedCornerShape(99.dp)).background(PLUS_GOLD).padding(horizontal = 6.dp, vertical = 1.dp))
                        }
                    }
                    Column {
                        Text(t.count, color = MaterialTheme.colorScheme.onSurface, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold, maxLines = 1)
                        Text(t.label, color = MaterialTheme.colorScheme.onSurfaceVariant, fontSize = 13.sp, lineHeight = 16.sp, maxLines = 3)
                    }
                }
            }
        }
    }
}

/** Simple line pictures, drawn, so they follow the theme and need no image files. */
@Composable
fun ShelfPicture(icon: ShelfIcon, color: Color, modifier: Modifier = Modifier) {
    androidx.compose.foundation.Canvas(modifier) {
        val w = size.width; val h = size.height
        val st = androidx.compose.ui.graphics.drawscope.Stroke(width = w * 0.07f, cap = androidx.compose.ui.graphics.StrokeCap.Round, join = androidx.compose.ui.graphics.StrokeJoin.Round)
        fun line(x1: Float, y1: Float, x2: Float, y2: Float) = drawLine(color, androidx.compose.ui.geometry.Offset(x1 * w, y1 * h), androidx.compose.ui.geometry.Offset(x2 * w, y2 * h), st.width, androidx.compose.ui.graphics.StrokeCap.Round)
        fun rect(x: Float, y: Float, rw: Float, rh: Float, r: Float = .08f) = drawRoundRect(color, androidx.compose.ui.geometry.Offset(x * w, y * h), androidx.compose.ui.geometry.Size(rw * w, rh * h), androidx.compose.ui.geometry.CornerRadius(r * w), style = st)
        when (icon) {
            ShelfIcon.CUP -> { // a kulhad with steam
                val p = androidx.compose.ui.graphics.Path().apply { moveTo(.2f * w, .42f * h); lineTo(.8f * w, .42f * h); lineTo(.7f * w, .9f * h); lineTo(.3f * w, .9f * h); close() }
                drawPath(p, color, style = st)
                line(.4f, .3f, .42f, .1f); line(.58f, .3f, .6f, .1f)
            }
            ShelfIcon.PAPER -> { rect(.2f, .08f, .6f, .84f); line(.32f, .3f, .68f, .3f); line(.32f, .46f, .68f, .46f); line(.32f, .62f, .55f, .62f) }
            ShelfIcon.PLAY -> {
                drawCircle(color, .4f * w, androidx.compose.ui.geometry.Offset(.5f * w, .5f * h), style = st)
                val p = androidx.compose.ui.graphics.Path().apply { moveTo(.43f * w, .34f * h); lineTo(.66f * w, .5f * h); lineTo(.43f * w, .66f * h); close() }
                drawPath(p, color)
            }
            ShelfIcon.PEN -> { line(.25f, .8f, .72f, .2f); line(.72f, .2f, .82f, .3f); line(.82f, .3f, .35f, .9f); line(.35f, .9f, .2f, .92f); line(.2f, .92f, .25f, .8f) }
            ShelfIcon.BOOKS -> { rect(.12f, .2f, .2f, .7f, .03f); rect(.36f, .1f, .2f, .8f, .03f); line(.66f, .22f, .86f, .86f); line(.66f, .22f, .58f, .9f) }
            ShelfIcon.MOCK -> { rect(.18f, .1f, .64f, .82f); line(.3f, .32f, .38f, .4f); line(.38f, .4f, .5f, .26f); line(.56f, .34f, .7f, .34f); line(.3f, .62f, .7f, .62f); line(.3f, .76f, .6f, .76f) }
            ShelfIcon.READ -> { line(.5f, .25f, .5f, .85f); rect(.1f, .2f, .4f, .65f, .04f); rect(.5f, .2f, .4f, .65f, .04f) }
            ShelfIcon.AUDIO -> {
                drawArc(color, 180f, 180f, false, androidx.compose.ui.geometry.Offset(.15f * w, .15f * h), androidx.compose.ui.geometry.Size(.7f * w, .7f * h), style = st)
                rect(.12f, .5f, .16f, .3f, .05f); rect(.72f, .5f, .16f, .3f, .05f)
            }
            ShelfIcon.MAP -> { // a district map with a pin
                val p = androidx.compose.ui.graphics.Path().apply { moveTo(.1f * w, .3f * h); lineTo(.38f * w, .18f * h); lineTo(.62f * w, .3f * h); lineTo(.9f * w, .18f * h); lineTo(.9f * w, .82f * h); lineTo(.62f * w, .94f * h); lineTo(.38f * w, .82f * h); lineTo(.1f * w, .94f * h); close() }
                drawPath(p, color, style = st); line(.38f, .18f, .38f, .82f); line(.62f, .3f, .62f, .94f)
            }
        }
    }
}

/** The one Plus card on Today, below the day's work. */
@Composable
fun PlusTodayCard(hindi: Boolean, onOpen: () -> Unit) {
    Column(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp)).background(PLUS_DEEP).padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        Text("ASPIRAN PLUS", color = PLUS_GOLD, fontWeight = FontWeight.ExtraBold, fontSize = 12.sp, letterSpacing = 1.6.sp)
        Text(if (hindi) "देखिए आपके अंक कहाँ छूट रहे हैं" else "See where your marks slip away", color = Color.White, style = MaterialTheme.typography.titleLarge)
        Text(if (hindi) "हर मॉक का विश्लेषण, हर गलती की दोहराई, उत्तरों पर बिना सीमा अंक।" else "Every mock analysed, every miss revised, answers marked without limit.",
            color = Color(0xFFE6D6C6), style = MaterialTheme.typography.bodyMedium)
        Button(onClick = onOpen, modifier = Modifier.fillMaxWidth().padding(top = 6.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PLUS_GOLD, contentColor = PLUS_DEEP)) {
            Text(if (hindi) "Plus में क्या है, देखें" else "See what Plus adds", fontWeight = FontWeight.Bold)
        }
    }
}

/** The top of Today: greeting line with the garden's stage, and leaves due for water. */
@Composable
fun GardenLine(lit: Int, due: Int, hindi: Boolean, onWater: () -> Unit, onGarden: () -> Unit) {
    val stage = GardenStage.of(lit)
    FlatCard(Modifier.clickable(onClick = onGarden)) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text((if (hindi) "आपका बगीचा · " else "Your garden · ") + stage.label(hindi), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
                    Text(if (hindi) "59 में से $lit विषय जले" else "$lit of 59 topics lit", style = MaterialTheme.typography.titleMedium)
                }
                if (due > 0) TextButton(onClick = onWater) { Text(if (hindi) "पानी दें ($due)" else "Water $due") }
            }
            LeafRow(minOf(lit, 59), 59, due = minOf(due, lit))
            stage.next?.let { n ->
                Text(if (hindi) "${n.from - lit} और विषय, और यह ${n.label(true)} बनेगा।" else "${n.from - lit} more and it becomes a ${n.label(false)}.",
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}

/** Me's top card: the garden, private time invested and counts, and the stamps so far. */
@Composable
fun MeProgressCard(lit: Int, minutes: Long, questions: Int, days: Int, stamps: Int, hindi: Boolean, onStamps: () -> Unit) {
    val stage = GardenStage.of(lit)
    FlatCard {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text((if (hindi) "आपका बगीचा · " else "Your garden · ") + stage.label(hindi), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.tertiary)
            LeafRow(minOf(lit, 59), 59)
            Row(Modifier.fillMaxWidth()) {
                listOf(TimeInvested.label(minutes, hindi) to (if (hindi) "लगाए" else "invested"),
                    "$questions" to (if (hindi) "सवाल" else "questions"),
                    "$days" to (if (hindi) "दिन" else if (days == 1) "day" else "days")).forEach { (n, l) ->
                    Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(n, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.ExtraBold)
                        Text(l, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
            Box(Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(Brush.horizontalGradient(listOf(MaterialTheme.colorScheme.primaryContainer, MaterialTheme.colorScheme.surface)))
                .clickable(onClick = onStamps).padding(12.dp)) {
                Text((if (hindi) "स्टैम्प: $stamps · सब देखें →" else "Stamps: $stamps · see them all →"), fontWeight = FontWeight.Bold)
            }
            Text(if (hindi) "सिर्फ़ आपको दिखता है।" else "Only you see this.", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}

/** Learn's second way in, beside the syllabus: every format, one tap each. */
@Composable
fun LearnFormatsRow(hindi: Boolean, formats: List<Pair<String, () -> Unit>>) {
    Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(if (hindi) "फ़ॉर्मेट:" else "By format:", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
        formats.forEach { (label, go) ->
            androidx.compose.material3.AssistChip(onClick = go, label = { Text(label) })
        }
    }
}
