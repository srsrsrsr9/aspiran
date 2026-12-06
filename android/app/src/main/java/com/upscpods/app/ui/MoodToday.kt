package com.upscpods.app.ui

import android.content.Context
import androidx.annotation.DrawableRes
import androidx.compose.foundation.Image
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.upscpods.app.R
import com.upscpods.app.data.Metrics
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import java.time.LocalTime

/**
 * Today by mood (owner approved the mockup, 6 Dec 2026: https://claude.ai/artifact/XaKUfg44m2E6mALFHHfwTD).
 * Six chips, one picked by the hour, and one hero card with a real picture and one button. A chip the person picks
 * is remembered for that part of the day. Every mood leads to something the app already has; no streaks (house rule),
 * no Plus on Today (the GET PLUS pill in the top bar is the door).
 */
enum class TodayMood(val key: String, val en: String, val hi: String) {
    FOCUS("focus", "Focus", "फ़ोकस"),
    QUICK("quick", "Quick win", "झटपट जीत"),
    PLAY("play", "Play", "खेलें"),
    BINGE("binge", "Binge", "लगातार देखें"),
    TALK("talk", "Talk it out", "बात करें"),
    WIND("wind", "Wind down", "दिन समेटें");

    fun label(hindi: Boolean) = if (hindi) hi else en
}

/** The five parts of the day the app picks a mood for, and its own pick for each (the mockup's hours). */
enum class DaySlot(val en: String, val hi: String, val pick: TodayMood) {
    MORNING("mornings", "सुबह", TodayMood.FOCUS),
    MIDDAY("lunchtime", "दोपहर", TodayMood.QUICK),
    AFTERNOON("afternoons", "शाम से पहले", TodayMood.PLAY),
    EVENING("evenings", "शाम", TodayMood.TALK),
    NIGHT("nights", "रात", TodayMood.WIND);

    companion object {
        fun of(t: LocalTime): DaySlot = when (t.hour) {
            in 5..10 -> MORNING
            in 11..14 -> MIDDAY
            in 15..17 -> AFTERNOON
            in 18..20 -> EVENING
            else -> NIGHT
        }
    }
}

/** What the person picked for each part of the day, kept on the phone. */
class MoodSlots(context: Context) {
    private val prefs = context.applicationContext.getSharedPreferences("mood_slots", Context.MODE_PRIVATE)
    fun chosen(slot: DaySlot): TodayMood? = prefs.getString(slot.name, null)?.let { k -> TodayMood.entries.firstOrNull { it.key == k } }
    fun choose(slot: DaySlot, mood: TodayMood) { prefs.edit().putString(slot.name, mood.key).apply() }
}

/** What each mood's card says and does. [pictureRes] null: the card shows [quick] (the 60-second question) instead. */
private class MoodCard(val mood: TodayMood, @DrawableRes val pictureRes: Int?, val kicker: String, val title: String, val sub: String,
                       val cta: String, val leaves: String, val onGo: () -> Unit)

@Composable
fun MoodToday(
    hindi: Boolean,
    leaves: Int,
    chaiDone: Boolean,
    mainsTopic: String,
    quick: @Composable () -> Unit,
    /** False when there are no past questions on the phone yet (a first open offline): Quick win opens Practice instead. */
    quickReady: Boolean = true,
    onPractice: () -> Unit = {},
    onChai: () -> Unit,
    onAnswer: () -> Unit,
    onPlay: () -> Unit,
    onBinge: () -> Unit,
    onTalk: () -> Unit,
    onWind: () -> Unit,
    onGarden: () -> Unit,
    now: LocalTime = LocalTime.now(),
) {
    val context = LocalContext.current
    val slots = remember { MoodSlots(context) }
    val slot = DaySlot.of(now)
    val remembered = remember(slot) { slots.chosen(slot) }
    var picked by remember(slot) { mutableStateOf(remembered ?: slot.pick) }
    var changed by remember(slot) { mutableStateOf(false) }
    fun t(en: String, hi: String) = if (hindi) hi else en

    val greeting = when (slot) {
        DaySlot.MORNING -> t("Good morning", "सुप्रभात")
        DaySlot.MIDDAY, DaySlot.AFTERNOON -> t("Good afternoon", "नमस्ते")
        DaySlot.EVENING -> t("Good evening", "शुभ संध्या")
        DaySlot.NIGHT -> t("Late night", "देर रात")
    }
    val card = when (picked) {
        // Mornings start with the day's Chai until it's read; then Focus is one real Mains answer, marked.
        TodayMood.FOCUS -> if (!chaiDone) MoodCard(picked, R.drawable.mood_focus, t("FOCUS · ABOUT 5 MIN", "फ़ोकस · लगभग 5 मिनट"),
            t("Start with today's Chai", "आज की चाय से शुरू करें"),
            t("Three news cards that matter for UPSC, each ending with one exam question.", "UPSC के काम की तीन ख़बरें, हर एक के बाद एक परीक्षा-सवाल।"),
            t("Read today's Chai", "आज की चाय पढ़ें"), t("Each question you answer lights a leaf", "हर सही-गलत जवाब एक पत्ता जलाता है"), onChai)
        else MoodCard(picked, R.drawable.mood_focus, t("DEEP WORK · ABOUT 10 MIN", "गहरा काम · लगभग 10 मिनट"),
            t("Write one answer, get it marked", "एक उत्तर लिखें, अंक पाएँ"),
            t("A real Mains question on $mainsTopic. Write for 7 minutes, see your marks out of 10, then win them back.",
                "$mainsTopic पर मेन्स का असली सवाल। 7 मिनट लिखें, 10 में से अंक देखें, फिर वापस जीतें।"),
            t("Start writing", "लिखना शुरू करें"), t("A marked answer grows your garden", "जाँचा गया उत्तर बगीचा बढ़ाता है"), onAnswer)
        TodayMood.QUICK -> if (quickReady) MoodCard(picked, null, "", "", "", "", "", {})
        else MoodCard(picked, R.drawable.mood_dispatch, t("QUICK WIN · 2 MIN", "झटपट जीत · 2 मिनट"),
            t("A few quick questions", "कुछ झटपट सवाल"),
            t("Real Prelims questions on your topics. Right or wrong, you learn why.", "आपके विषयों पर प्रीलिम्स के असली सवाल। सही हो या गलत, कारण समझ आता है।"),
            t("Start", "शुरू करें"), t("Each answer lights a leaf", "हर जवाब एक पत्ता जलाता है"), onPractice)
        TodayMood.PLAY -> MoodCard(picked, R.drawable.mood_play, t("NOT FEELING IT · PLAY", "मन नहीं? खेलिए"),
            t("District Dispatch", "डिस्ट्रिक्ट डिस्पैच"),
            t("Run a district for five days: floods, budgets and hard calls. Every choice is a UPSC topic.",
                "पाँच दिन एक ज़िला चलाइए: बाढ़, बजट और कड़े फ़ैसले। हर फ़ैसला UPSC का एक विषय।"),
            t("Play", "खेलें"), t("About 15 minutes. It ends with what you learned", "लगभग 15 मिनट। अंत में आपने क्या सीखा"), onPlay)
        TodayMood.BINGE -> MoodCard(picked, R.drawable.mood_binge, t("BINGE · ONE AFTER ANOTHER", "लगातार · एक के बाद एक"),
            t("Explainers and games from your syllabus", "आपके सिलेबस से एक्सप्लेनर और गेम"),
            t("Short pieces back to back. Flip, sort, match, and see the pattern.", "छोटे-छोटे टुकड़े, एक के बाद एक। पलटें, छाँटें, मिलाएँ।"),
            t("Start", "शुरू करें"), t("Each piece you finish counts on your topics", "हर पूरा टुकड़ा आपके विषयों में गिना जाता है"), onBinge)
        TodayMood.TALK -> MoodCard(picked, R.drawable.mood_talk, t("TALK IT OUT · POD", "बात करें · पॉड"),
            t("Your pod", "आपका पॉड"),
            t("See who studied today and say hello. Or ask Chotu anything.", "देखें आज किसने पढ़ा, और नमस्ते कहें। या छोटू से कुछ भी पूछें।"),
            t("Open your pod", "अपना पॉड खोलें"), t("Studying with others is how most people keep going", "साथ पढ़ना ही ज़्यादातर लोगों को आगे बढ़ाता है"), onTalk)
        TodayMood.WIND -> MoodCard(picked, R.drawable.mood_wind, t("WIND DOWN · 4 MIN", "दिन समेटें · 4 मिनट"),
            t("Close the day", "दिन पूरा करें"),
            t("See what grew today and pick tomorrow's topic.", "देखें आज क्या बढ़ा, और कल का विषय चुनें।"),
            t("Close the day", "दिन पूरा करें"), t("Tomorrow starts where you leave it", "कल वहीं से शुरू होगा जहाँ आप छोड़ेंगे"), onWind)
    }

    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(greeting, style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.weight(1f))
            // The garden pill: leaves only (no streaks, house rule). It opens the garden on Learn.
            Row(
                Modifier.clip(RoundedCornerShape(99.dp)).border(1.dp, MaterialTheme.colorScheme.outlineVariant, RoundedCornerShape(99.dp))
                    .clickable(role = Role.Button, onClick = onGarden).padding(horizontal = 12.dp, vertical = 6.dp),
                verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp),
            ) {
                LeafGlyph(Modifier.size(16.dp))
                Text(if (hindi) "$leaves पत्ते" else "$leaves " + if (leaves == 1) "leaf" else "leaves", fontWeight = FontWeight.Bold, color = LEAF_TEXT)
            }
        }
        Text(t("What are you in the mood for?", "आज किस मूड में हैं?"), fontFamily = ReadingFont, fontWeight = FontWeight.ExtraBold, fontSize = 26.sp, lineHeight = 32.sp)
        // The picked chip is always in view (it sat cut off at the right edge on a narrow screen).
        val chipScroll = rememberScrollState()
        val density = androidx.compose.ui.platform.LocalDensity.current
        androidx.compose.runtime.LaunchedEffect(picked) {
            val px = with(density) { (picked.ordinal * 104).dp.toPx() }.toInt()
            chipScroll.animateScrollTo((px - with(density) { 40.dp.toPx() }.toInt()).coerceAtLeast(0))
        }
        Row(Modifier.fillMaxWidth().horizontalScroll(chipScroll), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            TodayMood.entries.forEach { m ->
                val on = m == picked
                Box(
                    Modifier.clip(RoundedCornerShape(99.dp))
                        .background(if (on) MaterialTheme.colorScheme.onSurface else Color.Transparent)
                        .border(1.5.dp, if (on) MaterialTheme.colorScheme.onSurface else MaterialTheme.colorScheme.outlineVariant, RoundedCornerShape(99.dp))
                        .semantics { selected = on }
                        .clickable(role = Role.Tab) {
                            if (m != picked) {
                                picked = m; changed = m != slot.pick; slots.choose(slot, m)
                                Metrics.track("front_door", JsonObject(mapOf("pick" to JsonPrimitive("mood_" + m.key))))
                            }
                        }
                        .heightIn(min = 40.dp).padding(horizontal = 16.dp, vertical = 9.dp),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(m.label(hindi), color = if (on) MaterialTheme.colorScheme.surface else MaterialTheme.colorScheme.onSurfaceVariant,
                        fontWeight = if (on) FontWeight.Bold else FontWeight.SemiBold, fontSize = 15.sp)
                }
            }
        }
        Text(
            if (changed) t("Got it. We'll remember this for ${slot.en}.", "ठीक है। ${slot.hi} के लिए यही याद रखेंगे।")
            else if (remembered != null && remembered != slot.pick) t("Your pick for ${slot.en}.", "${slot.hi} के लिए आपकी पसंद।")
            else when (slot) {
                DaySlot.MORNING -> t("Picked for the morning: a good time for focused work.", "सुबह के लिए: ध्यान से काम करने का अच्छा समय।")
                DaySlot.MIDDAY -> t("Picked for lunchtime: one quick win.", "दोपहर के लिए: एक झटपट जीत।")
                DaySlot.AFTERNOON -> t("Picked for the slump hour: play counts too.", "सुस्त घंटे के लिए: खेलना भी गिना जाता है।")
                DaySlot.EVENING -> t("Picked for the evening: your pod is around now.", "शाम के लिए: आपका पॉड अभी यहीं है।")
                DaySlot.NIGHT -> t("Picked for the night: close the day, then sleep.", "रात के लिए: दिन पूरा करें, फिर सो जाएँ।")
            },
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        )

        if (card.pictureRes == null) quick()
        else Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(24.dp)).background(MaterialTheme.colorScheme.surfaceVariant)) {
            Box(Modifier.fillMaxWidth().height(200.dp)) {
                // Stills from District Dispatch; decorative, so the words carry the meaning.
                Image(painterResource(card.pictureRes), contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxWidth().height(200.dp))
                Text(card.kicker, color = Color(0xFFF3EBE3), fontSize = 12.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.7.sp,
                    modifier = Modifier.padding(12.dp).clip(RoundedCornerShape(99.dp)).background(Color(0xC715100C)).padding(horizontal = 10.dp, vertical = 3.dp))
            }
            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(card.title, fontFamily = ReadingFont, fontWeight = FontWeight.ExtraBold, fontSize = 21.sp, lineHeight = 26.sp)
                Text(card.sub, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Button(onClick = card.onGo, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp)) { Text(card.cta, fontWeight = FontWeight.ExtraBold, fontSize = 17.sp) }
                Text(card.leaves, style = MaterialTheme.typography.bodySmall, color = LEAF_TEXT)
            }
        }
        if (picked != TodayMood.QUICK && picked != TodayMood.WIND) {
            Row(
                Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).border(1.dp, MaterialTheme.colorScheme.outlineVariant, RoundedCornerShape(18.dp))
                    .clickable(role = Role.Button) { picked = TodayMood.QUICK }.padding(horizontal = 14.dp, vertical = 12.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(t("Short on time? ", "समय कम है? ") , style = MaterialTheme.typography.bodyMedium)
                Text(t("Today's 60-second question", "आज का 60 सेकंड का सवाल"), style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                Text("›", color = MaterialTheme.colorScheme.onSurfaceVariant, fontWeight = FontWeight.ExtraBold)
            }
        }
    }
}

private val LEAF_TEAL = Color(0xFF3FB3A0)
private val LEAF_TEXT = Color(0xFF3FB3A0)

/** A small drawn leaf, teal: the one colour that means "your garden". */
@Composable
private fun LeafGlyph(modifier: Modifier = Modifier) {
    androidx.compose.foundation.Canvas(modifier) {
        val w = size.width; val h = size.height
        val p = androidx.compose.ui.graphics.Path().apply {
            moveTo(.2f * w, .8f * h)
            cubicTo(.2f * w, .35f * h, .45f * w, .2f * h, .85f * w, .2f * h)
            cubicTo(.85f * w, .6f * h, .6f * w, .8f * h, .2f * w, .8f * h)
            close()
        }
        drawPath(p, LEAF_TEAL.copy(alpha = .35f))
        drawPath(p, LEAF_TEAL, style = androidx.compose.ui.graphics.drawscope.Stroke(width = w * .09f))
        drawLine(LEAF_TEAL, androidx.compose.ui.geometry.Offset(.2f * w, .8f * h), androidx.compose.ui.geometry.Offset(.55f * w, .45f * h), w * .09f)
    }
}
