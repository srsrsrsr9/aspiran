package com.upscpods.app.ui

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.upscpods.app.Brand
import androidx.compose.ui.platform.LocalContext
import com.upscpods.app.data.Attempt
import com.upscpods.app.data.Community
import com.upscpods.app.data.LanguageRequests
import com.upscpods.app.data.Nudge
import com.upscpods.app.data.Persona
import com.upscpods.app.data.ReadingLanguage
import com.upscpods.app.data.Stage
import com.upscpods.app.data.StudyHours
import com.upscpods.app.data.syllabusFor

private enum class Step { WELCOME, LANGUAGE, SIGN_IN, CONSENT, NAME, MEET }

/**
 * First run, community-first: a welcome in eleven languages, then language (with "Request your language"), then sign in
 * (phone or Google; [signIn] is null when the server doesn't require it yet), then 18+ and consent, then a nickname,
 * then the whole syllabus as a creeper garden (so the breadth is seen on day one), then Meet Chotu, then the Adda.
 * Everything else about you is asked later, one small question at a time, when it helps (Me → Profile).
 * Consent and the 18+ check come before any question about you. "Not now" on consent still opens the app.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun OnboardingScreen(
    requests: LanguageRequests,
    community: Community,
    signIn: (@Composable (onDone: () -> Unit) -> Unit)? = null,
    /** Came from the open demo: they've felt the method already, so the first screen is only the language. */
    fromDemo: Boolean = false,
    onFinish: (consented: Boolean, persona: Persona?) -> Unit,
) {
    var step by rememberSaveable { mutableStateOf(Step.WELCOME) }
    var adult by rememberSaveable { mutableStateOf(false) }
    var name by rememberSaveable { mutableStateOf("") }
    // English is picked from the start, so Next never waits on a tap (or on the network).
    var language by rememberSaveable { mutableStateOf(ReadingLanguage.ENGLISH) }
    val context = LocalContext.current
    var chaiTime by rememberSaveable { mutableStateOf(Nudge.time(context)) }

    // Three screens at most, as on the web (25 Nov 2026; it was four, and six before that, when 44% left before the end):
    // a question and the language, sign in, then one last screen with the name, 18+ and what we keep. The chai-time
    // question waits until there's something to bring back (the first-week "Pick when your cards come back" step).
    val steps = Step.entries.filter { it != Step.LANGUAGE && it != Step.NAME && it != Step.MEET && (it != Step.SIGN_IN || signIn != null) }
    var pick by rememberSaveable { mutableStateOf(-1) }
    fun next() { step = steps[steps.indexOf(step) + 1] }
    fun back() { if (steps.indexOf(step) > 0) step = steps[steps.indexOf(step) - 1] }
    // Stage, attempts and hours start neutral; the staged questions fill in the real answers later.
    fun persona() = Persona(
        name = name.trim(),
        stage = Stage.STARTING,
        attempt = Attempt.FIRST,
        language = language,
        hours = StudyHours.TWO_TO_4,
    )

    Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.surface) {
        Column(Modifier.fillMaxSize().safeDrawingPadding().padding(16.dp)) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                if (step == Step.SIGN_IN || step == Step.CONSENT) TextButton(onClick = { back() }) { Text("← Back") }
                Spacer(Modifier.weight(1f))
            }
            if (step != Step.WELCOME) StepDots(total = steps.size - 1, current = steps.indexOf(step) - 1)

            AnimatedContent(
                targetState = step,
                transitionSpec = { fadeIn(tween(200)) togetherWith fadeOut(tween(150)) },
                modifier = Modifier.weight(1f),
                label = "onboarding",
            ) { s ->
                Column(
                    Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(top = 16.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    when (s) {
                        Step.WELCOME -> {
                            // One question to answer before anything is asked of you: the method, felt in ten seconds.
                            // Skipped for someone who just walked the demo.
                            if (fromDemo) {
                                Text("Nearly in.", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.ExtraBold)
                                Text("A few quick taps and you're in: your language, sign in, and one last screen.", style = ReadingText)
                            } else {
                            Text("Remember what you read.", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.ExtraBold)
                            Text("UPSC prep that sticks, and never alone. One question first:", style = ReadingText)
                            }
                            if (!fromDemo) FlatCard {
                                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Text("How many times has the Preamble to the Constitution been amended?", fontWeight = FontWeight.Bold)
                                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                        listOf("Never", "Once", "Twice", "No idea").forEachIndexed { i, label ->
                                            FilterChip(selected = pick == i || (pick >= 0 && i == 1), enabled = pick < 0 || pick == i || i == 1, onClick = { if (pick < 0) pick = i }, label = { Text(label) })
                                        }
                                    }
                                    if (pick >= 0) {
                                        Text((if (pick == 1) "Right. " else "") + "Once, in 1976: the 42nd Amendment added socialist, secular and integrity.")
                                        // The real FSRS gaps (data/Fsrs.kt): a miss comes back tomorrow, a first right answer in 3 days, then about
                                        // 11, 35 and 100 days. Trailer claim 1, 14 Nov 2026 (it said "a week").
                                        Text("You answered first, then looked. That's how Aspiran works: what you practise here comes back just before you'd forget it, " +
                                            (if (pick == 1) "a right answer in 3 days, then further out each time." else "a miss tomorrow, then further out each time."),
                                            style = MaterialTheme.typography.bodySmall)
                                        JeetuNote("intro", hindi = false)
                                    }
                                }
                            }
                            Label("Which language do you read in? · आप किस भाषा में पढ़ते हैं?")
                            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                ReadingLanguage.entries.forEach { l ->
                                    FilterChip(selected = language == l, onClick = { language = l }, label = { Text(l.label) })
                                }
                            }
                            Text("Your pod, the daily Chai, practice and ${Brand.MASCOT_SHORT}. Free, no card needed.", style = MaterialTheme.typography.bodySmall)
                        }
                        // From here Chotu hosts each step in a speech bubble.
                        Step.LANGUAGE -> {
                            ChotuSays("First, which language do you read in? English is already picked. Tap another if you like.")
                            Label("Which language do you read in? · आप किस भाषा में पढ़ते हैं?")
                            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                ReadingLanguage.entries.forEach { l ->
                                    FilterChip(selected = language == l, onClick = { language = l }, label = { Text(l.label) })
                                }
                            }
                            Text("This also picks your pod's language. Change it any time in Me.", style = MaterialTheme.typography.bodySmall)
                            // Asking for another language is a vote for later; it doesn't change the choice above.
                            RequestLanguageCard(requests, community)
                        }
                        Step.SIGN_IN -> {
                            ChotuSays("Now sign in, so your pod, stamps and settings stay yours, and the Adda stays safe. Your sign-in is only for signing in: your pod never sees it, and it never goes to me.")
                            if (com.upscpods.app.data.Auth.signedIn) Text("You're signed in.", style = MaterialTheme.typography.bodyLarge)
                            else signIn?.invoke { next() }
                        }
                        Step.CONSENT -> {
                            Text("One last screen", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                            Label("What should we call you in your pod?")
                            OutlinedTextField(
                                value = name,
                                onValueChange = { name = it.take(24) },
                                placeholder = { Text("A first name or a nickname. You can leave it empty.") },
                                singleLine = true,
                                modifier = Modifier.fillMaxWidth(),
                            )
                            Consent(adult) { adult = it }
                            ChotuSays(
                                "I'm ${Brand.MASCOT_SHORT}, your study buddy, not a person. I explain, quiz and plan a day of at most three things. " +
                                    "I don't predict ranks, and if things feel heavy I point you to real people.",
                                ChotuMood.PROUD,
                            )
                        }
                        Step.NAME -> {
                            ChotuSays("What should I call you? A first name or a nickname is perfect. Your pod sees this.")
                            OutlinedTextField(
                                value = name,
                                onValueChange = { name = it.take(24) },
                                placeholder = { Text("e.g. Priya, or ChaiAndPolity") },
                                singleLine = true,
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        Step.MEET -> {
                            Label("What should we call you in your pod?")
                            OutlinedTextField(
                                value = name,
                                onValueChange = { name = it.take(24) },
                                placeholder = { Text("A first name or a nickname. You can leave it empty.") },
                                singleLine = true,
                                modifier = Modifier.fillMaxWidth(),
                            )
                            ChotuSays(
                                "I'm ${Brand.MASCOT_SHORT}, the app's study buddy. I keep your pod company, explain the news simply, and stay quiet unless you ask. " +
                                    "I can be wrong, I'm not a counsellor, and I never predict ranks.",
                                ChotuMood.PROUD,
                            )
                            Label("A morning chai nudge?")
                            Text("One nudge, “Chai's ready.” Nothing else. Switch it off any time in Me.", style = MaterialTheme.typography.bodySmall)
                            ChaiTimePicker(chaiTime) { chaiTime = it }
                        }
                    }
                }
            }

            when (step) {
                // As on the web: one button once 18+ is ticked; saying no is a plain, visible choice right under it.
                Step.CONSENT -> Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    PrimaryButton("I agree, take me in", enabled = adult) { onFinish(true, persona()) }
                    TextButton(onClick = { onFinish(false, null) }) { Text("Not now: just read today's Chai") }
                }
                Step.MEET -> PrimaryButton("Open the Adda") { Nudge.set(context, chaiTime); onFinish(true, persona()) }
                Step.WELCOME -> PrimaryButton("Come in", onClick = { next() })
                // The sign-in card has its own buttons; Next shows once signed in (e.g. after stepping back).
                Step.SIGN_IN -> if (com.upscpods.app.data.Auth.signedIn) PrimaryButton("Next", onClick = { next() })
                else -> PrimaryButton("Next", onClick = { next() })
            }
        }
    }
}

@Composable
internal fun Consent(adult: Boolean, onAdult: (Boolean) -> Unit) {
    var open by rememberSaveable { mutableStateOf(false) }
    Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.clickable { onAdult(!adult) }) {
        Checkbox(checked = adult, onCheckedChange = onAdult)
        Text("I'm 18 or older, and I agree to the terms and privacy policy", style = MaterialTheme.typography.bodyLarge)
    }
    LegalLinks()
    Text("Be kind in pods and rooms. Abuse, harassment and spam are removed, and you can report a message or block its writer from its ⋮ button.", style = MaterialTheme.typography.bodySmall)
    TextButton(onClick = { open = !open }) { Text(if (open) "Hide what we keep" else "What we keep, in plain words") }
    if (open) FlatCard {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Bullet("Your journal, mood and Close the Day notes stay on this phone. It asks one small question at a time, only when it helps.")
            Bullet("Your sign-in (your Google account, or your username) is kept only to sign you in. Your pod never sees it.")
            Bullet("To match your pod, only four answers go to our server: stage, attempts, language and study time. You'll see each one in Me → Profile, and can delete it.")
            Bullet("What you post in pods and rooms, and your chats with Chotu, are kept on our server. Chats with Chotu are kept 180 days to improve the app.")
            Bullet("We count what you use (screens, questions answered, crashes) under a random id, never your name. Switch usage analytics off in Me → Privacy.")
            Bullet("Questions to Chotu and answers you send for review go to an outside text service that writes the reply.")
            Bullet("We never sell your data, and there are no ads. The privacy policy lists the services that run the app.")
            Bullet("Delete everything any time from Me, in two taps.")
        }
    }

}

/** The terms and the privacy policy, in the browser. */
@Composable
fun LegalLinks() {
    val uri = androidx.compose.ui.platform.LocalUriHandler.current
    val base = "https://app.aspiran.in/legal"
    FlowRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
        TextButton(onClick = { runCatching { uri.openUri("$base/privacy.html") } }) { Text("Privacy policy") }
        TextButton(onClick = { runCatching { uri.openUri("$base/terms.html") } }) { Text("Terms") }
    }
}

@Composable
private fun Title(title: String, subtitle: String) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(title, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
        Text(subtitle, style = MaterialTheme.typography.bodyLarge)
    }
}

@Composable
private fun Label(text: String) {
    Text(text, style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.primary)
}

@Composable
private fun Bullet(text: String) {
    Text("• $text", style = MaterialTheme.typography.bodyMedium)
}

@Composable
private fun StepDots(total: Int, current: Int) {
    Row(Modifier.fillMaxWidth().padding(top = 4.dp), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
        repeat(total) { i ->
            Box(
                Modifier.weight(1f).height(4.dp).background(
                    if (i <= current) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.surfaceVariant,
                    RoundedCornerShape(2.dp),
                ),
            )
        }
    }
}

@Composable
private fun PrimaryButton(label: String, enabled: Boolean = true, onClick: () -> Unit) {
    Button(onClick = onClick, enabled = enabled, modifier = Modifier.fillMaxWidth().height(MainActionHeight)) { Text(label) }
}
