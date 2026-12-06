package com.upscpods.app

import com.upscpods.app.ui.UpdateBar
import androidx.activity.result.contract.ActivityResultContracts
import androidx.activity.compose.rememberLauncherForActivityResult
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.JsonObject
import com.upscpods.app.ui.interleaveBy
import com.upscpods.app.ui.LampOff
import com.upscpods.app.ui.LibraryScreen
import com.upscpods.app.data.ContentLibrary
import com.upscpods.app.data.DistressMatcher
import com.upscpods.app.data.MockMcq
import com.upscpods.app.data.PlusGate
import com.upscpods.app.data.Prep
import com.upscpods.app.data.PrepQ
import com.upscpods.app.ui.CompilationScreen
import com.upscpods.app.ui.InsightsScreen
import com.upscpods.app.ui.LearnHubScreen
import com.upscpods.app.ui.LongReadsScreen
import com.upscpods.app.ui.PlusInfoScreen
import com.upscpods.app.ui.PerkGo
import com.upscpods.app.ui.PlusPerk
import com.upscpods.app.ui.PlusPill
import com.upscpods.app.ui.PlusWelcome
import com.upscpods.app.ui.PlusWelcomeScreen
import com.upscpods.app.ui.plusEndDate
import com.upscpods.app.ui.plusSource
import com.upscpods.app.ui.PlayBuy
import com.upscpods.app.data.PlayBilling
import com.upscpods.app.data.PlayRules
import com.upscpods.app.ui.PlusBanner
import com.upscpods.app.ui.SevenWays
import com.upscpods.app.ui.CaPlayerScreen
import com.upscpods.app.ui.CaWeekCard
import com.upscpods.app.data.CurrentAffairs
import com.upscpods.app.data.interactives
import com.upscpods.app.ui.SyllabusTab
import com.upscpods.app.ui.plusWays
import com.upscpods.app.ui.PrepEntries
import com.upscpods.app.ui.PrepTool
import com.upscpods.app.ui.ReaderScreen
import com.upscpods.app.ui.ReviseScreen
import com.upscpods.app.ui.WeeklyTestScreen
import com.upscpods.app.data.AppConfig
import com.upscpods.app.ui.AnnouncementBanner
import androidx.compose.foundation.layout.Column
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge
import androidx.appcompat.app.AppCompatActivity
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import com.upscpods.app.data.Go
import com.upscpods.app.data.Journey
import com.upscpods.app.data.Memory
import com.upscpods.app.data.Starter
import com.upscpods.app.ui.SetupChat
import com.upscpods.app.ui.ChotuFab
import com.upscpods.app.ui.AddaTopCards
import com.upscpods.app.ui.AddaBottomCards
import com.upscpods.app.ui.paperDepths
import com.upscpods.app.ui.chotuHint
import com.upscpods.app.ui.FirstWeekScreen
import com.upscpods.app.ui.NudgeStepSheet
import com.upscpods.app.ui.MePage
import com.upscpods.app.ui.TabGlyph
import com.upscpods.app.ui.TabIcon
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.lifecycle.compose.LifecycleStartEffect
import androidx.lifecycle.compose.LifecycleResumeEffect
import com.upscpods.app.data.Access
import com.upscpods.app.data.Auth
import com.upscpods.app.data.Metrics
import com.upscpods.app.data.RoadmapStore
import com.upscpods.app.ui.RoadmapSection
import com.upscpods.app.data.AuthSession
import com.upscpods.app.ui.OfflineBanner
import com.upscpods.app.ui.OfflineReader
import com.upscpods.app.ui.SignInPanel
import com.upscpods.app.ui.SignInScreen
import com.upscpods.app.ui.SuspendedScreen
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import com.upscpods.app.data.Brief
import com.upscpods.app.data.BriefRepository
import com.upscpods.app.data.AppRepository
import com.upscpods.app.data.DayState
import com.upscpods.app.data.PodClient
import com.upscpods.app.data.Chotu
import com.upscpods.app.data.NewsItem
import com.upscpods.app.data.MainsTask
import com.upscpods.app.data.Practice
import com.upscpods.app.data.Pyqs
import com.upscpods.app.data.PracticeQuestion
import com.upscpods.app.data.TaskId
import com.upscpods.app.ui.ChotuMood
import com.upscpods.app.ui.ChotuSays
import com.upscpods.app.data.ReadingLanguage
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.snapshotFlow
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.launch
import com.upscpods.app.data.ProfileStore
import com.upscpods.app.ui.LaunchWelcome
import com.upscpods.app.data.LanguageRequests
import androidx.compose.ui.platform.LocalContext
import com.upscpods.app.ui.ChaiScreen
import com.upscpods.app.ui.CloseTheDayScreen
import com.upscpods.app.ui.MascotTab
import com.upscpods.app.ui.MyPathTab
import com.upscpods.app.ui.NeedToTalkSheet
import com.upscpods.app.ui.PodTab
import com.upscpods.app.ui.RoomsScreen
import com.upscpods.app.ui.AnswerStudioScreen
import com.upscpods.app.ui.PyqFocus
import com.upscpods.app.ui.PyqScreen
import com.upscpods.app.ui.EssayScreen
import com.upscpods.app.ui.InterviewScreen
import com.upscpods.app.ui.boardQuestions
import com.upscpods.app.ui.essays
import com.upscpods.app.data.Rooms
import com.upscpods.app.data.AnswerLog
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.lifecycle.repeatOnLifecycle
import kotlinx.coroutines.delay
import com.upscpods.app.ui.RatingSheet
import com.upscpods.app.ui.PodsTheme
import com.upscpods.app.ui.ThemeChoice
import com.upscpods.app.ui.ThemeToggle
import com.upscpods.app.ui.isDark
import com.upscpods.app.ui.vinesOf
import com.upscpods.app.data.syllabusFor
import com.upscpods.app.ui.MainsScreen
import com.upscpods.app.ui.PracticeTab
import com.upscpods.app.ui.PrelimsScreen
import com.upscpods.app.ui.TodayScreen
import com.upscpods.app.ui.FiveMinutePill
import com.upscpods.app.data.Nudge
import com.upscpods.app.data.Ritual
import com.upscpods.app.data.Rituals
import com.upscpods.app.data.Recall
import com.upscpods.app.data.SyllabusMap
import com.upscpods.app.data.syllabusNode
import com.upscpods.app.ui.ReviewScreen
import com.upscpods.app.ui.TopicCheck
import com.upscpods.app.data.Week
import com.upscpods.app.data.Focus
import com.upscpods.app.ui.FocusScreen
import com.upscpods.app.data.Guide
import com.upscpods.app.data.PodStatus
import com.upscpods.app.data.quoteFor
import com.upscpods.app.ui.HonestGuideLinks
import com.upscpods.app.ui.HonestNumbers
import com.upscpods.app.ui.KnowThePaper
import com.upscpods.app.ui.PlanBBothWays
import com.upscpods.app.ui.PlanningMirror
import com.upscpods.app.ui.ShelfScreen
import com.upscpods.app.ui.ShouldersScreen
import com.upscpods.app.ui.WoopCard
import com.upscpods.app.ui.WoopLine
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.ui.Alignment
import androidx.compose.ui.unit.dp
import com.upscpods.app.data.Community
import com.upscpods.app.data.StagedProfile
import com.upscpods.app.ui.AddaTab
import com.upscpods.app.ui.MeTab
import com.upscpods.app.ui.PrepSpace
import com.upscpods.app.ui.ProfileAskCard
import com.upscpods.app.ui.ShelfTool
import com.upscpods.app.ui.ShelfToolScreen
import com.upscpods.app.ui.StampToast
import com.upscpods.app.ui.StayOrMoveCard
import com.upscpods.app.ui.Rhythm
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.material3.FilterChip
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.MaterialTheme
import com.upscpods.app.ui.FlatCard
import com.upscpods.app.ui.MockListTab
import com.upscpods.app.ui.MockPaperScreen
import com.upscpods.app.ui.MockResultScreen
import com.upscpods.app.data.Mocks
import com.upscpods.app.data.ActiveMock
import com.upscpods.app.data.MockPaper
import androidx.compose.foundation.horizontalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import java.time.DayOfWeek
import java.time.LocalDate

// AppCompatActivity so app language and reading language can use per-app locales.
class MainActivity : AppCompatActivity() {
    // A nudge tapped while the app is already open (singleTask): onNewIntent hands its ritual to the screen.
    private val nudged = mutableStateOf<Ritual?>(null)

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val r = Ritual.of(intent.getStringExtra(Rituals.EXTRA))
        nudged.value = r ?: Ritual.CHAI.takeIf { intent.getBooleanExtra(Nudge.EXTRA_FROM_NUDGE, false) }
        nudged.value?.let { Metrics.notificationOpen(it.key) }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Auth.init(this)
        ThemeChoice.init(this)
        enableEdgeToEdge()
        val brief = BriefRepository.loadBundled(this)
        // Opened from a ritual nudge (data/Rituals.kt): straight into its action. Morning Chai goes to Today's Chai.
        val ritual = Ritual.of(intent?.getStringExtra(Rituals.EXTRA))
        val fromNudge = intent?.getBooleanExtra(Nudge.EXTRA_FROM_NUDGE, false) == true || ritual == Ritual.CHAI
        if (savedInstanceState == null && (ritual != null || fromNudge)) Metrics.notificationOpen(ritual?.key ?: "chai")
        // After the system splash (the steaming kulhad icon), today's greeting rises from the kulhad for a moment.
        // Members only: someone new gets the full eleven-language welcome as the first onboarding screen.
        val greet = savedInstanceState == null && !fromNudge && ritual == null && ProfileStore.load(this).onboarded
        setContent {
            // The status and navigation bar icons follow the app's own light or dark, not the phone's.
            val dark = isDark()
            LaunchedEffect(dark) {
                val bars = if (dark) SystemBarStyle.dark(android.graphics.Color.TRANSPARENT)
                else SystemBarStyle.light(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT)
                enableEdgeToEdge(statusBarStyle = bars, navigationBarStyle = bars)
            }
            PodsTheme {
                var welcome by rememberSaveable { mutableStateOf(greet) }
                Box(Modifier.fillMaxSize()) {
                    AppRoot(brief, fromNudge, ritual.takeIf { savedInstanceState == null }, nudged.value, onNudged = { nudged.value = null }, onDial = { number ->
                        // ACTION_DIAL opens the dialer pre-filled; no call permission needed.
                        startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:$number")))
                    })
                    if (welcome) LaunchWelcome { welcome = false }
                }
            }
        }
    }
}

// Study in view (owner, 4 Dec 2026: "the value in prep is being hidden away"): Today (the day, with the Adda's cards),
// the whole Syllabus and Practice are the first three tabs; the Pod and Me follow. Chotu isn't a tab any more: the cup
// in the corner of every study screen opens the chat (MASCOT stays as a screen, off the bar).
private enum class Tab(val label: String, val glyph: TabGlyph, val inBar: Boolean = true) {
    TODAY("Today", TabGlyph.ADDA),
    SYLLABUS("Learn", TabGlyph.SYLLABUS),
    PRACTICE("Practice", TabGlyph.PREP),
    POD("Pod", TabGlyph.POD),
    ME("Me", TabGlyph.ME),
    MASCOT(Brand.MASCOT_SHORT, TabGlyph.CHOTU, inBar = false),
}
private val STUDY_TABS = setOf(Tab.TODAY, Tab.SYLLABUS, Tab.PRACTICE)
private fun tabOf(sub: PrepSub) = when (sub) { PrepSub.TODAY -> Tab.TODAY; PrepSub.SYLLABUS -> Tab.SYLLABUS; else -> Tab.PRACTICE }

// Four chips (sell-first plan W2): Mocks sits inside "Practice & Mocks"; Plus opens from its banner and the locked layers.
private enum class PrepSub(val label: String) { TODAY("Today"), SYLLABUS("Syllabus"), PRACTICE("Practice"), MOCKS("Mocks"), PLAN("My Plan") }

/** Screens opened from a tab that keep the bottom bar: lists and libraries, not sessions. */
private val NAV_OVERLAYS by lazy { setOf(Overlay.LEARN, Overlay.LIBRARY, Overlay.READS, Overlay.PYQ, Overlay.OPTIONAL, Overlay.TERMS, Overlay.TALKS,
    Overlay.SKELETONS, Overlay.ETHICS, Overlay.CSAT, Overlay.SHEETS, Overlay.ESSAY, Overlay.PROGRESS, Overlay.CASE_FILE, Overlay.FIRST_WEEK,
    Overlay.SHELF, Overlay.SHOULDERS, Overlay.PREP_TOOL, Overlay.CENTRE, Overlay.PRINT, Overlay.TOOL) }

private enum class Overlay { NONE, CHAI, CLOSE_DAY, PRELIMS, MAINS, ANSWER_STUDIO, CARDS, LIBRARY, LAMP, REVIEW, SHOULDERS, SHELF, FOCUS, TOOL, MOCK, MOCK_RESULT, LEARN, READS, READER, LISTEN, PREP_TOOL, PLUS_INFO, PLUS_WELCOME, CA, PYQ, ESSAY, INTERVIEW, CASE_FILE, PROGRESS, JEETU, WALK, PRINT, OPTIONAL, TERMS, SKELETONS, ETHICS, CSAT, SHEETS, TALKS, CENTRE, FIRST_WEEK }

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AppRoot(bundled: Brief, fromNudge: Boolean, ritual: Ritual?, nudged: Ritual?, onNudged: () -> Unit, onDial: (String) -> Unit) {
    val context = LocalContext.current
    var profile by remember { mutableStateOf(ProfileStore.load(context)) }
    val staged = remember { StagedProfile(context) }
    // Time invested counts from the very first open, the welcome included (it was missing on the emulator, 6 Dec).
    LifecycleResumeEffect(Unit) {
        com.upscpods.app.ui.TimeInvested.resume()
        onPauseOrDispose { com.upscpods.app.ui.TimeInvested.pause(context) }
    }
    val pod = remember { PodClient(context) }
    val community = remember { Community({ pod.serverUrl }, { pod.memberId }) }
    val room = remember { com.upscpods.app.data.RoomStore(context) }
    val caseFile = remember { com.upscpods.app.data.CaseFile(context) }
    // Open rooms (server rooms.ts) and Answer Studio's attempt log.
    val rooms = remember { Rooms(context, community, pod) }
    val answerLog = remember { AnswerLog(context) }
    // The student's own record by day and subject, behind every number Chotu and Jeetu say (data/StudyFacts.kt).
    val effort = remember { com.upscpods.app.data.EffortLog(context) }
    val roadmap = remember { RoadmapStore(context) { pod.serverUrl } }
    val langRequests = remember { LanguageRequests(context) }
    // The first week, step by step, and what the person has done (data/Journey.kt).
    val journey = remember { Journey(context) }
    // Growth counts (data/Metrics.kt): first open with the Play referrer, then one app_open a day. Never any text.
    remember { com.upscpods.app.data.Safety.init(context) { id, reason, text -> community.reportChotu(id, reason, text) }; true }
    LaunchedEffect(Unit) { Metrics.init(context, { pod.serverUrl }, { Auth.session?.memberId ?: pod.memberId }); Metrics.boot() }
    // Language requests made offline (or before a server was set) go up when the server can be reached.
    LaunchedEffect(Unit) { langRequests.sync(community) }
    // The admin console's switches, banners and sign-in settings; the last answer holds offline.
    val config = remember { AppConfig(context) { pod.serverUrl } }
    LaunchedEffect(Unit) { config.refresh() }
    // Ahead of every screen that could show the WhatsApp contact (PlayBilling.contactShows).
    PlayBilling.plusFlag = config.plus
    PlayBilling.playFlag = config.playBilling
    val scope = rememberCoroutineScope()

    // Sign-in (data/Auth.kt, auth-build.md). Not needed with no server set (debug), or while the server doesn't require
    // it and this build can't sign in to it anyway (rollout), or in a release build made without Firebase settings
    // (sign-in is off in that build: no sign-in screen, no gate). Otherwise every member call carries the account's token.
    val authCfg = config.auth
    val authOptional = pod.serverUrl.isBlank() || !Auth.enabled || (authCfg != null && !authCfg.required && !authCfg.password &&
        (authCfg.mode == "unconfigured" || (authCfg.mode == "firebase" && !Auth.firebaseBuilt) || (authCfg.mode == "dev" && !Auth.devAllowed)))
    pod.mayConnect = { Auth.suspended == null && (authOptional || Auth.signedIn) && Auth.access != Access.OFFLINE_EXPIRED }
    remember(pod) { Auth.onSuspended = { pod.forget(); rooms.forget() }; true }
    // The access check: on open and whenever the app comes back, at most every 6 hours (Auth.check throttles).
    LifecycleResumeEffect(authOptional) {
        if (!authOptional) scope.launch { Auth.check(pod.serverUrl) }
        onPauseOrDispose { }
    }
    var gateTalk by rememberSaveable { mutableStateOf(false) }
    // A sign-in whose account already had a member id (from another phone) brings that pod here.
    val signedIn = { s: AuthSession -> if (s.memberId.isNotBlank()) pod.adoptMemberId(s.memberId) }
    // Not signed in and offline (a first run, or after Sign out): today's Chai from the phone, public content only.
    var offlineRead by rememberSaveable { mutableStateOf(false) }
    if (offlineRead && Auth.suspended == null && !Auth.signedIn) {
        OfflineReader(bundled) { offlineRead = false }
        return
    }
    if (!profile.onboarded) {
        // Switched off at sign-in during first run: the notice; there's nothing saved on the phone yet but the language vote.
        Auth.suspended?.let { support ->
            SuspendedScreen(support, onSignInAgain = { Auth.clearSuspended() },
                onDeleteLocal = { langRequests.clear(); Auth.clearSuspended() }, onNeedToTalk = { gateTalk = true })
            if (gateTalk) NeedToTalkSheet(onDial, onDismiss = { gateTalk = false })
            return
        }
        // First open (owner, 5 Dec 2026): three small wins before any form, then "Save your leaves" (sign-in + 18+),
        // then the one daily nudge (ui/FirstRun.kt). It replaced the front door, the web demo, the three-step
        // onboarding and the setup chat. The old screens stay in the code (TryDemo.kt, OnboardingScreen.kt) for now.
        com.upscpods.app.ui.FirstRunScreen(
            brief = bundled, staged = staged, map = remember { SyllabusMap(context) },
            signIn = if (authOptional) null else ({ done ->
                SignInPanel(pod.serverUrl, config.auth, pod.memberId, onRetryConfig = { config.refresh() }, onReadOffline = { offlineRead = true }) { s -> signedIn(s); done() }
            }),
            signedIn = { Auth.signedIn },
            onFinish = { consented, persona ->
                ProfileStore.save(context, consented, persona)
                Metrics.track("onboarding_done", JsonObject(mapOf("from" to JsonPrimitive("first_wins"))))
                persona?.let { staged.set("lang", if (it.language == ReadingLanguage.HINDI) "hindi" else "english", "told") }
                profile = ProfileStore.load(context)
            },
        )
        return
    }
    val persona = profile.persona
    if (!authOptional && Auth.suspended == null && !Auth.signedIn) {
        // An install from before sign-in (or after Sign out): one screen; everything on the phone stays.
        SignInScreen(persona?.name, pod.serverUrl, config.auth, pod.memberId, onRetryConfig = { config.refresh() }, onNeedToTalk = { gateTalk = true },
            onReadOffline = { offlineRead = true }) { s ->
            signedIn(s); pod.start(persona)
        }
        if (gateTalk) NeedToTalkSheet(onDial, onDismiss = { gateTalk = false })
        return
    }
    // Play's in-app updates: checked each time the app comes to the front, after the first run.
    val updates = remember { com.upscpods.app.data.Updates(context) }
    val updateLauncher = rememberLauncherForActivityResult(ActivityResultContracts.StartIntentSenderForResult()) { r ->
        updates.result(r.resultCode == android.app.Activity.RESULT_OK)
    }
    DisposableEffect(updates) { onDispose { updates.release() } }
    LifecycleStartEffect(updates) { updates.check(); onStopOrDispose { } }
    // Offline past the 72-hour check no longer closes the app: it reads from the phone, with a banner (OfflineBanner),
    // and pod chat stays off (pod.mayConnect) until the account is checked again.
    val day = remember { DayState() }
    val repo = remember { AppRepository(context) }
    val chotu = remember { Chotu.get(context) }
    val recall = remember { Recall(context) }
    // The syllabus map (Met / Can recall / Can use) and its topic checks, on this phone (data/SyllabusMap.kt).
    val syllabusMap = remember { SyllabusMap(context) }
    var mapTick by remember { mutableIntStateOf(0) }
    val week = remember { Week(context) }
    // Editor-approved explainers, games, sounds and Lamp Off from the pod server, cached for offline.
    val library = remember { ContentLibrary(context) { pod.serverUrl } }
    // Cinematic current affairs (W7): the week's scenes from the server's /ca, kept for offline.
    val ca = remember { CurrentAffairs(context, { pod.memberId }) { pod.serverUrl } }
    remember(pod, staged) {
        pod.matchFields = { staged.synced() }
        pod.onStamp = { staged.award(it) }
        // Smarter Chotu: approved notes go with online questions only when the member switched it on.
        chotu.memoryNotes = { if (staged.smarterChotu && staged.notes.isNotEmpty()) "What I asked you to remember:\n" + staged.notes.joinToString("\n") { "- $it" } else null }
        true
    }
    var closedDays by remember { mutableStateOf(emptyList<LocalDate>()) }
    // Result-day mode: the admin's result days, or the member's own 72 hours.
    val result: String? = config.resultNow?.let { it.label.ifBlank { "It's a result week. No wins posts, no offers, and ${Brand.MASCOT_SHORT} stays quiet." } }
        ?: if (staged.myResultMode) "You switched on result-day mode." else null
    LaunchedEffect(config.podChat, config.podJoin) { pod.gate(config.podChat, config.podJoin, persona) }
    // Open mode: below the sign-up threshold nobody new is matched; the Pod tab shows the rooms.
    pod.roomsOnly = { config.podsOpen }
    // The room list (and the Pod tab's unread badge) refreshes while the app is on screen.
    val lifecycleOwner = androidx.lifecycle.compose.LocalLifecycleOwner.current
    LaunchedEffect(lifecycleOwner) {
        lifecycleOwner.repeatOnLifecycle(androidx.lifecycle.Lifecycle.State.STARTED) { while (true) { rooms.refresh(); delay(60_000) } }
    }
    // Monday's goal nudge says how many people are starting the week in your biggest room: a real count, kept from here.
    LaunchedEffect(rooms.joined, pod.summary) {
        val big = rooms.joined.maxByOrNull { it.members }
        if (big != null && big.members >= (pod.summary?.humans ?: 0)) Rituals.noteCount(context, big.name, big.members)
        else pod.summary?.humans?.let { Rituals.noteCount(context, "your pod", it) }
    }
    // Connected while the app is on screen; the server keeps the pod's history meanwhile.
    LifecycleStartEffect(pod) {
        // Opening the app at all means the last nudge wasn't ignored.
        Nudge.opened(context)
        journey.opened()
        Nudge.schedule(context)
        pod.start(persona)
        onStopOrDispose { pod.stop() }
    }
    var brief by remember { mutableStateOf(bundled) }
    var loaded by remember { mutableStateOf(false) }
    // Cards kept in the open demo that came in with this sign-in: the setup chat mentions them.
    var demoCardsIn by remember { mutableStateOf(0) }

    // Today opens from the local cache; nothing here waits on the network.
    LaunchedEffect(Unit) {
        brief = repo.latestBrief { bundled }
        // Newer pack from the pod server, if one is set and reachable. Today never waits on this.
        pod.latestBrief()?.let { raw -> runCatching { repo.cacheBrief(raw) }.getOrNull() }?.let { if (it.date >= brief.date || brief.sample) brief = it }
        repo.ensureCached(brief)
        // Cards kept in the open demo before joining go into Review first, so the day loads them as saved.
        com.upscpods.app.data.DemoCards.take(context)?.let { raw -> repo.importDemoCards(raw).let { n -> demoCardsIn = n; if (n > 0) Metrics.track("demo_cards", JsonObject(mapOf("n" to JsonPrimitive(n)))) } }
        repo.loadInto(day)
        loaded = true
        closedDays = repo.closedDays()
        staged.checkStamps(closedDays, pod.joinedOn)
        library.refresh()
        ca.refresh()
    }
    val hindi = persona?.language == ReadingLanguage.HINDI
    com.upscpods.app.ui.PauseSource.library = library; com.upscpods.app.ui.PauseSource.hindi = hindi
    // Jeetu · AI, the method coach: on with the server's flag, off in result week (quiet hours are his own check).
    com.upscpods.app.data.Jeetu.enabled = config.on("jeetu") && result == null; com.upscpods.app.data.Jeetu.hindi = hindi
    // AI voices: a Listen button, only when the server says so, never in result week.
    com.upscpods.app.data.Voice.enabled = config.voice && result == null; com.upscpods.app.data.Voice.server = { pod.serverUrl }
    val jeetu = remember { com.upscpods.app.data.JeetuClient { pod.serverUrl } }
    // Coaching centres, the student side (data/Institute.kt): only while the server's institutes flag is on and signed in.
    val institute = remember { com.upscpods.app.data.Institute(context) { pod.serverUrl } }
    val centresOn = config.institutes && Auth.signedIn
    LaunchedEffect(centresOn) { if (centresOn) institute.refresh() }
    val bank = remember { Practice.loadBank(context) }
    val mains = remember(brief, hindi) { Practice.mainsTask(brief, hindi) }
    var questions by remember { mutableStateOf(emptyList<PracticeQuestion>()) }
    var saved by remember { mutableStateOf(emptyList<NewsItem>()) }
    var archive by remember { mutableStateOf(emptyList<Brief>()) }
    var cardsToRead by remember { mutableStateOf<Brief?>(null) }
    var overlay by rememberSaveable {
        mutableStateOf(when {
            fromNudge -> Overlay.CHAI
            ritual == Ritual.ANSWER_HOUR || ritual == Ritual.COMEBACK -> Overlay.ANSWER_STUDIO
            ritual == Ritual.SUNDAY_CA -> Overlay.CA
            else -> Overlay.NONE
        })
    }
    // A ritual done: Chotu's reaction, and a stamp the first time (W4).
    var reward by remember { mutableStateOf<Ritual?>(null) }
    // The nudge this open came from, until its screen is closed.
    var arrived by rememberSaveable { mutableStateOf(ritual) }
    val ritualDone = { r: Ritual -> if (Rituals.finished(context, r)) { reward = r; staged.award(r.stamp) } }
    var yesterdayQ by remember { mutableStateOf<PracticeQuestion?>(null) }
    // The one review queue: questions and syllabus topics due today (FSRS), at most SyllabusMap.REVIEW_MAX at once.
    var reviewQs by remember { mutableStateOf(emptyList<PracticeQuestion>()) }
    var reviewTopics by remember { mutableStateOf(emptyList<TopicCheck>()) }
    val loadReview: suspend () -> Unit = {
        val nodes = syllabusMap.nodes()
        reviewTopics = syllabusMap.due().mapNotNull { id ->
            syllabusNode(id)?.let { (p, t) -> t?.let { TopicCheck(id, p.short, it.name, nodes[id]?.note ?: "") } }
        }.take(SyllabusMap.REVIEW_MAX).let { l -> interleaveBy(l) { it.paper } }
        reviewQs = repo.dueCards().mapNotNull { item -> item.text(hindi).mcq?.let { PracticeQuestion("card-${item.id}", item.topic, it, item.id, true) } }
            .take(SyllabusMap.REVIEW_MAX - reviewTopics.size).let { l -> interleaveBy(l) { it.topic } }
    }
    // "Just 5 minutes": when it started, while it runs.
    var fiveAt by rememberSaveable { mutableStateOf<Long?>(null) }
    // "Why this works" and the reading shelf open on one entry; Back returns where they came from.
    var guideAnchor by rememberSaveable { mutableStateOf<String?>(null) }
    var guideBack by rememberSaveable { mutableStateOf(Overlay.NONE) }
    val openWhy = { key: String -> guideBack = overlay; guideAnchor = key; overlay = Overlay.SHOULDERS }
    val openShelf = { book: String? -> guideBack = if (overlay == Overlay.SHOULDERS) guideBack else overlay; guideAnchor = book; overlay = Overlay.SHELF }
    var woopDue by remember { mutableStateOf(week.woopDue()) }
    var woop by remember { mutableStateOf(week.woop()) }
    var mirror by remember { mutableStateOf(week.mirror()) }
    // Mock papers: the paper in progress lives in a file, so it resumes after the app is closed.
    val mocks = remember { Mocks(context) }
    val prep = remember { Prep(context) }
    var misses by remember { mutableStateOf(prep.misses()) }
    // A distress match anywhere keeps offers away for a day (the never-list).
    remember(prep) { DistressMatcher.onMatch = { prep.markCare() }; true }
    var activeMock by remember { mutableStateOf(mocks.active()) }
    var mockHistory by remember { mutableStateOf(mocks.history()) }
    var mockUsedUp by remember { mutableStateOf(false) }
    // Set when a mock or a practice set ends; Chotu's 2-line debrief follows (see showDebrief).
    var debriefDue by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { if (activeMock != null) overlay = Overlay.MOCK }
    val startMock = { p: MockPaper ->
        scope.launch {
            // With Plus switched on, full papers count against the monthly allowance. The quick mock never does.
            if (config.plus && !p.quick && !community.useMockAllowance()) { mockUsedUp = true; Metrics.paywallShown("mock_allowance"); return@launch }
            activeMock = mocks.start(p)
            Metrics.mockStart(p.id, p.questions.size)
            Focus.start(context, mocks.focusMinutes(p), p.title)
            overlay = Overlay.MOCK
        }
        Unit
    }
    val submitMock = { m: ActiveMock ->
        val rec = mocks.submit(m)
        Metrics.mockDone(m.paper.id, rec.attempted, m.paper.questions.size, rec.minutes)
        Focus.stop(context)
        // A wrong Chai-card question enters the review queue and comes back in Prelims practice (FSRS sets when).
        m.paper.questions.forEachIndexed { i, q ->
            val a = m.answers[i]
            // Every wrong answer goes to the error log (mock insights, revise my misses).
            if (a != null) { if (a != q.en.answerIndex) prep.addMiss(PrepQ(q.id, q.topic, q.en)) else prep.clearMiss(q.id) }
            if (q.cardId != null && a != null && a != q.en.answerIndex) {
                val pq = PracticeQuestion(q.id, q.topic, com.upscpods.app.data.Mcq(q.en.question, q.en.options, q.en.answerIndex, q.en.explanation), q.cardId, false)
                scope.launch { repo.recordAnswer(pq, false) }
            }
        }
        activeMock = null
        journey.did(Starter.MOCK)
        misses = prep.misses()
        mockHistory = mocks.history()
        overlay = Overlay.MOCK_RESULT
        debriefDue = true
    }
    var libraryItem by rememberSaveable { mutableStateOf<String?>(null) }
    // A piece opened from the Learn hub returns there; everything else returns home.
    var libraryBack by rememberSaveable { mutableStateOf(Overlay.NONE) }
    val openItem = { id: String -> libraryBack = if (overlay == Overlay.LEARN) Overlay.LEARN else Overlay.NONE; libraryItem = id; overlay = Overlay.LIBRARY }
    // Learn and play, long reads and the Plus tools (data/Prep.kt, ui/PrepScreens.kt).
    var readId by rememberSaveable { mutableStateOf<String?>(null) }
    // The current-affairs week and scene to open; no week means the latest (the Sunday nudge opens that one).
    var caWeek by rememberSaveable { mutableStateOf<String?>(null) }
    var caScene by rememberSaveable { mutableStateOf(0) }
    var prepTool by rememberSaveable { mutableStateOf(PrepTool.WEEKLY) }
    var prepBack by rememberSaveable { mutableStateOf(Overlay.NONE) }
    val openTool = { t: PrepTool -> if (overlay != Overlay.PREP_TOOL) prepBack = overlay; prepTool = t; overlay = Overlay.PREP_TOOL }
    val openPlusInfo = { if (overlay != Overlay.PLUS_INFO) prepBack = overlay; overlay = Overlay.PLUS_INFO }
    var plusMember by remember { mutableStateOf<Boolean?>(null) }
    // The member's plan from /plus/status (its end date and how it came), for the gold Plus pieces (ui/PlusWelcome.kt).
    var plusPlan by remember { mutableStateOf<JsonObject?>(null) }
    // Debug builds only: a "plus" switch in the "debug" prefs opens the Plus tools for demos and screenshots.
    val debugPlus = remember { BuildConfig.DEBUG && context.getSharedPreferences("debug", Context.MODE_PRIVATE).getBoolean("plus", false) }
    val plusGate = if (debugPlus) PlusGate(member = true) else PlusGate(member = plusMember == true, loading = plusMember == null)
    val plusQuiet = prep.quiet(day.paused, result != null) != null
    // Quiet times stop the app from raising Plus unasked. When the member opens Plus themselves (the top-bar door,
    // Me → Plus, a "See what Plus adds"), the page and its Buy button work at any hour; only a result day stays quiet.
    // (v25, owner 5 Dec 2026: at midnight there was no way to buy Plus at all.)
    val plusAskQuiet = result != null
    val bankQs = remember(bank) { bank.map { PrepQ(it.id, it.topic, MockMcq(it.en.question, it.en.options, it.en.answerIndex, it.en.explanation)) } }
    val prepAnswer = { q: PrepQ, right: Boolean -> effort.answer(q.topic, right); if (right) prep.clearMiss(q.id) else prep.addMiss(q); misses = prep.misses() }
    val weekQs = remember(archive, brief) { prep.chaiQuestions((listOf(brief) + archive).distinctBy { it.date }, 7) }
    val monthQs = remember(archive, brief) { prep.chaiQuestions((listOf(brief) + archive).distinctBy { it.date }, 30) }
    LaunchedEffect(loaded, brief, day.savedCards) {
        if (!loaded) return@LaunchedEffect
        archive = repo.archive()
        if (questions.isEmpty()) questions = Practice.prelimsSet(brief, bank, hindi)
        saved = repo.savedCards()
        if (yesterdayQ == null) yesterdayQ = recall.yesterdayQuestion(brief, archive, hindi)
        loadReview()
    }
    // Save every change to the day.
    LaunchedEffect(loaded) {
        if (loaded) snapshotFlow { day.snapshot() }.drop(1).collect {
            repo.persist(it, brief)
            // The planning mirror's log: planned vs done minutes. Paused days don't count.
            if (!day.paused) { Week.minutesOf(it).let { (planned, done) -> week.logMinutes(planned, done) }; effort.logDay(it) }
        }
    }
    var tab by rememberSaveable { mutableStateOf(when (ritual) { Ritual.QUIZ_NIGHT -> Tab.POD; Ritual.MONDAY_GOAL -> Tab.TODAY; Ritual.CHECK_IN -> Tab.MASCOT; else -> Tab.TODAY }) }
    // Chotu's chat is a screen off the bar: its back arrow returns to the tab it was opened from.
    var chotuFrom by rememberSaveable { mutableStateOf(Tab.TODAY) }
    val openChotu = { if (tab != Tab.MASCOT) chotuFrom = tab; tab = Tab.MASCOT }
    // A tapped Chotu check-in opens the chat with that check-in's own line and facts.
    LaunchedEffect(Unit) { if (ritual == Ritual.CHECK_IN && result == null) chotu.startCheckIn(Rituals.lastCheckIn(context), hindi) }
    // Usage analytics: the screen's name only (Metrics.screen skips the private ones).
    LaunchedEffect(tab, overlay) { Metrics.screen(if (overlay != Overlay.NONE) overlay.name else tab.name) }
    // With a matched pod, the open rooms are one tap away on the Pod tab.
    var showRooms by rememberSaveable { mutableStateOf(false) }
    // Me's open page lives here so the top bar can show its title and a back arrow.
    var mePage by rememberSaveable { mutableStateOf(MePage.HOME) }
    // Each tab keeps its scroll and inputs while you're elsewhere.
    val tabState = rememberSaveableStateHolder()
    // Chotu's tour runs once, right after onboarding (and again after "Redo the first-run steps").
    var touring by rememberSaveable { mutableStateOf(!staged.toured) }
    var prepSub by rememberSaveable { mutableStateOf(PrepSub.TODAY) }
    // Each study tab shows its own page, however it was reached (the bar, Back, a nudge, a link).
    LaunchedEffect(tab) {
        when (tab) {
            Tab.TODAY -> prepSub = PrepSub.TODAY
            Tab.SYLLABUS -> prepSub = PrepSub.SYLLABUS
            Tab.PRACTICE -> if (prepSub !in setOf(PrepSub.PRACTICE, PrepSub.MOCKS, PrepSub.PLAN)) prepSub = PrepSub.PRACTICE
            else -> Unit
        }
    }
    var syllabusPaper by rememberSaveable { mutableStateOf<String?>(null) }
    var syllabusFocus by rememberSaveable { mutableStateOf<String?>(null) }
    // Practice → PYQ: past UPSC papers from the library, opened on a paper or one syllabus topic. A Mains one goes to
    // Answer Studio as the picked question, and Studio's back returns to the list.
    // Read off the main thread: 85 papers are about 2,750 questions, too many to decode while a screen is being drawn.
    val pyqPapers by androidx.compose.runtime.produceState(emptyList<com.upscpods.app.data.PyqPaper>(), library.items) {
        value = kotlinx.coroutines.withContext(kotlinx.coroutines.Dispatchers.Default) { Pyqs.papers(library) }
    }
    val pyqCounts = remember(pyqPapers) { Pyqs.counts(Pyqs.all(pyqPapers)) }
    // The 60-second win on Today and its guess in Close the Day (ui/QuickWin.kt).
    val quickWins = remember { com.upscpods.app.ui.QuickWins(context, syllabusMap) }
    val winBank = remember(pyqPapers) { com.upscpods.app.ui.WinBank(Pyqs.all(pyqPapers)) }
    // Chotu's pointer for today: one topic and its past questions, leaning to the paper the member worries about.
    val chotuHintToday = remember(pyqCounts, LocalDate.now()) { chotuHint(staged.value("optional_subject"), staged.value("weak_paper"), pyqCounts) }
    var pyqPaper by rememberSaveable { mutableStateOf<String?>(null) }
    var pyqTopic by rememberSaveable { mutableStateOf<String?>(null) }
    var studioPyq by remember { mutableStateOf<MainsTask?>(null) }
    // Plus tools are gated by the member's plan whatever the admin flag says, so this asks whenever Prep or a tool opens.
    // The tour ends on the Plus pitch, with the server's prices.
    var plusPrice by remember { mutableStateOf<Int?>(null) }
    var jeetuTaste by remember { mutableStateOf(false) }
    // A test account may reset everything from Me (TesterReset.kt); debug builds always may.
    var tester by remember { mutableStateOf(BuildConfig.DEBUG) }
    var resetting by remember { mutableStateOf(false) }
    LaunchedEffect(overlay, tab, touring) {
        if (plusMember == null || tab in STUDY_TABS || tab == Tab.MASCOT || tab == Tab.ME || touring || overlay in setOf(Overlay.PREP_TOOL, Overlay.PLUS_INFO, Overlay.MOCK_RESULT, Overlay.CA))
            community.plusStatus()?.let {
                plusMember = it.plan != null; plusPrice = it.yearlyInr(); plusPlan = it.plan
                tester = it.tester || BuildConfig.DEBUG
                // Chotu on the phone is Plus only; the answer is remembered so it works without internet too.
                if (!debugPlus) chotu.plusAnswered(it.plan != null)
                // Jeetu: Plus, or a free member's first-14-days taste. An older server sends nothing: Plus only.
                jeetuTaste = it.jeetu?.available == true
                if (it.jeetu != null) jeetu.available = it.jeetu.available || it.plan != null
            } ?: run { if (plusMember == null) plusMember = false }
    }
    LaunchedEffect(debugPlus) { if (debugPlus) chotu.plusAnswered(true) }
    // Plus, as far as Chotu knows: the server's last answer (kept 14 days), for check-ins, wins and the debrief.
    val plusChotu = chotu.plus || plusGate.member
    // Jeetu from Chotu's chip: Plus members and the free taste, until the server says no, while Jeetu is on and awake.
    val jeetuFromChotu = (plusChotu || jeetuTaste) && jeetu.available && com.upscpods.app.data.Jeetu.awake
    // The 2-line debrief after a mock or a practice set: everyone, as on the web (counts only, no model); never in a result week.
    var debrief by remember { mutableStateOf<com.upscpods.app.data.StudyFacts?>(null) }
    LaunchedEffect(debriefDue) {
        if (!debriefDue) return@LaunchedEffect
        debriefDue = false
        if (result == null) debrief = chotu.facts()?.takeIf { it.debrief(hindi) != null }
    }
    // Google Play Billing for Plus (data/PlayBilling.kt, server play.ts): only in a build made with PLAY_BILLING, for someone
    // signed in, and only while the server's plus and play_billing flags are on and its Play check is set up. Otherwise
    // nothing here runs. It also runs for members, to finish a purchase that was granted but not yet closed with Google.
    val playAccount = { Auth.session?.let { it.memberId.ifBlank { pod.memberId } } }
    val playBilling = remember { if (PlayBilling.built) PlayBilling(context, community, playAccount) else null }
    // A granted purchase: Plus at once, then the plan's end date for the welcome and the Me card.
    playBilling?.onGranted = { plusMember = true; chotu.plusAnswered(true); scope.launch { community.plusStatus()?.plan?.let { plusPlan = it } } }
    val playRuns = PlayRules.mayRun(PlayBilling.built, config.plus, config.playBilling, PlayBilling.serverReady == true, playAccount())
    val playOn = playBilling != null && PlayRules.mayBuy(playRuns, plusMember)
    // On switching on, on a changed account, and each time the app comes back (a pending payment may have gone through).
    LifecycleResumeEffect(playBilling, playRuns, playAccount()) {
        playBilling?.on = playRuns
        playBilling?.resume()
        onPauseOrDispose { }
    }
    DisposableEffect(playBilling) { onDispose { playBilling?.close() } }
    // Plus that feels like Plus (ui/PlusWelcome.kt): the end date, what Plus adds, and where each one opens.
    // Debug Plus has no plan on the server, so it shows a year from today.
    val plusEnds = plusEndDate(plusPlan) ?: if (debugPlus) LocalDate.now().plusYears(1) else null
    val plusSrc = plusSource(plusPlan) ?: if (debugPlus) "play" else null
    val perks = PlusPerk.shown(jeetu.available)
    var jeetuBack by rememberSaveable { mutableStateOf(Overlay.PROGRESS) }
    val openPerk = { p: PlusPerk ->
        overlay = Overlay.NONE
        when (p.go) {
            PerkGo.MOCKS -> { prepSub = PrepSub.MOCKS; tab = tabOf(PrepSub.MOCKS) }
            PerkGo.INSIGHTS -> openTool(PrepTool.INSIGHTS)
            PerkGo.REVISE -> openTool(PrepTool.REVISE)
            PerkGo.WEEKLY -> openTool(PrepTool.WEEKLY)
            PerkGo.COMPILE -> openTool(PrepTool.COMPILE)
            PerkGo.STUDIO -> { studioPyq = null; overlay = Overlay.ANSWER_STUDIO }
            PerkGo.CHOTU -> openChotu()
            PerkGo.JEETU -> { jeetuBack = Overlay.NONE; overlay = Overlay.JEETU }
            PerkGo.CA -> { caWeek = null; caScene = 0; overlay = Overlay.CA }
            PerkGo.NONE -> Unit
        }
    }
    // "Welcome to Plus", once per account: right after a purchase, or the first open of this version for a member.
    // The account it's kept under: the signed-in member, or this phone's pod id where sign-in isn't in use.
    val welcomeAccount = playAccount() ?: pod.memberId.ifBlank { null }
    var welcomeSeen by remember(welcomeAccount) { mutableStateOf(welcomeAccount?.let { PlusWelcome.seen(context, it) } ?: true) }
    LaunchedEffect(plusGate.member, plusGate.loading, welcomeSeen, touring, result, overlay) {
        val account = welcomeAccount
        if (PlusWelcome.due(plusGate.member, plusGate.loading, welcomeSeen, touring, result != null, account) && overlay in setOf(Overlay.NONE, Overlay.PLUS_INFO)) {
            overlay = Overlay.PLUS_WELCOME
        }
    }
    var tool by rememberSaveable { mutableStateOf(ShelfTool.COMPASS) }
    LaunchedEffect(day.dayClosed) { if (loaded) { closedDays = repo.closedDays(); staged.checkStamps(closedDays, pod.joinedOn) } }
    // One practice set's topic scores, for the season counter, mastery stamps and the app's guesses.
    var session by remember { mutableStateOf(mapOf<String, Pair<Int, Int>>()) }
    val finishPractice = {
        val n = session.values.sumOf { it.second }
        if (n > 0) {
            staged.practiceFinished(session)
            scope.launch { community.seasonAdd(n) }
        }
        session = emptyMap()
    }
    var needToTalk by rememberSaveable { mutableStateOf(false) }
    val openNeedToTalk = { needToTalk = true }

    // What the person has done, read from the stores the app already keeps (nothing new leaves the phone).
    var inReview by remember { mutableIntStateOf(0) }
    LaunchedEffect(loaded, journey.tick, overlay) { if (loaded) inReview = repo.reviewCount() }
    val memory = remember(journey.tick, mapTick, overlay, misses, mockHistory, day.done.size, reviewTopics, reviewQs, inReview, pod.podId, tab) {
        val ans = effort.answers().values.flatMap { it.values }
        Memory(
            questions = ans.sumOf { it.getOrElse(1) { 0 } },
            right = ans.sumOf { it.getOrElse(0) { 0 } },
            inReview = inReview,
            dueToday = reviewTopics.size + reviewQs.size,
            topicsMet = syllabusMap.counts().filterKeys { it != com.upscpods.app.data.MapState.NONE }.values.sum(),
            answers = answerLog.all().size,
            mocks = mockHistory.size,
            daysActive = (effort.days().keys + effort.answers().keys).size,
            misses = misses.size,
            chaiDone = TaskId.CHAI in day.done,
            practiceDone = TaskId.PRELIMS in day.done,
            reviewedToday = syllabusMap.reviewedOn == LocalDate.now().toString(),
            nudgeSet = Nudge.time(context) != null && Nudge.canNotify(context),
            inPod = pod.podId != null,
        )
    }
    // 5 Dec 2026 redesign (ui/Showcase.kt): the first week, time invested, progress stamps and the shelf of everything.
    val firstWeek = remember { com.upscpods.app.ui.FirstWeek(context) }
    var weekTick by remember { mutableIntStateOf(0) }
    val markWeek = { st: com.upscpods.app.ui.WeekStep -> firstWeek.mark(st); weekTick++ }
    // A first-week step counts once its screen is actually open, however it was reached.
    // A first-week step ticks after 45 seconds spent in it, not on opening: a tap and back out is not a step done.
    val weekStepHere = when {
        overlay == Overlay.CHAI -> com.upscpods.app.ui.WeekStep.CHAI
        overlay == Overlay.LEARN || overlay == Overlay.LIBRARY -> com.upscpods.app.ui.WeekStep.LEARN
        overlay == Overlay.ANSWER_STUDIO -> com.upscpods.app.ui.WeekStep.MARKS
        overlay == Overlay.PYQ -> com.upscpods.app.ui.WeekStep.PYQ
        overlay == Overlay.MOCK || (tab == Tab.PRACTICE && prepSub == PrepSub.MOCKS) -> com.upscpods.app.ui.WeekStep.MOCK
        overlay == Overlay.FIRST_WEEK -> com.upscpods.app.ui.WeekStep.WEEK
        else -> null
    }
    LaunchedEffect(weekStepHere) {
        val st = weekStepHere ?: return@LaunchedEffect
        if (st != com.upscpods.app.ui.WeekStep.WEEK) kotlinx.coroutines.delay(45_000)
        markWeek(st)
    }
    var minuteTick by remember { mutableIntStateOf(0) }
    LaunchedEffect(Unit) { while (true) { kotlinx.coroutines.delay(60_000); minuteTick++ } }
    val investedMin = remember(overlay, tab, journey.tick, mapTick, minuteTick) { com.upscpods.app.ui.TimeInvested.minutes(context) }
    LaunchedEffect(memory, investedMin) { com.upscpods.app.ui.progressStamps(staged, memory, investedMin) }
    val openGame = { runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://aspiran.in/dispatch/?from=app"))) }; Unit }
    val openWeekStep: (com.upscpods.app.ui.WeekStep) -> Unit = { st ->
        when (st) {
            com.upscpods.app.ui.WeekStep.CHAI -> overlay = Overlay.CHAI
            com.upscpods.app.ui.WeekStep.LEARN -> overlay = Overlay.LEARN
            com.upscpods.app.ui.WeekStep.MARKS -> { studioPyq = null; overlay = Overlay.ANSWER_STUDIO }
            com.upscpods.app.ui.WeekStep.PYQ -> { pyqPaper = null; pyqTopic = null; studioPyq = null; overlay = Overlay.PYQ }
            com.upscpods.app.ui.WeekStep.MOCK -> { prepSub = PrepSub.MOCKS; tab = Tab.PRACTICE }
            com.upscpods.app.ui.WeekStep.GAME -> { markWeek(st); openGame() }
            com.upscpods.app.ui.WeekStep.WEEK -> overlay = Overlay.FIRST_WEEK
        }
    }
    // The shelf: real counts from what's in the app right now; a kind with nothing in it isn't shown.
    val shelfTiles = remember(library.items, pyqPapers, hindi) {
        val pieces = prep.pieces(library).size
        val reads = prep.reads(library).size
        val talks = library.items.count { it.kind == "audio-lecture" }
        val papers = mocks.papers(library).size
        val pyqs = pyqPapers.sumOf { it.questions.size }
        fun n(i: Int) = java.text.NumberFormat.getIntegerInstance(java.util.Locale("en", "IN")).format(i)
        listOfNotNull(
            if (pyqs > 0) com.upscpods.app.ui.ShelfTile(n(pyqs), if (hindi) "UPSC के पिछले सवाल, विषय के हिसाब से" else "past UPSC questions, by topic", com.upscpods.app.ui.ShelfIcon.PAPER) {
                pyqPaper = null; pyqTopic = null; studioPyq = null; overlay = Overlay.PYQ } else null,
            com.upscpods.app.ui.ShelfTile("3", if (hindi) "चाय कार्ड हर सुबह 7 बजे" else "Chai cards every morning at 7", com.upscpods.app.ui.ShelfIcon.CUP) { overlay = Overlay.CHAI },
            if (pieces > 0) com.upscpods.app.ui.ShelfTile(n(pieces), if (hindi) "एक्सप्लेनर, गेम और लैब" else "explainers, games and labs", com.upscpods.app.ui.ShelfIcon.PLAY) { overlay = Overlay.LEARN } else null,
            com.upscpods.app.ui.ShelfTile("Marks Back", if (hindi) "आपका मेन्स उत्तर, 10 में से अंक" else "your Mains answer, marked out of 10", com.upscpods.app.ui.ShelfIcon.PEN) { studioPyq = null; overlay = Overlay.ANSWER_STUDIO },
            com.upscpods.app.ui.ShelfTile("48", if (hindi) "वैकल्पिक विषय, हर एक" else "optionals, every one", com.upscpods.app.ui.ShelfIcon.BOOKS) { overlay = Overlay.OPTIONAL },
            if (papers > 0) com.upscpods.app.ui.ShelfTile(n(papers), if (hindi) "पूरे मॉक पेपर" else "full mock papers", com.upscpods.app.ui.ShelfIcon.MOCK, plus = true) { prepSub = PrepSub.MOCKS; tab = Tab.PRACTICE } else null,
            if (reads > 0) com.upscpods.app.ui.ShelfTile(n(reads), if (hindi) "लंबे लेख" else "long reads", com.upscpods.app.ui.ShelfIcon.READ) { overlay = Overlay.READS } else null,
            if (talks > 0) com.upscpods.app.ui.ShelfTile(n(talks), if (hindi) "ऑडियो लेक्चर" else "audio lectures", com.upscpods.app.ui.ShelfIcon.AUDIO) { overlay = Overlay.TALKS } else null,
            com.upscpods.app.ui.ShelfTile("1", if (hindi) "रणनीति गेम: डिस्ट्रिक्ट डिस्पैच" else "strategy game: District Dispatch", com.upscpods.app.ui.ShelfIcon.MAP) { markWeek(com.upscpods.app.ui.WeekStep.GAME); openGame() },
        )
    }
    var nudgeAsk by rememberSaveable { mutableStateOf(false) }
    // Where each "Next up" goes. A step is marked done where it actually happens, not here.
    val goTo: (Go) -> Unit = { g ->
        when (g) {
            Go.CHAI -> overlay = Overlay.CHAI
            Go.NUDGE -> nudgeAsk = true
            Go.POD -> tab = Tab.POD
            Go.PRACTICE -> overlay = Overlay.PRELIMS
            Go.REVIEW -> overlay = Overlay.REVIEW
            Go.ANSWER -> { studioPyq = null; overlay = Overlay.ANSWER_STUDIO }
            Go.MOCK -> mocks.quick(archive, bank)?.let { startMock(it) } ?: run { prepSub = PrepSub.MOCKS; tab = tabOf(PrepSub.MOCKS) }
            Go.WEEK -> overlay = Overlay.FIRST_WEEK
            Go.PREP -> { prepSub = PrepSub.TODAY; tab = tabOf(PrepSub.TODAY) }
            Go.NONE -> {}
        }
    }

    // Back from any tab goes home to the Adda first (Me's own pages step back to Me before that).
    BackHandler(enabled = overlay == Overlay.NONE && tab != Tab.TODAY) { tab = if (tab == Tab.MASCOT) chotuFrom else Tab.TODAY }
    BackHandler(enabled = overlay != Overlay.NONE) {
        overlay = when (overlay) {
            Overlay.SHOULDERS, Overlay.SHELF -> guideBack
            Overlay.LIBRARY -> libraryBack
            Overlay.READER -> Overlay.READS
            Overlay.PREP_TOOL, Overlay.PLUS_INFO -> prepBack
            Overlay.ANSWER_STUDIO -> if (studioPyq != null) Overlay.PYQ else Overlay.NONE
            else -> Overlay.NONE
        }
    }
    val answer = { q: PracticeQuestion, right: Boolean ->
        room.logRight(right)
        effort.answer(q.topic, right)
        if (q.isReview) effort.reviewed()
        val (r, t) = session[q.topic] ?: (0 to 0)
        session = session + (q.topic to ((r + if (right) 1 else 0) to (t + 1)))
        q.cardId?.let { recall.record(it, right, q.topic) }
        scope.launch { repo.recordAnswer(q, right) }
        Metrics.practiceAnswer(if (q.isReview) "review" else "prelims", q.topic, right)
        if (right) prep.clearMiss(q.id) else prep.addMiss(PrepQ(q.id, q.topic, MockMcq(q.mcq.question, q.mcq.options, q.mcq.answerIndex, q.mcq.explanation)))
        misses = prep.misses()
        Unit
    }

    // Everything the app keeps on this phone. The server address stays, so the person can sign in again.
    val wipeLocal = {
        ProfileStore.clear(context)
        com.upscpods.app.data.Safety.forget()
        Metrics.forget()
        roadmap.forget()
        scope.launch { repo.deleteJournal() }
        pod.forget()
        rooms.forget()
        langRequests.clear()
        library.forget()
        mocks.forget(); activeMock = null; mockHistory = emptyList()
        prep.forget(); misses = emptyList()
        recall.forget()
        syllabusMap.forget(); mapTick++
        week.forget()
        effort.forget()
        com.upscpods.app.data.JeetuPlans.forget(context)
        staged.forget()
        journey.forget()
        Focus.forget(context)
        Nudge.set(context, null)
        chotu.newChat()
        profile = ProfileStore.load(context)
    }
    // Access switched off (from /me/status, any 403 account_suspended, or the pod socket closing with 4403).
    Auth.suspended?.let { support ->
        SuspendedScreen(support, onSignInAgain = { Auth.clearSuspended() },
            onDeleteLocal = { wipeLocal(); Auth.clearSuspended() }, onNeedToTalk = { gateTalk = true })
        if (gateTalk) NeedToTalkSheet(onDial, onDismiss = { gateTalk = false })
        return
    }

    // The bottom bar (P, 6 Dec: "I don't see the bottom drawer on some screens"): on every tab and on the list screens
    // opened from them. Sessions you step into (Chai, a mock, a question set, Close the Day, a game) stay full-screen with Back.
    val navBar: @Composable () -> Unit = {
        NavigationBar {
            Tab.entries.filter { it.inBar }.forEach { t ->
                NavigationBarItem(
                    selected = tab == t,
                    onClick = {
                        // The bar opens Syllabus plain; a picked topic is only for the moment it was picked.
                        if (t == Tab.SYLLABUS && tab != Tab.SYLLABUS) syllabusFocus = null
                        overlay = Overlay.NONE
                        tab = t
                        // Each study tab opens on its own page; Practice remembers Practice, Mocks or My Plan.
                        when (t) {
                            Tab.TODAY -> prepSub = PrepSub.TODAY
                            Tab.SYLLABUS -> prepSub = PrepSub.SYLLABUS
                            Tab.PRACTICE -> if (prepSub !in setOf(PrepSub.PRACTICE, PrepSub.MOCKS, PrepSub.PLAN)) prepSub = PrepSub.PRACTICE
                            else -> Unit
                        }
                    },
                    alwaysShowLabel = true,
                    label = { Text(t.label) },
                    // New messages from others, in your rooms and your pod (sell-first plan W3).
                    icon = {
                        val n = if (t == Tab.POD) rooms.unreadTotal + (if (tab != Tab.POD) pod.unread else 0) else 0
                        if (n > 0) BadgedBox(badge = { Badge { Text(if (n > 99) "99+" else n.toString()) } }) { TabIcon(t.glyph, selected = tab == t) }
                        else TabIcon(t.glyph, selected = tab == t)
                    },
                )
            }
        }
    }

    Box(Modifier.fillMaxSize()) {
    Column(Modifier.fillMaxSize()) {
    Box(Modifier.weight(1f)) {
    when (overlay) {
        Overlay.CHAI -> ChaiScreen(
            brief, day,
            caseFile = caseFile,
            preferHindi = hindi,
            onClose = { overlay = Overlay.NONE },
            chotu = chotu,
            library = library,
            onOpenItem = openItem,
            yesterday = yesterdayQ,
            onYesterday = { q, right ->
                q.cardId?.let { recall.answeredYesterday(it, right, q.topic) }
                effort.answer(q.topic, right)
                Metrics.practiceAnswer("chai", q.topic, right)
                // Right or wrong, yesterday's card goes into the review queue (FSRS sets when it comes back).
                scope.launch { repo.recordAnswer(q, right) }
                yesterdayQ = null
            },
            onExamAnswer = { id, right ->
                val item = brief.items.firstOrNull { it.id == id }
                recall.record(id, right, item?.topic ?: "")
                effort.answer(item?.topic ?: "", right)
                Metrics.practiceAnswer("chai", item?.topic, right)
                // Every Chai question answered joins the review queue: it comes back just before you'd forget it.
                item?.text(hindi)?.mcq?.let { scope.launch { repo.recordAnswer(PracticeQuestion("card-$id", item.topic, it, id, false), right) } }
            },
            onWhy = openWhy,
        )
        Overlay.CARDS -> cardsToRead?.let { b ->
            ChaiScreen(b, day, preferHindi = hindi, onClose = { overlay = Overlay.NONE }, archive = true, chotu = chotu, library = library, onOpenItem = openItem)
        } ?: run { overlay = Overlay.NONE }
        Overlay.PRELIMS -> PrelimsScreen(
            questions,
            onAnswer = answer,
            onFinished = { day.markDone(TaskId.PRELIMS); finishPractice(); debriefDue = true; journey.did(Starter.QUESTIONS) },
            onClose = { overlay = Overlay.NONE; session = emptyMap() },
        )
        Overlay.REVIEW -> ReviewScreen(
            reviewTopics, reviewQs,
            onCheck = { t, g -> room.logRight(g >= com.upscpods.app.data.Fsrs.GOOD); effort.reviewed(); syllabusMap.check(t.id, g); mapTick++ },
            onAnswer = answer,
            onFinished = { syllabusMap.reviewedOn = LocalDate.now().toString(); finishPractice(); journey.did(Starter.REVIEW) },
            onClose = { overlay = Overlay.NONE; scope.launch { loadReview() } },
            notesFor = room::notesFor,
        )
        Overlay.MAINS -> MainsScreen(
            mains,
            partTime = persona?.partTime == true,
            hindi = hindi,
            load = { repo.draft(mains.id) },
            save = { text -> scope.launch { repo.saveDraft(mains.id, text) } },
            onDone = { day.markDone(TaskId.MAINS); journey.did(Starter.ANSWER) },
            onClose = { overlay = Overlay.NONE },
        )
        Overlay.ANSWER_STUDIO -> AnswerStudioScreen(
            listOfNotNull(studioPyq) + Practice.studioQuestions(brief, hindi), community, answerLog, rooms, pod, persona, hindi,
            onOpenNeedToTalk = openNeedToTalk,
            onClose = { overlay = if (studioPyq != null) Overlay.PYQ else Overlay.NONE; arrived = null },
            banner = when (arrived) {
                Ritual.ANSWER_HOUR -> if (hindi) "आंसर आवर: रूम का आज का प्रश्न चुना हुआ है। तैयार हों तो टाइमर शुरू करें।" else "Answer hour: the room's question for today is picked. Start the timer when you're ready."
                Ritual.COMEBACK -> if (hindi) "वापसी मुबारक। बस एक 7 मिनट का उत्तर।" else "Welcome back. Just one 7-minute answer."
                else -> null
            },
            onAnswered = { if (arrived == Ritual.COMEBACK) ritualDone(Ritual.COMEBACK); ritualDone(Ritual.ANSWER_HOUR); journey.did(Starter.ANSWER) },
            focusArea = staged.value("rubric_weak"),
        )
        Overlay.CLOSE_DAY -> CloseTheDayScreen(
            day, onDial, openNeedToTalk,
            onSave = { entry ->
                if (entry.mood == com.upscpods.app.data.Mood.HEAVY.name) prep.markCare()
                scope.launch { repo.saveJournal(entry) }; Metrics.ritualOnce("close_day"); Metrics.rateAfter("close_day")
            },
            onClose = { overlay = Overlay.NONE },
            onLampOff = if (library.lampOff() != null) ({ overlay = Overlay.LAMP }) else null,
            onWhy = { openWhy(Guide.WHY_CLOSE) },
            guess = { com.upscpods.app.ui.WinGuessSection(winBank, quickWins) },
            quote = { night -> library.quoteFor(if (night) "night" else "if-then") },
            onReadMore = { openShelf(it) },
        )
        Overlay.SHOULDERS -> ShouldersScreen(
            guideAnchor,
            onOpenBook = { openShelf(it) },
            onOpenShelf = { openShelf(null) },
            onClose = { overlay = guideBack },
        )
        Overlay.SHELF -> ShelfScreen(guideAnchor, onClose = { overlay = guideBack })
        Overlay.FOCUS -> FocusScreen(onClose = { overlay = Overlay.NONE })
        Overlay.MOCK -> activeMock?.let { m ->
            PrepSpace {
                MockPaperScreen(m, onChange = { activeMock = it; mocks.save(it) }, onSubmit = submitMock,
                    onLeave = { overlay = Overlay.NONE; prepSub = PrepSub.MOCKS; tab = tabOf(PrepSub.MOCKS) })
            }
        } ?: run { overlay = Overlay.NONE }
        Overlay.MOCK_RESULT -> {
            val rec = mockHistory.lastOrNull()
            val last = remember(mockHistory) { mocks.last() }
            if (rec != null && last != null) PrepSpace {
                MockResultScreen(rec, last, mockHistory, mocks.band(rec), resultWeek = result != null,
                    shareBand = { community.mockBand(rec.id, rec.pct)?.also { mocks.saveBand(rec, it) } },
                    onClose = { overlay = Overlay.NONE; prepSub = PrepSub.MOCKS; tab = tabOf(PrepSub.MOCKS) },
                    onSeePlus = if (plusMember == false && !plusQuiet) openPlusInfo else null)
            } else overlay = Overlay.NONE
        }
        Overlay.TOOL -> Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background).statusBarsPadding()) { ShelfToolScreen(tool, staged, onClose = { overlay = Overlay.NONE }) }
        Overlay.LIBRARY -> library.items.firstOrNull { it.id == libraryItem }?.let { item ->
            LibraryScreen(item, library, hindi, onClose = { if (item.data["play"] != null) prep.markLearnt(item.id); overlay = libraryBack })
        } ?: run { overlay = Overlay.NONE }
        Overlay.LEARN -> LearnHubScreen(library, prep, hindi, !plusGate.member, onOpen = openItem, onTool = openTool, onClose = { overlay = Overlay.NONE })
        Overlay.CENTRE -> com.upscpods.app.ui.InstituteScreen(institute, hindi, persona?.name, onNeedToTalk = openNeedToTalk, onClose = { overlay = Overlay.NONE })
        Overlay.LISTEN -> com.upscpods.app.ui.ListenScreen(prep.reads(library), library.items.filter { it.kind == "walk-script" || it.kind == "audio-lecture" }, hindi, library::url,
            onOpenRead = { readId = it; overlay = Overlay.READER }, onClose = { overlay = Overlay.NONE })
        Overlay.READS -> LongReadsScreen(prep.reads(library), prep, hindi, onOpen = { readId = it; overlay = Overlay.READER }, onClose = { overlay = Overlay.NONE })
        Overlay.READER -> prep.reads(library).firstOrNull { it.first.id == readId }?.let { (item, r) ->
            ReaderScreen(item, r, prep, hindi, onFocus = { mins -> Focus.start(context, mins, "Reading") }, onClose = { overlay = Overlay.READS }, mediaUrl = library::url)
        } ?: run { overlay = Overlay.READS }
        Overlay.PREP_TOOL -> {
            val back = { overlay = prepBack }
            when (prepTool) {
                PrepTool.WEEKLY -> WeeklyTestScreen(weekQs, plusGate, plusQuiet, prepAnswer, onSeePlus = openPlusInfo, onClose = back)
                PrepTool.COMPILE -> CompilationScreen(monthQs, plusGate, plusQuiet, onSeePlus = openPlusInfo, onClose = back)
                PrepTool.REVISE -> ReviseScreen(misses, plusGate, plusQuiet, prepAnswer, onSeePlus = openPlusInfo, onPrelims = { overlay = Overlay.PRELIMS }, onClose = back)
                PrepTool.INSIGHTS -> InsightsScreen(mockHistory, misses, plusGate, plusQuiet, onRevise = { openTool(PrepTool.REVISE) },
                    onMocks = { overlay = Overlay.NONE; prepSub = PrepSub.MOCKS; tab = tabOf(PrepSub.MOCKS) }, onSeePlus = openPlusInfo,
                    onOpenNode = { p, t -> syllabusPaper = p; syllabusFocus = t; overlay = Overlay.NONE; prepSub = PrepSub.SYLLABUS; tab = tabOf(PrepSub.SYLLABUS) }, onClose = back)
            }
        }
        // Reached from a preview's "See what Plus adds". In quiet times the pilot ask goes quiet; the page stays.
        Overlay.PLUS_INFO -> PlusInfoScreen(
            mocks.papers(library), weekQs, bankQs, misses, mockHistory, prep.pieces(library).size, prep.reads(library).size, plusWays(prep.pieces(library)),
            plusGate, plusAskQuiet, hindi, prepAnswer, onTool = openTool,
            onMocks = { overlay = Overlay.NONE; prepSub = PrepSub.MOCKS; tab = tabOf(PrepSub.MOCKS) }, onClose = { overlay = prepBack },
            play = if (playOn && playBilling != null) PlayBuy(playBilling.busy, playBilling.note?.text(hindi)) { (context as? Activity)?.let(playBilling::buy) } else null,
            topicsLit = memory.topicsMet, questions = memory.questions,
        )
        Overlay.ESSAY -> EssayScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.FIRST_WEEK -> {
            val showPlus = plusMember == false && !plusQuiet && result == null
            LaunchedEffect(showPlus) { if (showPlus) Metrics.track("offer_shown", kotlinx.serialization.json.buildJsonObject { put("moment", kotlinx.serialization.json.JsonPrimitive("first_week")) }) }
            FirstWeekScreen(memory, remember(journey.tick) { effort.days().values.count { TaskId.CHAI.name in it.done } }, hindi, showPlus,
                onSeePlus = { journey.weekSeen(); openPlusInfo() },
                onClose = { journey.weekSeen(); overlay = Overlay.NONE })
        }
        Overlay.CASE_FILE -> com.upscpods.app.ui.CaseFileScreen(caseFile, onClose = { overlay = Overlay.NONE })
        Overlay.PROGRESS -> com.upscpods.app.ui.ProgressScreen(answerLog, mocks, syllabusMap, caseFile, staged.value("target_year"), onClose = { overlay = Overlay.NONE },
            rightDays = room.rightDays(), onAskJeetu = { jeetuBack = Overlay.PROGRESS; overlay = Overlay.JEETU })
        Overlay.JEETU -> com.upscpods.app.ui.AskJeetuScreen(jeetu, onOpenChotu = null, onClose = { overlay = jeetuBack })
        Overlay.PLUS_WELCOME -> {
            // Counted as seen once it's actually on screen (the root can be rebuilt behind the greeting at launch).
            LaunchedEffect(Unit) { welcomeAccount?.let { PlusWelcome.markSeen(context, it) }; welcomeSeen = true }
            PlusWelcomeScreen(plusEnds, hindi, perks,
            onStart = { overlay = Overlay.NONE; prepSub = PrepSub.TODAY; tab = Tab.TODAY },
            onSeeAll = { overlay = Overlay.NONE; mePage = MePage.PLUS; tab = Tab.ME },
            onPerk = openPerk)
        }
        Overlay.WALK -> com.upscpods.app.ui.WalkScreen(reviewTopics.map { it.id to it.name }, brief.items, hindi, library, onClose = { overlay = Overlay.NONE })
        Overlay.PRINT -> com.upscpods.app.ui.PrintScreen(syllabusMap, reviewQs.map { it.mcq.question }, mocks.papers(library), hindi, library, onClose = { overlay = Overlay.NONE })
        Overlay.OPTIONAL -> com.upscpods.app.ui.OptionalScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.TERMS -> com.upscpods.app.ui.TermsScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.SKELETONS -> com.upscpods.app.ui.SkeletonsScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.ETHICS -> com.upscpods.app.ui.EthicsScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.CSAT -> com.upscpods.app.ui.CsatScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.SHEETS -> com.upscpods.app.ui.SheetsScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.TALKS -> com.upscpods.app.ui.TalksScreen(library, hindi, onClose = { overlay = Overlay.NONE })
        Overlay.INTERVIEW -> InterviewScreen(library, community, hindi, onOpenNeedToTalk = openNeedToTalk, onClose = { overlay = Overlay.NONE })
        Overlay.PYQ -> PyqScreen(pyqPapers, pyqPaper?.let { PyqFocus(it, pyqTopic) },
            onWrite = { studioPyq = it; overlay = Overlay.ANSWER_STUDIO },
            onClose = { studioPyq = null; overlay = Overlay.NONE })
        Overlay.CA -> CaPlayerScreen(
            ca, caWeek, caScene, plusGate, plusQuiet, hindi,
            onNode = { p, t -> syllabusPaper = p; syllabusFocus = t; overlay = Overlay.NONE; prepSub = PrepSub.SYLLABUS; tab = tabOf(PrepSub.SYLLABUS) },
            onSeePlus = openPlusInfo,
            onWeekDone = { ritualDone(Ritual.SUNDAY_CA) },
            onClose = { if (arrived == Ritual.SUNDAY_CA) { prepSub = PrepSub.TODAY; tab = tabOf(PrepSub.TODAY) }; overlay = Overlay.NONE; arrived = null },
            tryIt = library.interactives(),
        )
        Overlay.LAMP -> library.lampOff()?.let { w ->
            LampOff(w, library, hindi && library.items.any { it.kind == "winddown" && it.hindi }, onClose = { overlay = Overlay.NONE })
        } ?: run { overlay = Overlay.NONE }
        Overlay.NONE -> Scaffold(
            topBar = {
                Column {
                val inMePage = tab == Tab.ME && mePage != MePage.HOME
                TopAppBar(
                    title = {
                        // Plus members carry a small gold PLUS beside the title; it opens Me → Plus.
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text(if (inMePage) mePage.title else tab.label)
                            if (plusGate.member && !(tab == Tab.ME && mePage == MePage.PLUS)) PlusPill(hindi) { tab = Tab.ME; mePage = MePage.PLUS }
                            // Everyone else always has one door to Plus, on every tab (v25 had none once the Prep tab went).
                            else if (config.plus && plusMember == false && result == null) com.upscpods.app.ui.GetPlusPill(hindi) { openPlusInfo() }
                        }
                    },
                    navigationIcon = {
                        if (inMePage) TextButton(onClick = { mePage = MePage.HOME }) { Text("←") }
                        else if (tab == Tab.MASCOT) TextButton(onClick = { tab = chotuFrom }) { Text("←") }
                    },
                    actions = {
                        // One quiet ⋮ menu on every tab (crisis protocol: "Need to talk" in the overflow menu on every
                        // screen). It used to be a text button that sat in the bar all day; owner, 25 Nov 2026.
                        var menu by remember { mutableStateOf(false) }
                        Box {
                            TextButton(onClick = { menu = true }, modifier = Modifier.semantics { contentDescription = "More" }) {
                                Text("⋮", style = MaterialTheme.typography.titleLarge)
                            }
                            androidx.compose.material3.DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                                androidx.compose.material3.DropdownMenuItem(
                                    text = { Text(if (hindi) "♡ किसी से बात करनी है?" else "♡ Need to talk?") },
                                    onClick = { menu = false; needToTalk = true })
                                val darkNow = isDark()
                                androidx.compose.material3.DropdownMenuItem(
                                    text = { Text(if (darkNow) "☀ Light mode" else "☾ Dark mode") },
                                    onClick = { menu = false; ThemeChoice.set(context, if (darkNow) ThemeChoice.Mode.LIGHT else ThemeChoice.Mode.DARK) })
                                // Which build this is, so anyone can tell (owner, 3 Dec 2026). Not a button.
                                androidx.compose.material3.DropdownMenuItem(
                                    text = { Text("Version ${BuildConfig.VERSION_NAME} (${BuildConfig.VERSION_CODE})", style = MaterialTheme.typography.bodySmall) },
                                    onClick = { menu = false }, enabled = false)
                            }
                        }
                    },
                )
                config.banner?.let { a ->
                    AnnouncementBanner(a,
                        onOpenLink = { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(it))) },
                        onDismiss = { config.dismiss(a.id) })
                }
                if (!authOptional && (Auth.access == Access.OFFLINE_OK || Auth.access == Access.OFFLINE_EXPIRED)) {
                    OfflineBanner(expired = Auth.access == Access.OFFLINE_EXPIRED) { if (Auth.check(pod.serverUrl, force = true) == Access.OK) pod.start(persona) }
                }
                }
            },
            bottomBar = { navBar() },
            floatingActionButton = {
                if (tab in STUDY_TABS && result == null) ChotuFab(
                    chotuHintToday, hindi, quiet = day.paused,
                    onOpenChat = openChotu,
                    onOpenTopic = { h -> syllabusPaper = h.paper.id; syllabusFocus = h.topic.name; prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS },
                    plus = plusGate.member,
                )
            },
        ) { padding ->
            val m = Modifier.padding(padding)
            // The Adda's cards, now on Today: the coaching centre's card and the first-week journey.
            val addaTop: @Composable () -> Unit = { if (centresOn) com.upscpods.app.ui.CentreAddaCard(institute) { overlay = Overlay.CENTRE } }
            val podAnswers = { scope.launch { community.syncProfile(staged.synced()) }; Unit }
            tabState.SaveableStateProvider(tab.name) {
            when (tab) {
                Tab.POD -> if (showRooms || (pod.podId == null && config.podsOpen)) RoomsScreen(
                    rooms, persona, openNeedToTalk, onOpenSettings = { tab = Tab.ME; mePage = MePage.SETTINGS }, modifier = m, library = library,
                    onBackToPod = if (pod.podId != null) ({ showRooms = false }) else null,
                    resultDay = result,
                ) else PodTab(
                    pod, openNeedToTalk, onOpenSettings = { tab = Tab.ME; mePage = MePage.SETTINGS }, modifier = m, library = library, hindi = hindi,
                    top = {
                        TextButton(onClick = { showRooms = true }, modifier = Modifier.padding(horizontal = 8.dp)) {
                            Text(if (rooms.unreadTotal > 0) "Open rooms · ${rooms.unreadTotal} new" else "Open rooms")
                        }
                        // The three matching questions, asked together, once, when they help find a pod.
                        ProfileAskCard(staged, "pod", quiet = result != null || day.paused, onSynced = {
                            scope.launch { community.syncProfile(staged.synced()) }
                        })
                        StayOrMoveCard(pod, staged) { stay ->
                            scope.launch { community.choose(stay)?.let { s -> pod.updateSummary(s); s.podId?.let { pod.switchTo(it, persona) } } }
                        }
                    },
                    resultDay = result,
                )
                Tab.MASCOT -> MascotTab(
                    chotu, openNeedToTalk, m,
                    hindi = hindi,
                    // "Your week": Plus members any day; everyone on Sundays (owner, 22 Nov 2026).
                    showWeek = plusChotu || LocalDate.now().dayOfWeek == java.time.DayOfWeek.SUNDAY,
                    onJeetu = if (jeetuFromChotu) ({ chotu.askJeetu(jeetu, hindi) }) else null,
                    onPlanChange = if (jeetuFromChotu) ({ t -> chotu.sendPlanChange(jeetu, t, hindi) }) else null,
                    resultQuiet = result?.let { "It's a result week, so I'm staying quiet. Whatever happened, you're more than a roll number. Your pod and Need to talk are here." },
                    onRemember = { staged.addNote(it) },
                    onOpenPod = { tab = Tab.POD },
                    onOpenRoadmap = { prepSub = PrepSub.PLAN; tab = tabOf(PrepSub.PLAN) },
                )
                Tab.TODAY, Tab.SYLLABUS, Tab.PRACTICE -> if (tab == Tab.TODAY && result != null) AddaTab(
                    persona, pod, community, result, brief, day, staged,
                    onOpenPod = { tab = Tab.POD }, onOpenChotu = { talk -> if (talk) chotu.mode = "talk"; openChotu() },
                    onOpenChai = { overlay = Overlay.CHAI }, onOpenTask = { overlay = if (it == TaskId.PRELIMS) Overlay.PRELIMS else Overlay.MAINS },
                    onOpenPrep = { prepSub = PrepSub.TODAY }, onOpenShelf = { tool = it; overlay = Overlay.TOOL }, onOpenNeedToTalk = openNeedToTalk,
                    onSwitchOffMine = if (config.resultNow == null && staged.myResultMode) ({ staged.setMyResultMode(false) }) else null,
                    onPodAnswers = podAnswers, modifier = m,
                ) else PrepSpace {
                    Column(m) {
                        // Practice holds three pages; Today and Syllabus are one page each.
                        if (tab == Tab.PRACTICE) Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            listOf(PrepSub.PRACTICE, PrepSub.MOCKS, PrepSub.PLAN).forEach { sub ->
                                FilterChip(selected = prepSub == sub, onClick = { prepSub = sub }, label = { Text(sub.label) })
                            }
                        }
                        // Learn (was Syllabus, 5 Dec 2026): the syllabus, and every format one tap away.
                        if (prepSub == PrepSub.SYLLABUS) com.upscpods.app.ui.LearnFormatsRow(hindi, listOf(
                            (if (hindi) "एक्सप्लेनर और गेम" else "Explainers and games") to { overlay = Overlay.LEARN },
                            (if (hindi) "करंट अफ़ेयर्स" else "Current affairs") to { caWeek = null; caScene = 0; overlay = Overlay.CA },
                            (if (hindi) "लंबे लेख" else "Long reads") to { overlay = Overlay.READS },
                            (if (hindi) "ऑडियो" else "Audio") to { overlay = Overlay.TALKS },
                            (if (hindi) "वैकल्पिक विषय" else "Optionals") to { overlay = Overlay.OPTIONAL },
                            (if (hindi) "शब्दावली" else "Terms") to { overlay = Overlay.TERMS },
                        ))
                        // No rainbow paper strip on Today (P, 6 Dec: too much colour, pulls the eye from what matters). Papers live on Learn.
                        // Members without Plus see one line about it on Today's 3 and Practice, never in quiet times.
                        if (prepSub == PrepSub.PRACTICE && plusMember == false && !plusGate.member && !plusQuiet) PlusBanner(hindi) { openPlusInfo() }
                        val inner = Modifier.weight(1f)
                        when (prepSub) {
                            PrepSub.SYLLABUS -> SyllabusTab(
                                inner, library, prep, hindi, plusGate, syllabusPaper,
                                onPaper = { syllabusPaper = it; syllabusFocus = null }, onOpenItem = openItem,
                                onOpenRead = { readId = it; overlay = Overlay.READER }, onSeePlus = openPlusInfo, focus = syllabusFocus,
                                pyqs = pyqCounts, onPyq = { p, t -> pyqPaper = p; pyqTopic = t; studioPyq = null; overlay = Overlay.PYQ },
                                optional = staged.value("optional_subject"),
                                map = remember(mapTick) { syllabusMap.nodes() },
                                onMeet = { id, note -> syllabusMap.meet(id, note); mapTick++; scope.launch { loadReview() } },
                                onUse = { id, how -> syllabusMap.use(id, how); mapTick++ },
                                onReset = { id -> syllabusMap.reset(id); mapTick++; scope.launch { loadReview() } },
                                onOpenReview = { overlay = Overlay.REVIEW },
                            )
                            PrepSub.TODAY -> TodayScreen(
                                brief, day, persona,
                                onOpenChai = { overlay = Overlay.CHAI },
                                onOpenCloseDay = { overlay = Overlay.CLOSE_DAY },
                                onOpenTask = { overlay = if (it == TaskId.PRELIMS) Overlay.PRELIMS else Overlay.MAINS },
                                onOpenPod = { tab = Tab.POD },
                                reviewDue = reviewTopics.size + reviewQs.size,
                                reviewed = syllabusMap.reviewedOn == LocalDate.now().toString(),
                                onOpenReview = { overlay = Overlay.REVIEW },
                                mapLine = remember(mapTick) { SyllabusMap.line(syllabusMap.counts()) },
                                vines = remember(mapTick) { staged.value("optional_subject").let { o -> vinesOf(syllabusFor(o), syllabusMap.nodes(), !o.isNullOrBlank()) } },
                                onOpenMap = { prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS },
                                // The old first-week path (Journey) is replaced on Today by the new first week (Showcase.kt); one "next" list only.
                                top = { AddaTopCards(persona, pod, staged, podAnswers, top = addaTop, journey = {}) },
                                bottom = { AddaBottomCards(persona, pod, community, day, staged, onOpenShelf = { tool = it; overlay = Overlay.TOOL }, onPodAnswers = podAnswers) },
                                win = { com.upscpods.app.ui.QuickWinCard(winBank, quickWins, onLit = { mapTick++ }, onOpenTopic = { prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS }) },
                                garden = {
                                    com.upscpods.app.ui.GardenLine(memory.topicsMet, reviewTopics.size, hindi,
                                        onWater = { overlay = Overlay.REVIEW }, onGarden = { prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS })
                                },
                                firstWeek = { com.upscpods.app.ui.FirstWeekCard(firstWeek, weekTick, hindi, onOpen = openWeekStep) },
                                showcase = {
                                    com.upscpods.app.ui.EverythingShelf(shelfTiles, hindi)
                                    // No Plus card on Today (mood design, 6 Dec): the GET PLUS pill in the top bar is the door.
                                },
                                quietDay = staged.firstDay,
                                // From day two Today opens by mood; day one stays quiet (one next step).
                                mood = if (staged.firstDay) null else ({
                                    com.upscpods.app.ui.MoodToday(
                                        hindi = hindi, leaves = memory.topicsMet, chaiDone = memory.chaiDone, mainsTopic = mains.topic,
                                        quick = { com.upscpods.app.ui.QuickWinCard(winBank, quickWins, onLit = { mapTick++ }, onOpenTopic = { prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS }) },
                                        quickReady = !winBank.isEmpty(),
                                        onPractice = { overlay = Overlay.PRELIMS },
                                        onChai = { overlay = Overlay.CHAI },
                                        onAnswer = { studioPyq = null; overlay = Overlay.ANSWER_STUDIO },
                                        onPlay = openGame,
                                        onBinge = { overlay = Overlay.LEARN },
                                        onTalk = { tab = Tab.POD },
                                        onWind = { overlay = Overlay.CLOSE_DAY },
                                        onGarden = { prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS },
                                    )
                                }),
                                modifier = inner,
                                pod = pod,
                                mainsTopic = mains.topic,
                                onFiveMinutes = { fiveAt = System.currentTimeMillis() },
                                onWhy = { openWhy(Guide.WHY_TODAY) },
                                weekly = {
                                    // The week in scenes (W7), then the earlier weeks on its shelf.
                                    CaWeekCard(ca, plusGate, plusQuiet, hindi, tryIt = library.interactives()) { w, n -> caWeek = w; caScene = n; overlay = Overlay.CA }
                                    // The variety, shown off: today's topic in every format we have for it.
                                    SevenWays(library, prep, hindi, onOpen = openItem, onSeeAll = { overlay = Overlay.LEARN })
                                    // Week one: Mains medium, working, one a day. Not on the first day: the first run has just asked enough.
                                    if (!staged.firstDay) ProfileAskCard(staged, "today", quiet = result != null || day.paused)
                                    // Monday: a fresh week (WOOP). Then the week's line, and once a week the mirror.
                                    val w = woop
                                    when {
                                        woopDue && !staged.firstDay -> WoopCard(
                                            quote = library.quoteFor("monday"), hindi = hindi,
                                            canShare = pod.status == PodStatus.ONLINE,
                                            onSave = { entry, share ->
                                                week.saveWoop(entry)
                                                ritualDone(Ritual.MONDAY_GOAL)
                                                if (share) pod.say("My wish for this week: ${entry.wish}")
                                                woop = entry; woopDue = false
                                            },
                                            onSkip = { week.skipWoop(); woopDue = false },
                                            onReadMore = { openShelf(it) },
                                        )
                                        w != null -> WoopLine(w)
                                    }
                                    val mm = mirror
                                    if (!woopDue && mm != null && LocalDate.now().dayOfWeek == DayOfWeek.MONDAY) {
                                        PlanningMirror(mm, day.weeklyTarget,
                                            onSize = { day.weeklyTarget = it; week.answerMirror(); mirror = null },
                                            onLeave = { week.answerMirror(); mirror = null })
                                    }
                                },
                            )
                            PrepSub.PRACTICE -> PracticeTab(
                                day, persona, mains, saved, archive,
                                onOpenPrelims = { overlay = Overlay.PRELIMS },
                                onOpenMains = { overlay = Overlay.MAINS },
                                onOpenStudio = { studioPyq = null; overlay = Overlay.ANSWER_STUDIO },
                                pyqCount = pyqPapers.sumOf { it.questions.size },
                                onOpenPyq = { pyqPaper = null; pyqTopic = null; studioPyq = null; overlay = Overlay.PYQ },
                                essayCount = essays(library).size,
                                onOpenEssays = { overlay = Overlay.ESSAY },
                                interviewReady = boardQuestions(library).isNotEmpty(),
                                onOpenInterview = { overlay = Overlay.INTERVIEW },
                                caseCount = caseFile.entries.size,
                                onOpenCaseFile = { overlay = Overlay.CASE_FILE },
                                onOpenProgress = { overlay = Overlay.PROGRESS },
                                onOpenWalk = { overlay = Overlay.WALK },
                                onOpenPrint = { overlay = Overlay.PRINT },
                                onOpenOptional = { overlay = Overlay.OPTIONAL },
                                onOpenTerms = { overlay = Overlay.TERMS },
                                skeletonCount = library.items.count { it.kind == "mains-skeleton" },
                                onOpenSkeletons = { overlay = Overlay.SKELETONS },
                                caseStudyCount = library.items.count { it.kind == "gs4-case" },
                                onOpenEthics = { overlay = Overlay.ETHICS },
                                csatWeeks = library.items.count { it.kind == "csat-week" },
                                onOpenCsat = { overlay = Overlay.CSAT },
                                talkCount = library.items.count { it.kind == "audio-lecture" },
                                onOpenTalks = { overlay = Overlay.TALKS },
                                sheetCount = library.items.count { it.kind == "printable" },
                                onOpenSheets = { overlay = Overlay.SHEETS },
                                onOpenCards = { cardsToRead = it; overlay = Overlay.CARDS },
                                modifier = inner,
                                library = library,
                                onOpenItem = openItem,
                                reviewDue = reviewTopics.size + reviewQs.size,
                                onOpenReview = { overlay = Overlay.REVIEW },
                                prepEntries = {
                                    val pieces = prep.pieces(library)
                                    PrepEntries(
                                        pieces = pieces.size, questions = pieces.sumOf { prep.sizeOf(it.first) }, reads = prep.reads(library).size,
                                        plusOn = plusMember != true, showPlusInfo = plusMember != true && !plusQuiet,
                                        onLearn = { overlay = Overlay.LEARN }, onReads = { overlay = Overlay.READS },
                                        onTool = openTool, onPlusInfo = openPlusInfo,
                                        listen = com.upscpods.app.ui.listenLine(prep.reads(library), library.items.filter { it.kind == "walk-script" || it.kind == "audio-lecture" }),
                                        onListen = { overlay = Overlay.LISTEN },
                                        member = plusGate.member,
                                    )
                                },
                            )
                            PrepSub.MOCKS -> MockListTab(
                                papers = mocks.papers(library),
                                quick = remember(archive) { mocks.quick(archive, bank) },
                                active = activeMock,
                                history = mockHistory,
                                onStart = startMock,
                                onResume = { overlay = Overlay.MOCK },
                                onOpenResult = { overlay = Overlay.MOCK_RESULT },
                                modifier = inner,
                            )
                            PrepSub.PLAN -> Column(inner.verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                                Text("My Plan", style = MaterialTheme.typography.titleLarge)
                                ProfileAskCard(staged, "plan", quiet = result != null || day.paused)
                                RoadmapSection(roadmap)
                                FlatCard {
                                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                        Text("Your rhythm", style = MaterialTheme.typography.titleMedium)
                                        Rhythm(closedDays, weeks = 4)
                                    }
                                }
                                OutlinedButton(onClick = { overlay = Overlay.FOCUS }) { Text("Focus mode") }
                                mirror?.let { t ->
                                    PlanningMirror(t, day.weeklyTarget,
                                        onSize = { day.weeklyTarget = it; week.answerMirror(); mirror = null },
                                        onLeave = { week.answerMirror(); mirror = null })
                                }
                                KnowThePaper(remember(prepSub) { recall.weakTopics() }, library.quoteFor("know-yourself"), hindi) { openShelf(it) }
                                HonestNumbers()
                                PlanBBothWays()
                                HonestGuideLinks(onOpenShelf = { openShelf(null) }, onOpenShoulders = { openWhy("") })
                            }
                        }
                    }
                }
                Tab.ME -> MeTab(
                    persona, staged, community, langRequests, closedDays,
                    plusOn = config.plus,
                    member = plusGate.member, plusEnds = plusEnds, plusSource = plusSrc, perks = perks, onPerk = openPerk,
                    progress = {
                        com.upscpods.app.ui.MeProgressCard(memory.topicsMet, investedMin, memory.questions, memory.daysActive, staged.stamps.size, hindi,
                            onStamps = { mePage = MePage.STAMPS })
                    },
                    testerReset = if (!tester) null else ({
                        com.upscpods.app.ui.TesterResetCard(hindi, resetting) {
                            // Same order as Delete my data: the server's copy (progress, Plus, the sign-in) first, then the
                            // Firebase user, then every file on the phone, and the app starts again as on a fresh install.
                            resetting = true
                            scope.launch {
                                if (!community.privacyDelete() && Auth.signedIn) {
                                    resetting = false
                                    android.widget.Toast.makeText(context, if (hindi) "अभी रीसेट नहीं हुआ। इंटरनेट से जुड़कर फिर कोशिश करें।"
                                        else "Not reset yet. Connect to the internet and try again.", android.widget.Toast.LENGTH_LONG).show()
                                    return@launch
                                }
                                Auth.deleteFirebaseUser()
                                wipeLocal()
                                com.upscpods.app.ui.TesterReset.wipeAndRestart(context)
                            }
                        }
                    }),
                    centre = if (centresOn) com.upscpods.app.ui.centreMeLine(institute) else null,
                    onCentre = { overlay = Overlay.CENTRE },
                    adminResult = config.resultNow != null,
                    onOpenNeedToTalk = openNeedToTalk,
                    page = mePage,
                    // Me → Plus for someone without Plus opens the full Plus page, Buy button included.
                    onPage = { if (it == MePage.PLUS && !plusGate.member) openPlusInfo() else mePage = it },
                    onSignOut = if (authOptional) null else ({ pod.stop(); scope.launch { Auth.signOut() }; mePage = MePage.HOME }),
                    chotu = chotu,
                    modifier = m,
                    room = room,
                    hindi = hindi,
                    play = if (playOn && playBilling != null) PlayBuy(playBilling.busy, playBilling.note?.text(hindi)) { (context as? Activity)?.let(playBilling::buy) } else null,
                    plusQuiet = plusAskQuiet,
                    onExportRoom = {
                        scope.launch {
                            val text = room.export() + "\n\nJOURNAL\n" + repo.exportJournal().ifBlank { "No entries yet." }
                            val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
                            context.startActivity(Intent.createChooser(send, "Export my room"))
                        }
                    },
                ) { inner ->
                    MyPathTab(
                        day, persona, openNeedToTalk,
                        onRedoOnboarding = { staged.toured = false; touring = true; tab = Tab.TODAY; mePage = MePage.HOME; profile = profile.copy(onboarded = false) },
                        onDeleteData = {
                            // The server's copy goes first (pod membership, messages, consent record, the sign-in account),
                            // then the Firebase user, while the phone still has the member id and the token.
                            scope.launch {
                                // Offline or refused: nothing is wiped and nobody is told it's deleted when it isn't.
                                if (!community.privacyDelete() && Auth.signedIn) {
                                    android.widget.Toast.makeText(context, if (hindi) "अभी डिलीट नहीं हुआ। इंटरनेट से जुड़कर फिर कोशिश करें, या hello@aspiran.in पर लिखें।"
                                        else "Not deleted yet. Connect to the internet and try again, or write to hello@aspiran.in.", android.widget.Toast.LENGTH_LONG).show()
                                    return@launch
                                }
                                Auth.deleteFirebaseUser()?.let { android.widget.Toast.makeText(context, it, android.widget.Toast.LENGTH_LONG).show() }
                                wipeLocal()
                            }
                            Unit
                        },
                        onExportJournal = {
                            scope.launch {
                                val text = repo.exportJournal().ifBlank { "No entries yet." }
                                val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
                                context.startActivity(Intent.createChooser(send, "Export my journal"))
                            }
                        },
                        onDeleteJournal = { scope.launch { repo.deleteJournal() } },
                        serverUrl = pod.serverUrl,
                        onServerUrl = { url -> pod.stop(); pod.serverUrl = url; pod.start(persona); scope.launch { config.refresh(); library.refresh(); ca.refresh() } },
                        onOpenFocus = { overlay = Overlay.FOCUS },
                        modifier = inner,
                    )
                }
            }
            }
        }
    }
    }
    if (overlay in NAV_OVERLAYS) navBar()
    }

    // The five-minute pill floats over Today and the three tasks while it runs.
    val start = fiveAt
    if (start != null && (overlay in setOf(Overlay.CHAI, Overlay.PRELIMS, Overlay.MAINS) || (overlay == Overlay.NONE && tab == Tab.TODAY))) {
        FiveMinutePill(
            start,
            onStop = { fiveAt = null; overlay = Overlay.NONE },
            onKeepGoing = { fiveAt = null },
            modifier = Modifier.align(Alignment.BottomCenter).navigationBarsPadding().padding(bottom = 88.dp),
        )
    }
    StampToast(staged, Modifier.align(Alignment.TopCenter).statusBarsPadding().padding(top = 72.dp))
    // A nudge tapped with the app already open: the same screen a cold open from it gets.
    LaunchedEffect(nudged) {
        val r = nudged ?: return@LaunchedEffect
        arrived = r
        if (r == Ritual.SUNDAY_CA) { caWeek = null; caScene = 0 }
        studioPyq = null
        overlay = when (r) {
            Ritual.CHAI -> Overlay.CHAI
            Ritual.ANSWER_HOUR, Ritual.COMEBACK -> Overlay.ANSWER_STUDIO
            Ritual.SUNDAY_CA -> Overlay.CA
            else -> Overlay.NONE
        }
        tab = when (r) { Ritual.QUIZ_NIGHT -> Tab.POD; Ritual.MONDAY_GOAL -> Tab.TODAY; Ritual.CHECK_IN -> Tab.MASCOT; else -> Tab.TODAY }
        if (r == Ritual.CHECK_IN && result == null) chotu.startCheckIn(Rituals.lastCheckIn(context), hindi)
        onNudged()
    }
    // The ritual's actions: Today's Chai read, every quiz question answered (the others are hooked where they happen).
    LaunchedEffect(TaskId.CHAI in day.done) { if (TaskId.CHAI in day.done) { ritualDone(Ritual.CHAI); journey.did(Starter.CHAI) } }
    // Opening the Pod tab is meeting your pod (or, before matching, the open rooms).
    // "How was joining your pod?" only after they have looked at the pod, on the way out of the Pod tab.
    var podLooked by remember { mutableStateOf(false) }
    LaunchedEffect(tab) {
        if (tab == Tab.POD) { journey.did(Starter.POD); if (pod.podId != null) { podLooked = true; staged.award("joined_pod") } }
        else if (podLooked) { podLooked = false; Metrics.rateAfter("pod_joined") }
    }
    LaunchedEffect(pod.quiz?.id, pod.quizMine.size) {
        val q = pod.quiz
        if (q != null && q.questions.isNotEmpty() && pod.quizMine.size >= q.questions.size) ritualDone(Ritual.QUIZ_NIGHT)
    }
    // One-tap rating after a key moment; never during a result week.
    if (result == null) RatingSheet(Modifier.align(Alignment.BottomCenter).navigationBarsPadding().padding(bottom = 88.dp))
    // Right after the welcome: the product itself, not a tour of the tabs (owner, 25 Nov 2026).
    // Right after the welcome: Chotu's four questions, the syllabus revealed, and one topic to start on (owner, 4 Dec 2026).
    if (touring && overlay == Overlay.NONE && result == null) SetupChat(
        persona?.name, hindi, staged,
        depthsFor = { o -> paperDepths(library, prep, o, pyqCounts) },
        pyqs = pyqCounts, demoCards = demoCardsIn,
        onSynced = { scope.launch { community.syncProfile(staged.synced()) } },
        onStartTopic = { p, t -> staged.toured = true; touring = false; syllabusPaper = p; syllabusFocus = t; prepSub = PrepSub.SYLLABUS; tab = Tab.SYLLABUS },
        onChai = { staged.toured = true; touring = false; prepSub = PrepSub.TODAY; tab = Tab.TODAY; overlay = Overlay.CHAI },
        onLater = { staged.toured = true; touring = false; prepSub = PrepSub.TODAY; tab = Tab.TODAY },
    )
    // A new version from Play: a small pop-over, never in the middle of something (data/Updates.kt).
    if (overlay == Overlay.NONE && !touring) UpdateBar(updates, hindi, onUpdate = { updates.start(updateLauncher) },
        modifier = Modifier.align(Alignment.BottomCenter).navigationBarsPadding().padding(bottom = 88.dp))
    // (The old first-week step bar is gone: the new first week on Today is the one "next" list, 5 Dec 2026.)
    if (nudgeAsk) NudgeStepSheet(memory.inReview, hindi) { t ->
        nudgeAsk = false
        Nudge.set(context, t)
        if (t != null) journey.did(Starter.NUDGE) else journey.skip(Starter.NUDGE)
    }
    }

    reward?.let { r ->
        AlertDialog(
            onDismissRequest = { reward = null },
            title = { Text(r.title(hindi)) },
            text = { ChotuSays(Rituals.rewardLine(r, hindi), ChotuMood.PROUD) },
            confirmButton = { Button(onClick = { reward = null }) { Text(if (hindi) "बढ़िया" else "Nice") } },
        )
    }
    debrief?.let { f ->
        AlertDialog(
            onDismissRequest = { debrief = null },
            title = { Text(Brand.MASCOT_SHORT) },
            text = { ChotuSays(f.debrief(hindi) ?: "", ChotuMood.PROUD) },
            confirmButton = { Button(onClick = { debrief = null }) { Text(if (hindi) "ठीक है" else "OK") } },
            // A pattern in the numbers: Jeetu's take, only on a tap, in Chotu's thread.
            dismissButton = if (f.jeetuPattern && jeetuFromChotu) ({
                TextButton(onClick = { debrief = null; overlay = Overlay.NONE; openChotu(); chotu.newChat(); chotu.askJeetu(jeetu, hindi) }) {
                    Text(if (hindi) "Jeetu की राय चाहिए?" else "Want Jeetu's take?")
                }
            }) else null,
        )
    }
    if (mockUsedUp) {
        AlertDialog(
            onDismissRequest = { mockUsedUp = false },
            title = { Text("Your free full paper this month is used") },
            text = { Text("The quick mock is always free, and your allowance comes back next month.") },
            confirmButton = { Button(onClick = { mockUsedUp = false }) { Text("OK") } },
        )
    }
    if (needToTalk) NeedToTalkSheet(onDial, onDismiss = { needToTalk = false })
}
