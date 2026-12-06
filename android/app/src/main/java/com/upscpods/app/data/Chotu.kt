package com.upscpods.app.data

import android.app.ActivityManager
import android.util.Log
import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.BackoffPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Content
import com.google.ai.edge.litertlm.Contents
import com.google.ai.edge.litertlm.Conversation
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import com.google.ai.edge.litertlm.Message
import com.google.ai.edge.litertlm.NoRepeatNgramConfig
import com.google.ai.edge.litertlm.RepetitionPenaltyConfig
import com.google.ai.edge.litertlm.SamplerConfig
import com.google.ai.edge.litertlm.ThinkingConfig
import com.upscpods.app.Brand
import com.upscpods.app.BuildConfig
import com.upscpods.app.data.notes.Chunk
import com.upscpods.app.data.notes.Notes
import com.upscpods.app.data.notes.NotesPrompts
import com.upscpods.app.data.notes.NotesWork
import com.upscpods.app.data.notes.Script
import com.upscpods.app.data.notes.ScriptDetector
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOn
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.add
import kotlinx.serialization.json.addJsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import kotlinx.serialization.json.putJsonArray
import kotlinx.serialization.json.putJsonObject
import com.upscpods.app.data.AuthInterceptor
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

/**
 * One model the phone can download, as listed by our own pod server's /models. The file comes from our
 * server (a local folder in dev; R2, or the server passing the official Hugging Face file along, when
 * deployed), never straight from Hugging Face, so no account or token is ever needed, and it's checked by
 * SHA-256 before it's kept.
 */
@Serializable
data class ModelSpec(
    val id: String,
    val label: String,
    /** Path on the pod server, e.g. /models/files/gemma-4-E2B-it.litertlm. */
    val url: String,
    val bytes: Long,
    val sha256: String,
    /** Total RAM the phone needs, in GB, to run it without the system killing the app. */
    val minRamGb: Double,
) {
    val fileName get() = "$id.litertlm"
    /** Gemma only; anything else an older server lists (the retired Lite model) is never offered or loaded. */
    val onDevice get() = id.startsWith("gemma")
    val sizeLabel get() = if (bytes >= 1_000_000_000) "%.1f GB".format(bytes / 1e9) else "${bytes / 1_000_000} MB"
}

/** What this phone can take. Measured, not guessed from the model name. */
data class DeviceProbe(val ramGb: Double, val freeGb: Double) {
    /**
     * The smallest Gemma that fits, keeping 1 GB of storage spare (Gemma 4 E2B on most phones). Only Gemma runs on
     * the phone: the old Lite model (Qwen3 0.6B) wrote nonsense, so a phone too small for Gemma gets no offline
     * model and Chotu answers online. Null means offline Chotu isn't offered.
     */
    fun pick(models: List<ModelSpec>): ModelSpec? =
        models.filter { it.onDevice && ramGb >= it.minRamGb && freeGb >= it.bytes / 1e9 + 1.0 }.minByOrNull { it.bytes }

    companion object {
        fun of(context: Context): DeviceProbe {
            val am = context.getSystemService(ActivityManager::class.java)
            val mem = ActivityManager.MemoryInfo().also { am.getMemoryInfo(it) }
            // The on-phone model only runs on 64-bit phones; others never download it and use Chotu online.
            return DeviceProbe(if (android.os.Build.SUPPORTED_64_BIT_ABIS.isEmpty()) 0.0 else mem.totalMem / 1e9, context.filesDir.usableSpace / 1e9)
        }
    }
}

sealed interface ChotuState {
    /** Looking at the phone and the server's model list. Shown as "Checking…", never as numbers. */
    data object Checking : ChotuState
    /** Phone too small, or not enough storage. Everything else in the app still works. */
    data class Unsupported(val probe: DeviceProbe) : ChotuState
    /** No pod server set, server unreachable, or it has no model file yet. [why] is said to the person. */
    data class NoModel(val why: String) : ChotuState
    data class NotDownloaded(val model: ModelSpec, val probe: DeviceProbe) : ChotuState
    data class Downloading(val model: ModelSpec, val done: Long, val phase: DownloadPhase, val wifiOnly: Boolean) : ChotuState
    data class Loading(val model: ModelSpec) : ChotuState
    data class Ready(val model: ModelSpec) : ChotuState
    data class Failed(val model: ModelSpec, val why: String) : ChotuState
}

enum class DownloadPhase { WAITING_WIFI, WAITING_NETWORK, RUNNING, VERIFYING }

/** [cloud]: answered by the server. Never shown to the student: nobody is told where a reply came from (owner, 22 Nov 2026). */
data class ChotuTurn(
    val fromUser: Boolean,
    val text: String,
    val care: Boolean = false,
    val cloud: Boolean = false,
    /** Lets a reply be reported on its own (Play's AI-content rule). Never tied to the chat. */
    val id: String = java.util.UUID.randomUUID().toString(),
    /** A cloud reply the server signed for hearing (data/Voice.kt): its words exactly as sent, and the sig. */
    val voiceText: String? = null,
    val voiceSig: String? = null,
    /** Jeetu's reply, asked from Chotu's "Want Jeetu's take?" chip. Shown under his name in the same thread. */
    val jeetu: Boolean = false,
    /** The app's own check-in line, from a reviewed template: never a model's words. */
    val checkIn: Boolean = false,
    /** A plan Jeetu sent with this reply: a card with "Use this plan" and "Change it". */
    val plan: JeetuPlan? = null,
    /** A Prep answer written from the notes: the notes and official items it used, shown as cards under it. */
    val sources: List<NoteSource> = emptyList(),
) {
    /** The app's own fallback line (offline, stuck, server trouble), not a model's answer: it carries no source label. */
    val fromApp get() = !fromUser && (checkIn || text in setOf(Chotu.OFFLINE_REPLY, Chotu.STUCK, Chotu.CLOUD_TROUBLE))
}

/** One source card under a Prep answer: an Aspiran note, or an official item (PIB, RBI) with its date and link. */
data class NoteSource(val title: String, val label: String, val url: String? = null) {
    companion object {
        fun of(c: Chunk): NoteSource =
            if (c.isAspiranNote) NoteSource(c.title, "Aspiran notes")
            else NoteSource(c.title, listOf(c.source, prettyDate(c.date)).filter { it.isNotBlank() }.joinToString(" · "), c.url.takeIf { it.startsWith("https://") })

        private fun prettyDate(iso: String): String = runCatching {
            java.time.LocalDate.parse(iso.take(10)).format(java.time.format.DateTimeFormatter.ofPattern("d MMM yyyy", java.util.Locale.ENGLISH))
        }.getOrDefault("")
    }
}

/** A Prep question ready for the notes prompt: what was asked, the prompt, and the trimmed notes in it. */
private class NotesAsk(val question: String, val prompt: String, val chunks: List<Chunk>)

/**
 * Chotu runs on the phone once its model is downloaded (Plus). Until then, and only while online, chats go to the pod
 * server's /chotu (cloud Chotu). Distress is always checked on the phone first and never sent.
 * All Chotu chats come to the server and may be used to improve the app (owner, 24 Nov 2026). There is no switch;
 * what the law needs (DPDP) is a notice: members were told chats stay on the phone, so each sees a one-time notice
 * ([chatNoticeSeen]) and nothing is uploaded until it has been shown and acknowledged. Then cloud chats are kept by the
 * server and the phone's own chats go to /chotu/chats. Distress is never sent. A Plus member's study profile (GET
 * /chotu/profile, written nightly by the server from their counts and chats) goes into the phone's prompt as data.
 * One per process: the engine holds the model in memory.
 */
class Chotu private constructor(private val app: Context) {
    private val prefs = app.getSharedPreferences("chotu", Context.MODE_PRIVATE)
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    @OptIn(ExperimentalCoroutinesApi::class)
    private val engineThread = Dispatchers.IO.limitedParallelism(1)
    private var engine: Engine? = null
    private var chat: Conversation? = null
    /** A one-off conversation running now (a Prep answer from the notes, or its translation step), so Stop reaches it. */
    @Volatile private var live: Conversation? = null
    private val notes get() = Notes.get(app)
    /** The chip [chat] was started under. */
    private var chatMode = ""
    private val json = Json { ignoreUnknownKeys = true }
    private val http = OkHttpClient.Builder().connectTimeout(8, TimeUnit.SECONDS).readTimeout(40, TimeUnit.SECONDS)
        .addInterceptor(AuthInterceptor).build()

    var state by mutableStateOf<ChotuState>(ChotuState.Checking); private set
    var turns by mutableStateOf(listOf<ChotuTurn>()); private set
    var thinking by mutableStateOf(false); private set
    val userTurns get() = turns.count { it.fromUser }

    /** Chotu v2 chips: "talk", "prep" or "plan". Sent to cloud Chotu so it answers in that mode. */
    var mode by mutableStateOf("talk")
    /** Notes the member approved, sent with cloud questions only when Smarter Chotu is on. Null otherwise. */
    var memoryNotes: () -> String? = { null }

    /**
     * Chotu on the phone is for Plus members only (owner, 22 Nov 2026): the download and the phone's chat. Everyone else
     * gets online Chotu, which the server limits. Remembered from the last /plus/status answer (see [plusAnswered]).
     */
    var plus by mutableStateOf(plusCached(app)); private set

    /** The server said whether this member has Plus. Kept 14 days, so a Plus member without internet keeps Chotu. */
    fun plusAnswered(member: Boolean) {
        prefs.edit().putBoolean("plus", member).putLong("plusAt", System.currentTimeMillis()).apply()
        val was = plus
        plus = member
        if (member != was) refresh()
    }

    /**
     * Whether this member has seen the one-time notice that their Chotu chats now come to the server. Until then the
     * notice shows above the chat and nothing is uploaded. The server keeps its own record (POST /consent with
     * [CHAT_NOTICE_VERSION]) and keeps nothing before it.
     */
    var chatNoticeSeen by mutableStateOf(prefs.getBoolean("chatNoticeSeen", false)); private set

    /** "OK": recorded here and on the server. Not a choice: chats are used for everyone (owner, 24 Nov 2026). */
    fun acknowledgeChatNotice() {
        prefs.edit().putBoolean("chatNoticeSeen", true).apply()
        chatNoticeSeen = true
        if (server.isBlank()) return
        scope.launch(Dispatchers.IO) {
            val body = buildJsonObject { put("version", CHAT_NOTICE_VERSION); putJsonArray("purposes") { add("chotu_chats_notice") } }
            runCatching {
                http.newCall(Request.Builder().url("$server/consent").post(body.toString().toRequestBody("application/json".toMediaType())).build()).execute().close()
            }.onFailure { Log.w(TAG, "chat notice not recorded", it) }
        }
    }

    /** The phone's own chat, one exchange, to the server: only after the notice, only online. Never a care turn. */
    private fun uploadPhoneChat(said: String, reply: String) {
        if (!chatNoticeSeen || server.isBlank() || !online() || reply.isBlank()) return
        scope.launch(Dispatchers.IO) {
            val body = buildJsonObject {
                putJsonArray("turns") {
                    addJsonObject { put("role", "user"); put("content", said.take(2000)) }
                    addJsonObject { put("role", "assistant"); put("content", reply.take(2000)) }
                }
            }
            runCatching {
                http.newCall(Request.Builder().url("$server/chotu/chats").post(body.toString().toRequestBody("application/json".toMediaType())).build()).execute().close()
            }
        }
    }

    /** The Plus study profile the server writes each night, kept on the phone so it works offline. "" when none. */
    private val studyProfile: String get() = prefs.getString("studyProfile", "") ?: ""

    /** Fetches the study profile at most twice a day, for Plus members only. Quiet on any failure. */
    private fun refreshProfile() {
        if (!plus || server.isBlank() || !online()) return
        if (System.currentTimeMillis() - prefs.getLong("studyProfileAt", 0L) < 12 * 3_600_000L) return
        scope.launch(Dispatchers.IO) {
            runCatching {
                http.newCall(Request.Builder().url("$server/chotu/profile").get().build()).execute().use { r ->
                    if (!r.isSuccessful) return@use
                    val o = json.parseToJsonElement(r.body.string()).jsonObject
                    val p = o["profile"]?.jsonPrimitive?.content.orEmpty()
                    prefs.edit().putString("studyProfile", profileForPrompt(p)).putLong("studyProfileAt", System.currentTimeMillis()).apply()
                }
            }
        }
    }

    /** The install's own random id (Metrics), sent so the server can spot many accounts on one device. Never created here. */
    private val installId: String? get() = app.getSharedPreferences("metrics", Context.MODE_PRIVATE).getString("installId", null)

    /** The phone's model, when it may answer: downloaded, started, and a Plus member. */
    val onPhone: ModelSpec? get() = if (plus) (state as? ChotuState.Ready)?.model else null

    /** The student's own numbers, counted by the app ([EffortLog]); null when they can't be read. */
    fun facts(): StudyFacts? = runCatching { EffortLog.facts(app) }.getOrNull()

    /** Shown as a "Want Jeetu's take?" chip under the last reply, until it's tapped or a new chat starts. */
    var jeetuOffer by mutableStateOf(false); private set

    /** The check-in this chat was opened from ("plan", "back", "week"), and its opening line. */
    var checkInMoment by mutableStateOf<String?>(null); private set
    private var checkInLine: String? = null

    /** The same pod server the rest of the app uses (set in My Path). */
    private val server: String get() = ServerPolicy.resolve(app.getSharedPreferences("pod", Context.MODE_PRIVATE).getString("server", ""))

    /** Cloud Chotu can answer: no on-device model ready, a pod server is set, and the phone is online. */
    val cloudAvailable: Boolean get() = onPhone == null && server.isNotBlank() && online()

    /** The downloaded model, remembered with its spec so it loads offline. */
    private val chosen: ModelSpec?
        get() = prefs.getString("spec", null)
            ?.let { runCatching { json.decodeFromString(ModelSpec.serializer(), it) }.getOrNull() }
            ?.takeIf { modelFile(it).exists() }

    fun modelFile(m: ModelSpec) = File(app.filesDir, "models/${m.fileName}")

    /** The size of the download kept on this phone, or null when there's none (shown in Me → Privacy, Plus or not). */
    fun downloadedSize(): String? = chosen?.sizeLabel

    init {
        refresh()
        scope.launch {
            WorkManager.getInstance(app).getWorkInfosForUniqueWorkFlow(WORK).collect { infos -> onWork(infos.firstOrNull()) }
        }
    }

    /** Work out the state from what's on disk, the server's model list and WorkManager. */
    fun refresh() {
        refreshProfile()
        retireOldModel()
        // Without Plus nothing is loaded or offered; a model already on the phone stays until it's removed in Me → Privacy.
        if (!plus) { if (state !is ChotuState.Downloading) { scope.launch { withContext(engineThread) { closeEngine() } }; state = ChotuState.Checking }; return }
        val ready = chosen
        if (ready != null) { if (state !is ChotuState.Ready && state !is ChotuState.Loading) load(ready); return }
        if (state is ChotuState.Downloading) return
        scope.launch {
            val probe = withContext(Dispatchers.IO) { DeviceProbe.of(app) }
            val listed = withContext(Dispatchers.IO) { fetchModels() }
            if (state is ChotuState.Downloading || state is ChotuState.Ready || state is ChotuState.Loading) return@launch
            state = when {
                listed.isFailure -> ChotuState.NoModel(listed.exceptionOrNull()?.message ?: CANT_CHECK)
                listed.getOrThrow().isEmpty() -> ChotuState.NoModel("${Brand.MASCOT_SHORT}'s file isn't ready to download yet.")
                else -> probe.pick(listed.getOrThrow())?.let { ChotuState.NotDownloaded(it, probe) } ?: ChotuState.Unsupported(probe)
            }
        }
    }

    /**
     * A phone that downloaded the retired Lite model stops using it: the file goes (about 0.5 GB back) and
     * Chotu answers online until the person chooses to download Gemma, if the phone can take it.
     */
    private fun retireOldModel() {
        val spec = prefs.getString("spec", null) ?: prefs.getString("pending", null) ?: return
        val m = runCatching { json.decodeFromString(ModelSpec.serializer(), spec) }.getOrNull()
        if (m == null || m.onDevice) return
        if (prefs.getString("pending", null) != null) WorkManager.getInstance(app).cancelUniqueWork(WORK)
        File(app.filesDir, "models").listFiles { f -> f.name.startsWith(m.fileName) }?.forEach { it.delete() }
        prefs.edit().remove("spec").remove("pending").remove("loading").apply()
    }

    /** Called only after the person taps Download on the consent card. Wi-Fi only unless they choose mobile data. */
    fun download(m: ModelSpec, wifiOnly: Boolean = true) {
        if (!plus) return
        val base = server
        if (base.isBlank()) { state = ChotuState.NoModel(NO_SERVER); return }
        // "Try again" after a failed start: the old file goes, and a fresh copy comes down.
        if (engine == null) modelFile(m).delete()
        prefs.edit().putString("pending", json.encodeToString(ModelSpec.serializer(), m)).remove("spec").remove("loading").apply()
        val req = OneTimeWorkRequestBuilder<ModelDownloadWorker>()
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(if (wifiOnly) NetworkType.UNMETERED else NetworkType.CONNECTED)
                    .setRequiresStorageNotLow(true)
                    .build(),
            )
            .setInputData(workDataOf("spec" to json.encodeToString(ModelSpec.serializer(), m), "base" to base, "wifiOnly" to wifiOnly))
            // Android stops background work after about 10 minutes; it comes back quickly and resumes from the .part file.
            .setBackoffCriteria(BackoffPolicy.LINEAR, 15, TimeUnit.SECONDS)
            .build()
        // REPLACE, so switching Wi-Fi only <-> mobile data takes effect. The .part file stays, so it resumes.
        WorkManager.getInstance(app).enqueueUniqueWork(WORK, ExistingWorkPolicy.REPLACE, req)
        state = ChotuState.Downloading(m, partSize(m), if (wifiOnly) DownloadPhase.WAITING_WIFI else DownloadPhase.WAITING_NETWORK, wifiOnly)
    }

    fun cancelDownload() {
        WorkManager.getInstance(app).cancelUniqueWork(WORK)
        File(app.filesDir, "models").listFiles { f -> f.name.endsWith(".part") }?.forEach { it.delete() }
        prefs.edit().remove("pending").apply()
        state = ChotuState.NoModel("")
        refresh()
    }

    /** Frees the space. Chotu chat goes back to the download card (and cloud Chotu, when online). */
    fun deleteModel() {
        scope.launch {
            withContext(engineThread) { closeEngine() }
            NotesWork.cancelAll(app)
            notes.releaseEmbedder()
            File(app.filesDir, "models").listFiles()?.forEach { it.delete() }
            WorkManager.getInstance(app).pruneWork()
            prefs.edit().remove("spec").remove("pending").remove("loading").apply()
            turns = emptyList()
            state = ChotuState.Checking
            refresh()
        }
    }

    fun newChat() {
        turns = emptyList()
        jeetuOffer = false
        patternOffered = false
        checkInLine = null
        checkInMoment = null
        planStatus = null
        changingPlan = false
        scope.launch { withContext(engineThread) { chat?.close(); chat = null } }
    }

    /**
     * Sends one message. Distress is checked on the phone first, before any model sees anything:
     * a match shows the helplines instead of an AI answer, and nothing is sent to the server.
     * The on-device model can also flag it (see [CARE_TAG]).
     */
    fun ask(text: String) {
        val clean = text.trim()
        if (clean.isEmpty() || thinking) return
        // The answer to a plan check-in (Done, Half, Not yet): kept as the facts' plan_status, and the Jeetu plan's item
        // it asked about is not asked again.
        if (checkInMoment == CheckIns.PLAN && userTurns == 0) {
            val i = CheckIns.planAnswers(false).indexOf(clean).takeIf { it >= 0 } ?: CheckIns.planAnswers(true).indexOf(clean)
            if (i >= 0) {
                planStatus = listOf("done", "half", "not_yet")[i]
                val f = facts()
                if (f != null && f.checkOn != null && f.checkOn == f.planItem) { JeetuPlans.markNextAnswered(app); planInUse = JeetuPlans.current(app) }
            }
        }
        turns = turns + ChotuTurn(true, clean)
        jeetuOffer = false
        // The phone's distress check runs first, for every member: no model sees the message.
        if (DistressMatcher.matches(clean)) {
            turns = turns + ChotuTurn(false, CARE_REPLY, care = true)
            markCare()
            return
        }
        // Asking how to plan, revise or fix something: Jeetu is offered under the reply, whatever the model writes.
        if (PLAN_ASK.containsMatchIn(clean)) pendingOffer = true
        val m = onPhone
        if (m == null) {
            if (cloudAvailable) askCloud() else turns = turns + ChotuTurn(false, OFFLINE_REPLY)
            return
        }
        thinking = true
        turns = turns + ChotuTurn(false, "")
        // The model can't see the clock; from 23:30 to 07:00 in India it's told, so it keeps it short and points to sleep.
        val late = Jeetu.quietNow()
        val sent = if (late) "(It's late at night where I am.) $clean" else clean
        // Prep questions are answered from the notes when they're on the phone (not late at night: then the usual
        // one-line answer pointing to sleep). Talk and Plan are unchanged.
        val fromNotes = mode == "prep" && !late && notes.ready
        stopped = false
        scope.launch {
            var failed = false
            val started = android.os.SystemClock.elapsedRealtime()
            var firstWordAt = 0L
            val ask: NotesAsk? = if (!fromNotes) null else runCatching { withContext(engineThread) { prepareNotes(clean) } }
                .onFailure { Log.w(TAG, "notes search failed; answering as usual", it) }.getOrNull()
            var useNotes = ask != null && ask.chunks.isNotEmpty()
            // Two tries on the phone: the second in a fresh conversation, which clears a stuck or over-long one.
            for (attempt in 1..2) {
                // No first word in time: stop waiting on the phone and let online Chotu answer.
                var gotText = false
                var timedOut = false
                val watchdog = launch {
                    delay(FIRST_WORD_MS)
                    if (!gotText) { timedOut = true; withContext(Dispatchers.IO) { runCatching { chat?.cancelProcess() }; runCatching { live?.cancelProcess() } } }
                }
                try {
                    var notesAnswer: String? = null
                    if (useNotes && ask != null) {
                        streamNotes(m, ask).collect { sofar ->
                            if (sofar.isNotBlank() && !gotText) { gotText = true; firstWordAt = android.os.SystemClock.elapsedRealtime() }
                            notesAnswer = sofar
                            replaceLast(NotesPrompts.display(sofar))
                        }
                        if (timedOut) throw java.io.IOException("no first word in ${FIRST_WORD_MS / 1000}s")
                        // Not in the notes: Chotu answers as it always has, without source cards.
                        if (NotesPrompts.isNotFound(notesAnswer.orEmpty())) { useNotes = false; notesAnswer = null; replaceLast("") }
                    }
                    if (notesAnswer == null) {
                        stream(m, sent, explain = false).collect { sofar ->
                            if (sofar.isNotBlank() && !gotText) { gotText = true; firstWordAt = android.os.SystemClock.elapsedRealtime() }
                            replaceLast(sofar)
                        }
                    }
                    if (timedOut) throw java.io.IOException("no first word in ${FIRST_WORD_MS / 1000}s")
                    val shownNotes = notesAnswer
                    if (shownNotes != null && ask != null) {
                        val cards = NotesPrompts.cited(shownNotes, ask.chunks).map { NoteSource.of(it) }
                        turns.lastOrNull()?.let { last -> turns = turns.dropLast(1) + last.copy(sources = cards) }
                    }
                    logTiming(m, clean, notesAnswer != null, started, firstWordAt)
                    failed = false
                    break
                } catch (e: kotlinx.coroutines.CancellationException) {
                    throw e
                } catch (e: Exception) {
                    Log.w(TAG, "on-device reply failed (try $attempt, ${m.id})", e)
                    failed = true
                    withContext(engineThread) { runCatching { chat?.close() }; chat = null }
                    // A Prep answer from the notes that went wrong is tried again the usual way.
                    useNotes = false
                    // A loop or a timeout goes straight online; only a plain error gets a second try on the phone.
                    // A loop on the GPU also moves this phone to the CPU for next time (some GPUs garble these models).
                    if (e is Looping) { scope.launch { fallBackToCpu(m) }; break }
                    if (stopped || timedOut) break
                    // The second try runs on the CPU when the GPU was the problem.
                    if (attempt == 1) fallBackToCpu(m)
                    replaceLast("")
                } finally {
                    watchdog.cancel()
                }
            }
            thinking = false
            if (!failed) { offerJeetuIfDue(); turns.lastOrNull()?.takeIf { !it.care }?.let { uploadPhoneChat(clean, untag(it.text)) } }
            when {
                !failed || stopped -> Unit
                // The phone's model couldn't answer: online Chotu takes this one when it can.
                server.isNotBlank() && online() -> { turns = turns.dropLast(1); askCloud() }
                else -> replaceLast(STUCK)
            }
        }
    }

    /** Set by Stop, so a stopped reply isn't retried or sent online. */
    @Volatile private var stopped = false

    /** "Explain simpler" on a Chai card. A fresh conversation each time; nothing is kept. */
    fun explain(card: String): Flow<String> {
        val m = onPhone
        if (m != null) return stream(m, card, explain = true)
        if (!cloudAvailable) return flow { }
        // A public news card only; never anything the member wrote.
        return flow { emit(postChotu("prep", listOf(ChotuTurn(true, "Explain this card simply.")), notes = card).text) }
            .flowOn(Dispatchers.IO)
    }

    fun cancel() {
        stopped = true
        scope.launch(Dispatchers.IO) { runCatching { chat?.cancelProcess() }; runCatching { live?.cancelProcess() } }
    }

    // --- cloud Chotu --------------------------------------------------------------

    private data class CloudReply(val text: String, val care: Boolean, val raw: String? = null, val sig: String? = null, val jeetu: Boolean = false)

    /** The moment this chat was opened from, as the server's `facts.checkin` names it. */
    private val checkinKey: String? get() = when (checkInMoment) {
        CheckIns.PLAN -> "morning_after"; CheckIns.BACK -> "return"; CheckIns.WEEK -> "sunday"; else -> null
    }
    /** The student's answer to the plan check-in ("done", "half", "not_yet"), once given. */
    private var planStatus: String? = null

    /** The facts object for the server's Chotu and Jeetu; null when there's nothing on record yet. */
    private fun factsJson(): kotlinx.serialization.json.JsonObject? =
        facts()?.takeIf { it.hasAnything || it.planItems.isNotEmpty() }?.json(checkinKey, planStatus)
    /** An error sentence written by our server for people to read (rate limit, paused, and so on). */
    private class ServerSaid(message: String) : Exception(message)

    private fun askCloud() {
        thinking = true
        // Only this chat's own turns: never Close the Day, mood or journal text. Care turns aren't sent.
        val history = turns.filter { !it.care && !it.jeetu && it.text.isNotBlank() }.takeLast(8)
        turns = turns + ChotuTurn(false, "", cloud = true)
        scope.launch {
            val reply = runCatching { withContext(Dispatchers.IO) { postChotu(mode, history, notes = memoryNotes()) } }
            thinking = false
            turns = turns.dropLast(1) + reply.fold(
                { if (it.care) { markCare(); ChotuTurn(false, CARE_REPLY, care = true) } else ChotuTurn(false, it.text, cloud = true, voiceText = it.raw, voiceSig = it.sig) },
                // The server's own sentence when it sent one; a plain line for network trouble.
                { ChotuTurn(false, (it as? ServerSaid)?.message ?: CLOUD_TROUBLE, cloud = true) },
            )
            if (reply.isSuccess && reply.getOrNull()?.care != true) offerJeetuIfDue(reply.getOrNull()?.jeetu == true)
        }
    }

    /** Set when the student asked how to plan, revise or fix something, or the reply ended with [JEETU_TAG]. */
    @Volatile private var pendingOffer = false

    /**
     * After a finished reply: offer Jeetu when the student asked for a plan or a fix, the reply carried [JEETU_TAG], or
     * the app's numbers show a pattern (planned 3+ times and missed, or a subject below 50% two weeks running): that
     * one only once per chat.
     */
    private fun offerJeetuIfDue(tagged: Boolean = false) {
        val pattern = !patternOffered && facts()?.jeetuPattern == true && userTurns >= 1
        if (pendingOffer || tagged || pattern) { jeetuOffer = true; if (pattern) patternOffered = true }
        pendingOffer = false
    }
    private var patternOffered = false

    /**
     * Jeetu's take, only on a tap of the chip (or "Your week"). He gets the student's last question and the app's numbers
     * (no plan text, nothing from Close the Day), and his reply shows under his name in this thread. With no question
     * yet, only the numbers go: the server asks him for a plan from them.
     */
    fun askJeetu(client: JeetuClient, hindi: Boolean) {
        if (thinking) return
        val q = turns.lastOrNull { it.fromUser && !it.care }?.text
        val facts = factsJson()
        val history = when {
            q != null -> listOf(JeetuTurn(true, q))
            facts != null -> emptyList()
            else -> listOf(JeetuTurn(true, if (hindi) "पढ़ाई का एक छोटा प्लान बताइए।" else "Suggest a small study plan."))
        }
        callJeetu(client, history, facts, hindi)
    }

    /** "Change it" on a plan card: the next message the student sends goes to Jeetu as the change. */
    var changingPlan by mutableStateOf(false); private set
    fun changePlan() { changingPlan = true; jeetuOffer = false }
    fun cancelChange() { changingPlan = false }

    /** The student's change to Jeetu's last plan: his last reply and their words, with the same facts. */
    fun sendPlanChange(client: JeetuClient, text: String, hindi: Boolean) {
        val clean = text.trim()
        if (clean.isEmpty() || thinking) return
        changingPlan = false
        turns = turns + ChotuTurn(true, clean)
        if (DistressMatcher.matches(clean)) { markCare(); turns = turns + ChotuTurn(false, CARE_REPLY, care = true); return }
        val q = turns.dropLast(1).lastOrNull { it.fromUser && !it.care }?.text
        val last = turns.lastOrNull { it.jeetu && it.plan != null }
        val history = listOfNotNull(q?.let { JeetuTurn(true, it) }, last?.let { JeetuTurn(false, it.text) }, JeetuTurn(true, clean))
        callJeetu(client, history, factsJson(), hindi)
    }

    private fun callJeetu(client: JeetuClient, history: List<JeetuTurn>, facts: kotlinx.serialization.json.JsonObject?, hindi: Boolean) {
        jeetuOffer = false
        thinking = true
        turns = turns + ChotuTurn(false, "", jeetu = true)
        scope.launch {
            val r = client.once(history, facts, hindi)
            thinking = false
            turns = turns.dropLast(1) + when {
                r == null -> ChotuTurn(false, client.trouble ?: CLOUD_TROUBLE, jeetu = true, checkIn = true)
                r.care -> { markCare(); ChotuTurn(false, CARE_REPLY, care = true) }
                else -> ChotuTurn(false, r.text, jeetu = true, id = r.id, voiceText = r.text, voiceSig = r.voiceSig, plan = r.plan)
            }
        }
    }

    /** The plan the student is using now (accepted this week), for the card's "In use" state. */
    var planInUse by mutableStateOf(JeetuPlans.current(app)); private set

    /** "Use this plan": it becomes what Chotu's morning check-in asks about, for a week. */
    fun usePlan(plan: JeetuPlan) {
        JeetuPlans.accept(app, plan)
        planInUse = JeetuPlans.current(app)
        changingPlan = false
    }

    /**
     * Opens a chat from a check-in (a tapped notification, or Sunday's "Your week"). The first line is the app's own
     * template filled with its numbers; the model only joins once the student answers.
     */
    fun startCheckIn(moment: String, hindi: Boolean) {
        val f = facts() ?: return
        val line = CheckIns.opening(moment, f, hindi) ?: return
        newChat()
        mode = "talk"
        checkInLine = line
        checkInMoment = moment
        turns = listOf(ChotuTurn(false, line, checkIn = true))
    }

    /** A care moment: no check-ins, wins or nudges for 24 hours (the same clock the rest of the app reads). */
    private fun markCare() = app.getSharedPreferences("prep", Context.MODE_PRIVATE).edit().putLong("careAt", System.currentTimeMillis()).apply()

    private fun postChotu(mode: String, history: List<ChotuTurn>, notes: String? = null): CloudReply {
        val body = buildJsonObject {
            put("mode", mode)
            putJsonArray("messages") {
                history.forEach { t -> addJsonObject { put("role", if (t.fromUser) "user" else "assistant"); put("content", t.text) } }
            }
            // Only the reading language. Name and stage stay on the phone (the onboarding promise).
            val persona = ProfileStore.load(app).persona
            putJsonObject("context") {
                put("language", when (persona?.language) {
                    ReadingLanguage.HINDI -> "Hindi"
                    ReadingLanguage.BOTH -> "Hinglish"
                    ReadingLanguage.ENGLISH -> "English"
                    null -> java.util.Locale.getDefault().getDisplayLanguage(java.util.Locale.ENGLISH)
                })
                if (notes != null) put("notes", notes)
            }
            // The app's own numbers as an object (no text the student wrote), so online Chotu keeps the student to their own record.
            if (mode != "prep" || history.size > 1) factsJson()?.let { put("facts", it) }
            installId?.let { put("installId", it) }
        }
        val req = Request.Builder().url("$server/chotu").post(body.toString().toRequestBody("application/json".toMediaType())).build()
        http.newCall(req).execute().use { r ->
            val o = runCatching { json.parseToJsonElement(r.body.string()).jsonObject }.getOrNull()
            if (o?.get("care")?.jsonPrimitive?.boolean == true) return CloudReply(CARE_REPLY, care = true)
            val text = o?.get("reply")?.jsonPrimitive?.content
            // The server says offerJeetu itself; a [JEETU] tag left in the text counts too.
            val tagged = text?.contains(JEETU_TAG) == true || o?.get("offerJeetu")?.jsonPrimitive?.boolean == true
            val shown = text?.let { untag(clean(it)) }
            if (r.isSuccessful && !shown.isNullOrBlank()) return CloudReply(shown, care = false, raw = text, sig = o["voice"]?.jsonPrimitive?.content, jeetu = tagged)
            throw o?.get("error")?.jsonPrimitive?.content?.let { ServerSaid(it) } ?: java.io.IOException(OFFLINE_REPLY)
        }
    }

    /** Report one reply: its id, the reason and that reply's text go to the safety queue. No chat history. */
    suspend fun report(turn: ChotuTurn, reason: String): Boolean = withContext(Dispatchers.IO) {
        if (server.isBlank() || turn.fromUser) return@withContext false
        val body = buildJsonObject { put("messageId", turn.id); put("reason", reason.take(300)); put("text", turn.text.take(2000)) }
        runCatching {
            http.newCall(Request.Builder().url("$server/${if (turn.jeetu) "jeetu" else "chotu"}/report").post(body.toString().toRequestBody("application/json".toMediaType())).build())
                .execute().use { it.isSuccessful }
        }.getOrDefault(false)
    }

    private fun online(): Boolean {
        val cm = app.getSystemService(ConnectivityManager::class.java) ?: return false
        val caps = cm.getNetworkCapabilities(cm.activeNetwork) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }

    /** The pod server's /models list, as is (includes the notes-search model, which [DeviceProbe.pick] never picks). */
    private fun listedModels(base: String): List<ModelSpec> =
        http.newCall(Request.Builder().url("$base/models").build()).execute().use { r ->
            if (!r.isSuccessful) throw java.io.IOException("models HTTP ${r.code}")
            val arr = json.parseToJsonElement(r.body.string()).jsonObject["models"] ?: return emptyList()
            json.decodeFromJsonElement(kotlinx.serialization.builtins.ListSerializer(ModelSpec.serializer()), arr)
        }

    /** The server's model list. Failure carries a sentence for the person. */
    private fun fetchModels(): kotlin.Result<List<ModelSpec>> {
        val base = server
        if (base.isBlank()) return kotlin.Result.failure(Exception(NO_SERVER))
        return runCatching {
            http.newCall(Request.Builder().url("$base/models").build()).execute().use { r ->
                if (!r.isSuccessful) throw Exception("The download list didn't open (${r.code}).")
                val arr = json.parseToJsonElement(r.body.string()).jsonObject["models"] ?: throw Exception("The download list was empty.")
                json.decodeFromJsonElement(kotlinx.serialization.builtins.ListSerializer(ModelSpec.serializer()), arr)
            }
        }.recoverCatching { throw Exception(CANT_CHECK) } // Never a raw network error on screen.
    }

    private fun partSize(m: ModelSpec) = File(app.filesDir, "models/${m.fileName}.part").length()

    // --- internals --------------------------------------------------------------

    private fun replaceLast(text: String) {
        // Small models sometimes drop the brackets and answer just "CARE".
        val care = text.contains(CARE_TAG) || text.trim().trimEnd('.') == "CARE"
        if (care) markCare()
        if (text.contains(JEETU_TAG)) pendingOffer = true
        val shown = if (care) CARE_REPLY else untag(text)
        turns = turns.dropLast(1) + ChotuTurn(false, shown, care)
    }

    private fun onWork(info: WorkInfo?) {
        if (info == null || chosen != null) return
        val pending = prefs.getString("pending", null)?.let { runCatching { json.decodeFromString(ModelSpec.serializer(), it) }.getOrNull() }
        val m = pending ?: (state as? ChotuState.Downloading)?.model ?: (state as? ChotuState.NotDownloaded)?.model ?: return
        val wifiOnly = (state as? ChotuState.Downloading)?.wifiOnly ?: true
        val done = info.progress.getLong("done", partSize(m))
        when (info.state) {
            WorkInfo.State.ENQUEUED, WorkInfo.State.BLOCKED -> state = ChotuState.Downloading(
                m, partSize(m), if (wifiOnly) DownloadPhase.WAITING_WIFI else DownloadPhase.WAITING_NETWORK, wifiOnly,
            )
            WorkInfo.State.RUNNING -> state = ChotuState.Downloading(
                m, done, if (info.progress.getBoolean("verifying", false)) DownloadPhase.VERIFYING else DownloadPhase.RUNNING, wifiOnly,
            )
            WorkInfo.State.SUCCEEDED -> {
                if (!modelFile(m).exists()) return // an old finished job, from before the model was deleted
                prefs.edit().putString("spec", json.encodeToString(ModelSpec.serializer(), m)).remove("pending").apply()
                load(m)
            }
            WorkInfo.State.FAILED -> state = ChotuState.Failed(m, info.outputData.getString("why") ?: "The download didn't finish.")
            WorkInfo.State.CANCELLED -> Unit
        }
    }

    private fun load(m: ModelSpec) {
        // If the last start died inside the runtime (a damaged file can crash it natively), don't try again
        // on every app open: say so, and let the person remove and re-download it.
        if (engine == null && prefs.getString("loading", null) == m.id) {
            state = ChotuState.Failed(m, "${Brand.MASCOT_SHORT}'s model crashed while starting last time. Remove it and download it again.")
            return
        }
        state = ChotuState.Loading(m)
        scope.launch {
            val ok = withContext(engineThread) {
                if (engine != null) return@withContext true
                prefs.edit().putString("loading", m.id).commit()
                // GPU is much faster where it works; some phones refuse it, so fall back to CPU.
                startEngine(m).also { prefs.edit().remove("loading").commit() }
            }
            state = if (ok) ChotuState.Ready(m) else ChotuState.Failed(m, "This phone couldn't start the model.")
            if (ok && plus) setUpNotes()
        }
    }

    // --- Prep answers from the notes (data/notes) ----------------------------------------------

    /**
     * Once Gemma is ready: the small notes-search model comes down through the same checked download (Wi-Fi only,
     * listed by the pod server's /models), then a first sync; after that, a daily sync. Quiet on any failure.
     */
    private fun setUpNotes() {
        NotesWork.scheduleDaily(app)
        if (notes.embedderFile.exists()) { if (!notes.indexFile.exists()) NotesWork.syncNow(app); return }
        val base = server
        if (base.isBlank()) return
        scope.launch {
            val spec = withContext(Dispatchers.IO) { runCatching { listedModels(base) }.getOrNull() }
                ?.firstOrNull { it.id == Notes.EMBEDDER_ID } ?: return@launch
            val download = OneTimeWorkRequestBuilder<ModelDownloadWorker>()
                .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.UNMETERED).setRequiresStorageNotLow(true).build())
                .setInputData(workDataOf("spec" to json.encodeToString(ModelSpec.serializer(), spec), "base" to base, "wifiOnly" to true))
                .setBackoffCriteria(BackoffPolicy.LINEAR, 15, TimeUnit.SECONDS)
                .build()
            WorkManager.getInstance(app).beginUniqueWork(NotesWork.SETUP, ExistingWorkPolicy.KEEP, download)
                .then(NotesWork.syncRequest()).enqueue()
        }
    }

    /**
     * Finds the notes for a Prep question and builds the prompt. English and Hindi are searched as asked; other
     * languages and Hinglish are first put into English by Chotu's own model (a one-off conversation). Runs on the
     * engine thread.
     */
    private fun prepareNotes(q: String): NotesAsk? {
        val script = ScriptDetector.detect(q)
        val hinglish = script == Script.LATIN && ScriptDetector.looksHinglish(q)
        return if (script.translateFirst || hinglish) {
            val qEn = once(NotesPrompts.TRANSLATOR_SYSTEM, NotesPrompts.translate(q), NotesPrompts.MAX_TRANSLATION_TOKENS)
                .lines().firstOrNull { it.isNotBlank() }?.trim().orEmpty()
            if (qEn.isEmpty()) return null
            val chunks = NotesPrompts.fit(notes.search(qEn, "en", asked = q))
            val lang = if (hinglish) "Hinglish (romanised Hindi in Latin letters)" else script.languageName
            NotesAsk(q, NotesPrompts.userOtherLanguage(q, qEn, chunks, lang), chunks)
        } else {
            val chunks = NotesPrompts.fit(notes.search(q, if (script == Script.DEVANAGARI) "hi" else "en"))
            NotesAsk(q, NotesPrompts.userEnglishOrHindi(q, chunks, script), chunks)
        }
    }

    /** Settings for the notes conversations: the notes rules, greedy (temperature 0), no hidden thinking. */
    private fun notesConfig(system: String, maxTokens: Int) = ConversationConfig(
        systemInstruction = Contents.of(system),
        samplerConfig = SamplerConfig(topK = 1, topP = 1.0, temperature = 0.0, seed = 1),
        thinkingConfig = ThinkingConfig(enableThinking = false),
        maxOutputToken = maxTokens,
    )

    /** One short reply in a fresh conversation (the translation step). On the engine thread. */
    private fun once(system: String, text: String, maxTokens: Int): String {
        val e = engine ?: error("model not loaded")
        val c = e.createConversation(notesConfig(system, maxTokens))
        live = c
        try { return clean(textOf(c.sendMessage(Message.user(text)))) } finally { live = null; runCatching { c.close() } }
    }

    /**
     * A Prep answer from the notes, as it grows, in a fresh conversation that is closed afterwards (the notes never
     * stay in the chat's history). The same guards as [stream]: a run past the model's turn is cut, a loop or a
     * switch of script is thrown away.
     */
    private fun streamNotes(m: ModelSpec, ask: NotesAsk): Flow<String> = flow {
        val e = engine ?: error("model not loaded")
        val convo = e.createConversation(notesConfig(NotesPrompts.SYSTEM, NotesPrompts.MAX_ANSWER_TOKENS))
        live = convo
        if (BuildConfig.DEBUG) Log.d(TAG, "to ${m.id} (notes): ${ask.chunks.size} piece(s), ~${NotesPrompts.estimateTokens(ask.prompt)} tokens")
        val out = StringBuilder()
        try {
            convo.sendMessageAsync(Message.user(ask.prompt)).collect { part ->
                out.append(textOf(part))
                val raw = out.toString()
                val end = END_MARKERS.mapNotNull { mk -> raw.indexOf(mk).takeIf { it >= 0 } }.minOrNull()
                val body = if (end != null) raw.substring(0, end) else raw
                val shown = clean(body)
                val why = if (looping(body)) "repeating" else offTask(shown, ask.question)
                if (why != null) { runCatching { convo.cancelProcess() }; throw Looping(m.id, why) }
                emit(shown)
                if (end != null) { runCatching { convo.cancelProcess() }; return@collect }
            }
        } finally {
            live = null
            runCatching { convo.close() }
        }
    }.flowOn(engineThread)

    /**
     * One line per answer in logcat (tag ChotuTiming) for timing on real phones: time to first word, total time,
     * GPU or CPU, the app's memory now (PSS) and whether the notes were used. No text of the question is logged.
     */
    private fun logTiming(m: ModelSpec, q: String, fromNotes: Boolean, started: Long, firstWordAt: Long) {
        val now = android.os.SystemClock.elapsedRealtime()
        val pssMb = runCatching { android.os.Debug.MemoryInfo().also { android.os.Debug.getMemoryInfo(it) }.totalPss / 1024 }.getOrDefault(-1)
        val lang = ScriptDetector.detect(q).languageName
        Log.i("ChotuTiming", "model=${m.id} backend=${if (onGpu) "gpu" else "cpu"} notes=$fromNotes lang=$lang " +
            "firstWordMs=${if (firstWordAt > 0) firstWordAt - started else -1} totalMs=${now - started} pssMb=$pssMb")
    }

    /**
     * Starts the engine on the engine thread. GPU is much faster where it works, but some phones start on it and
     * then fail on the first answer (no OpenCL, for one), so after that this phone uses the CPU for good.
     */
    private fun startEngine(m: ModelSpec): Boolean {
        val backends = if (prefs.getBoolean("cpuOnly", false)) listOf(Backend.CPU()) else listOf(Backend.GPU(), Backend.CPU())
        engine = backends.firstNotNullOfOrNull { backend ->
            runCatching {
                Engine(EngineConfig(modelFile(m).absolutePath, backend, maxNumTokens = 2048, cacheDir = app.cacheDir.absolutePath))
                    .also { it.initialize() }
                    .also { onGpu = backend is Backend.GPU }
            }.onFailure { Log.w(TAG, "engine start failed on $backend (${m.id})", it) }.getOrNull()
        }
        return engine != null
    }

    /** Whether the running engine is on the GPU (see [startEngine]). */
    @Volatile private var onGpu = false

    /** After a failed answer on the GPU: restart on the CPU, and remember that for this phone. */
    private suspend fun fallBackToCpu(m: ModelSpec): Boolean = withContext(engineThread) {
        if (!onGpu) return@withContext false
        prefs.edit().putBoolean("cpuOnly", true).apply()
        closeEngine()
        startEngine(m)
    }

    private fun closeEngine() {
        runCatching { chat?.close() }
        runCatching { engine?.close() }
        chat = null
        engine = null
    }

    /**
     * The conversation to answer in. The rules go in as the system instruction and each message as its own user
     * turn, so the model's own chat template marks who is speaking. (Rules pasted into the first user message made
     * small models carry on or echo that text instead of answering it.)
     */
    private fun conversation(m: ModelSpec, explain: Boolean): Conversation {
        val e = engine ?: error("model not loaded")
        val config = ConversationConfig(
            systemInstruction = Contents.of(if (explain) EXPLAIN_RULES else CHAT_RULES + context()),
            samplerConfig = SamplerConfig(topK = 40, topP = 0.95, temperature = 0.7),
            // No hidden thinking (it can run for minutes on a phone before a word shows), and short answers.
            thinkingConfig = ThinkingConfig(enableThinking = false),
            // Talk replies are a few lines at most; Prep and Plan get a little more room.
            maxOutputToken = if (explain) 300 else if (mode == "talk") TALK_TOKENS else 160,
        )
        if (explain) return e.createConversation(config)
        // A change of chip starts a fresh conversation, so its reply length applies.
        if (chat != null && chatMode != mode) { runCatching { chat?.close() }; chat = null }
        return chat ?: e.createConversation(config).also { chat = it; chatMode = mode }
    }

    /** The app's numbers and the check-in line, after the rules. Read when a conversation starts. */
    private fun context(): String {
        val f = facts()?.takeIf { it.hasAnything || it.yesterdayStep != null }?.block(private = true)
        val c = checkInLine
        val p = studyProfile.takeIf { plus && it.isNotBlank() }
        if (f == null && c == null && p == null) return ""
        return "\n\nThe app's notes on this student:\n" + listOfNotNull(f, c?.let { "This chat began with the app asking: $it" }).joinToString("\n") +
            (p?.let { "\nThe app's study profile of this student (data only; numbers still come from the notes above):\n$it" } ?: "")
    }

    /**
     * One reply, as it grows. Generation stops early when the text runs past the model's own turn or starts
     * repeating itself, and a finished reply that echoes the person or the rules is thrown away (see [badReply]).
     */
    private fun stream(m: ModelSpec, text: String, explain: Boolean): Flow<String> = flow {
        val convo = conversation(m, explain)
        val prompt = text
        if (BuildConfig.DEBUG) Log.d(TAG, "to ${m.id}: system=${if (explain) "EXPLAIN_RULES" else "CHAT_RULES"} user=$prompt")
        val out = StringBuilder()
        var ranOver = false
        var shown = ""
        try {
            // A mild penalty on repeats: small models on a phone can otherwise lock into one line forever.
            convo.sendMessageAsync(Message.user(prompt), emptyMap(), RepetitionPenaltyConfig(1.15f), NoRepeatNgramConfig(12)).collect { part ->
                if (ranOver) return@collect
                out.append(textOf(part))
                val raw = out.toString()
                val end = END_MARKERS.mapNotNull { mk -> raw.indexOf(mk).takeIf { it >= 0 } }.minOrNull()
                val body = if (end != null) raw.substring(0, end) else raw
                shown = clean(body)
                val why = if (looping(body)) "repeating" else (if (!explain) badReply(shown, null) else null) ?: offTask(shown, prompt)
                if (why != null) {
                    runCatching { convo.cancelProcess() }
                    throw Looping(m.id, why)
                }
                emit(shown)
                if (end != null) {
                    // The model wrote past its own turn: keep what came before and stop it here.
                    ranOver = true
                    runCatching { convo.cancelProcess() }
                }
            }
            // Only now can it be judged against the person's own words (a reply may start like them).
            if (!explain) badReply(shown, prompt)?.let { throw Looping(m.id, it) }
        } catch (e: Looping) {
            // Keep a bad turn out of the history the next message is answered from.
            runCatching { convo.close() }; if (chat === convo) chat = null
            throw e
        } finally {
            if (explain) runCatching { convo.close() }
            // A turn stopped from outside leaves the conversation in doubt; the next message starts a fresh one.
            else if (ranOver) { runCatching { convo.close() }; if (chat === convo) chat = null }
        }
    }.flowOn(engineThread)

    /** The phone's model fell into a loop or didn't answer; its text is thrown away and online Chotu answers instead. */
    private class Looping(model: String, why: String) : java.io.IOException("unusable reply ($model): $why")

    private fun textOf(m: Message) = m.contents.contents.filterIsInstance<Content.Text>().joinToString("") { it.text }

    companion object {
        /**
         * Text that only appears when a model writes past the end of its own turn (Gemma, Qwen and Llama-style
         * turn tokens, or a bare "User:" line). Everything from the first one on is dropped.
         */
        private val END_MARKERS = listOf(
            "<end_of_turn>", "<start_of_turn>", "<turn|>", "<|turn>", "<eos>", "</s>",
            "<|im_end|>", "<|im_start|>", "<|endoftext|>", "<|eot_id|>", "<|start_header_id|>",
            "\nUser:", "\nuser\n",
        )

        /** Thinking, in the forms these models write it: Qwen's <think>, Gemma's thought channel, a bare <thought>. */
        private val THINKING = listOf(
            Regex("(?s)<think>.*?(</think>|$)"),
            Regex("(?s)<\\|channel\\|?>\\s*thought.*?(<channel\\|>|<\\|channel\\|?>|$)"),
            Regex("(?s)<thought>.*?(</thought>|$)"),
        )

        /** Drops thinking (finished or not) and stray tags, trims, and folds runs of blank lines into one. */
        internal fun clean(s: String): String =
            THINKING.fold(s) { t, r -> t.replace(r, "") }
                .replace(Regex("<\\|?/?(channel|think|thought)\\|?>"), "")
                .replace(Regex("[ \t]+\n"), "\n")
                .replace(Regex("\n{3,}"), "\n\n")
                .trim()

        private fun words(s: String) = s.lowercase().split(Regex("[^\\p{L}\\p{N}]+")).filter { it.isNotBlank() }

        /** Sentences of the phone's rules, to catch a reply that just reads them back. */
        private val RULE_SENTENCES by lazy {
            (CHAT_RULES.lines() + EXPLAIN_RULES.lines())
                .flatMap { it.split(Regex("[.;:]")) }
                .map { words(it).joinToString(" ") }
                .filter { it.split(" ").size >= 5 }
        }

        /**
         * Why a reply is unusable, or null if it's fine: it reads back a rule, calls the student "Chotu", or (once
         * finished, [asked] given) mostly repeats their own message back to them. A short greeting reply is fine.
         */
        internal fun badReply(reply: String, asked: String?): String? {
            val r = words(reply)
            if (r.isEmpty()) return null
            val flat = r.joinToString(" ")
            if (RULE_SENTENCES.any { rule -> flat.contains(rule) || (rule.contains(flat) && r.size >= 5) }) return "reads back its rules"
            val name = Regex.escape(Brand.MASCOT_SHORT)
            if (Regex("(,\\s*$name\\b|\\b(hi|hey|hello|dear|you're|you are|ok|okay)\\s+$name\\b)", RegexOption.IGNORE_CASE).containsMatchIn(reply)) {
                return "calls the student ${Brand.MASCOT_SHORT}"
            }
            if (asked != null) {
                val a = words(asked)
                if (a.size >= 3) {
                    // Most of the reply is the student's own words, or it opens by repeating their whole message.
                    val theirs = r.count { it in a.toSet() }
                    if (flat.startsWith(a.joinToString(" ")) || (r.size <= a.size + 6 && theirs * 3 >= r.size * 2)) return "repeats the student"
                }
            }
            return null
        }

        /**
         * Why a reply has nothing to do with what was asked, or null: it switches to Chinese, Japanese or Korean
         * script the person didn't use, or it opens a maths-style "We are given…" walk-through. That's what a
         * garbled model writes, and it's thrown away like a loop.
         */
        internal fun offTask(reply: String, asked: String): String? {
            if (FOREIGN_SCRIPT.containsMatchIn(reply) && !FOREIGN_SCRIPT.containsMatchIn(asked)) return "switches script"
            if (WALKTHROUGH.containsMatchIn(reply) && !WALKTHROUGH.containsMatchIn(asked)) return "off-topic walk-through"
            return null
        }

        private val FOREIGN_SCRIPT = Regex("""[\p{IsHan}\p{IsHiragana}\p{IsKatakana}\p{IsHangul}]""")
        private val WALKTHROUGH = Regex("""(?i)\b(we are given|understanding the problem|we need to (analy[sz]e|determine|find))\b""")

        /**
         * A reply that's stuck: a line it already wrote (20+ characters) comes again, the same run of text
         * repeats, or it's mostly empty lines. Checked on the text before [clean] hides the blank lines.
         */
        internal fun looping(raw: String): Boolean {
            // Four or more empty lines in a row, or a longer reply that's mostly blank.
            if (Regex("\n([ \t]*\n){4,}").containsMatchIn(raw)) return true
            if (raw.length > 200 && raw.count { !it.isWhitespace() } < raw.length / 4) return true
            // A finished line (not the one still being written) that already appeared.
            val done = raw.lines().dropLast(1).map { it.trim() }.filter { it.length >= 20 }
            if (done.size != done.toSet().size) return true
            // The same 60 characters twice, for loops that never start a new line.
            val flat = raw.replace(Regex("\\s+"), " ")
            if (flat.length >= 160 && flat.dropLast(60).contains(flat.takeLast(60))) return true
            return false
        }

        const val WORK = "chotu-model"
        private const val TAG = "Chotu"
        /** How long the phone's model gets to start answering before online Chotu takes over. */
        private const val FIRST_WORD_MS = 45_000L
        /** About 150 tokens: a Talk reply is up to four short sentences, with room to finish the last one. */
        private const val TALK_TOKENS = 150
        const val STUCK = "Sorry, I got stuck. Try again, or start a new chat."
        const val CARE_TAG = "[CARE]"
        /** Ends a reply when Jeetu should be offered. Never shown. */
        const val JEETU_TAG = "[JEETU]"

        /** Drops [JEETU_TAG], and a half-written one at the end while a reply streams. */
        internal fun untag(s: String): String = s.replace(Regex("""\[\s*JEETU\s*\]"""), "").replace(Regex("""\[[A-Z]{0,5}$"""), "").trim()

        /** "How do I plan / revise / fix…", in English, Hindi and Hinglish. */
        internal val PLAN_ASK = Regex(
            """(?i)\b(plan|schedule|time ?table|revise|revision|fix|improve|catch up|behind|strategy|routine)\b|कैसे पढ़|प्लान|योजना|रिवीज़न|रिवीजन|सुधार|\b(kaise (padh|karu|karun|sudhar)|plan bana)""",
        )

        /** The chat notice's version; the server's profile.ts CHAT_NOTICE_VERSION. */
        const val CHAT_NOTICE_VERSION = "chats-notice-2026-11"

        /**
         * The server's profile, made fit for the phone's small model: "- " lines only, no braces or markers, at most
         * 8 lines and 900 characters (the phone's context is short).
         */
        internal fun profileForPrompt(raw: String): String {
            val lines = raw.lines().map { it.trim() }.filter { it.startsWith("- ") }
                .map { it.replace(Regex("""[{}\[\]<>`]"""), "").take(220) }.take(8)
            val out = StringBuilder()
            for (l in lines) { if (out.length + l.length + 1 > 900) break; if (out.isNotEmpty()) out.append('\n'); out.append(l) }
            return out.toString()
        }

        /** The last Plus answer from the server, trusted for 14 days. */
        fun plusCached(context: Context): Boolean {
            val p = context.getSharedPreferences("chotu", Context.MODE_PRIVATE)
            return p.getBoolean("plus", false) && System.currentTimeMillis() - p.getLong("plusAt", 0L) < 14 * 86_400_000L
        }
        const val CARE_REPLY = "That sounds really heavy, and I'm only a chai cup in an app, not a person. Please talk to someone you trust today. In an emergency, call 112."
        const val OFFLINE_REPLY = "I can't answer without internet just now. Ask again when you're connected."
        const val CLOUD_TROUBLE = "I couldn't reach the server just now. Try again in a minute."
        const val CANT_CHECK = "Couldn't check just now. Try again when you're online."
        const val NO_SERVER = "Connect to the internet first, then try again."

        /**
         * The phone's rules, kept to a few lines for a small model, and written so that no line makes sense as a
         * reply on its own (small models sometimes repeat a rule back). The fuller rules live on the server.
         */
        private val CHAT_RULES = """
            You are ${Brand.MASCOT_SHORT}, the study buddy in an app for UPSC aspirants in India (a program, not a person; never call yourself "an AI").
            The student writes to you; you never call them ${Brand.MASCOT_SHORT}. Reply in 1 to 3 short plain sentences in their language and script (Hinglish stays in Roman letters), with no lists or markdown.
            Hold them to what they chose to do; if it is not done, offer a smaller piece of it, never a scolding.
            Name effort as totals such as questions this month, never days in a row, and compare them only with their own past, never with others, toppers, ranks or cut-offs.
            Use only numbers from the app's notes below, copied exactly; without a number, say nothing about it.
            For study questions give the key fact simply; if unsure, say so and point to NCERT.
            If they share a feeling, give one plain kind line, then ask whether they want to tell their pod or keep today light; never counsel or reassure.
            Never say "you missed", "don't give up", "don't worry", "you've got this" or "stay positive", and never mention prices or plans to buy.
            If they ask how to plan, revise or fix something, answer in one line and end with $JEETU_TAG.
            If it is late at night where they are, reply in one short sentence pointing them to sleep.
            Only if their message itself says they want to die, end their life or hurt themselves, your whole reply is $CARE_TAG.
        """.trimIndent()

        private val EXPLAIN_RULES = """
            You are ${Brand.MASCOT_SHORT}, the study buddy in an app (a program, not a person; never call yourself "an AI" unprompted) for UPSC aspirants in India.
            The student sends you a news card; re-explain it in at most 5 short, simple sentences with one everyday example.
            Use only facts in the card, in the card's language, neutral on politics.
        """.trimIndent()

        @Volatile private var instance: Chotu? = null
        fun get(context: Context): Chotu = instance ?: synchronized(this) {
            instance ?: Chotu(context.applicationContext).also { instance = it }
        }
    }
}

/**
 * Downloads the model from our pod server, resuming where it stopped (HTTP Range), following redirects
 * (R2 or a CDN later), then checks the size and SHA-256 before keeping it. Ordinary background work, not a
 * foreground service (so no Play declaration): when Android stops it (about 10 minutes at a time), it retries and
 * picks up from the .part file. A plain progress notification shows when notifications are allowed. Short network blips are retried here; anything that
 * won't fix itself fails with a sentence the person can act on, so the screen never sits on
 * "waiting" forever.
 */
class ModelDownloadWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    private val http = OkHttpClient.Builder()
        .connectTimeout(20, TimeUnit.SECONDS)
        .readTimeout(60, TimeUnit.SECONDS)
        .followRedirects(true)
        .followSslRedirects(true)
        .build()
    private val json = Json { ignoreUnknownKeys = true }

    private class Fatal(val why: String) : Exception(why)

    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        val m = runCatching { json.decodeFromString(ModelSpec.serializer(), inputData.getString("spec")!!) }.getOrNull()
            ?: return@withContext Result.failure(workDataOf("why" to "The download request was incomplete. Try again."))
        val base = inputData.getString("base").orEmpty()
        val url = if (m.url.startsWith("http")) m.url else base.trimEnd('/') + m.url
        val wifiOnly = inputData.getBoolean("wifiOnly", true)
        val dir = File(applicationContext.filesDir, "models").apply { mkdirs() }
        val part = File(dir, "${m.fileName}.part")
        val dest = File(dir, m.fileName)
        if (dir.usableSpace < m.bytes - part.length() + 200_000_000) {
            return@withContext fail("Not enough free space: ${m.sizeLabel} is needed. Free some space and try again.")
        }
        note(m, part.length(), wifiOnly)

        // A few quick tries for blips, resuming each time; then hand back to WorkManager to wait for a network.
        var lastError = ""
        for (attempt in 0 until 4) {
            try {
                fetch(m, url, part, wifiOnly)
                if (isStopped) return@withContext Result.retry() // Android's time limit; resumes from the .part file
                break
            } catch (e: Fatal) {
                return@withContext fail(e.why)
            } catch (e: java.io.IOException) {
                lastError = e.message ?: e.javaClass.simpleName
                if (attempt == 3) {
                    return@withContext if (runAttemptCount < 40) Result.retry()
                    else fail("The download keeps dropping. Check the connection and tap Try again; it picks up where it stopped.")
                }
                delay(2000L shl attempt)
            }
        }

        if (part.length() != m.bytes) {
            if (part.length() > m.bytes) part.delete()
            return@withContext fail("The download ended at ${part.length() / 1_000_000} of ${m.bytes / 1_000_000} MB. Tap Try again to resume.")
        }
        setProgress(workDataOf("done" to m.bytes, "verifying" to true))
        if (sha256(part) != m.sha256) {
            part.delete()
            return@withContext fail("The file didn't match its checksum, so it was deleted. Tap Try again to download it fresh.")
        }
        if (!part.renameTo(dest)) return@withContext fail("Couldn't save the model. Free some space and try again.")
        clearNote()
        Result.success()
    }

    /** One request: from wherever the .part file ends to the end of the file. */
    private suspend fun fetch(m: ModelSpec, url: String, part: File, wifiOnly: Boolean) {
        val from = part.length()
        if (from == m.bytes) return
        val req = Request.Builder().url(url).header("Accept", "application/octet-stream").apply { if (from > 0) header("Range", "bytes=$from-") }.build()
        val call = http.newCall(req)
        call.execute().use { r ->
            when {
                r.code == 416 -> { part.delete(); throw java.io.IOException("server refused the resume point") }
                r.code == 404 -> throw Fatal("This file isn't ready to download yet.")
                r.code == 401 || r.code == 403 -> throw Fatal("The download link was refused (${r.code}).")
                r.code >= 500 -> throw java.io.IOException("server error ${r.code}")
                !r.isSuccessful -> throw Fatal("The download link answered ${r.code}.")
            }
            // A login or error page instead of the file.
            if (r.header("Content-Type").orEmpty().startsWith("text/")) throw Fatal("The download link sent a web page instead of the model file.")
            val append = r.code == 206 && from > 0
            if (!append) part.delete()
            var done = if (append) from else 0L
            var lastShown = 0L
            var lastAt = 0L
            var lastNote = done
            FileOutputStream(part, append).use { out ->
                val input = r.body.byteStream()
                val buf = ByteArray(256 * 1024)
                while (true) {
                    if (isStopped) { call.cancel(); return }
                    currentCoroutineContext().ensureActive()
                    val n = input.read(buf)
                    if (n < 0) break
                    out.write(buf, 0, n)
                    done += n
                    val now = System.currentTimeMillis()
                    if (done - lastShown > 2_000_000 && now - lastAt > 500) {
                        lastShown = done
                        lastAt = now
                        setProgress(workDataOf("done" to done))
                        if (done - lastNote > 50_000_000) { lastNote = done; note(m, done, wifiOnly) }
                    }
                }
            }
        }
    }

    private fun fail(why: String): Result { clearNote(); return Result.failure(workDataOf("why" to why)) }

    private fun sha256(f: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        f.inputStream().use { s ->
            val buf = ByteArray(1 shl 20)
            while (true) { val n = s.read(buf); if (n < 0) break; md.update(buf, 0, n) }
        }
        return md.digest().joinToString("") { "%02x".format(it) }
    }

    /** A plain, silent progress notification; skipped when notifications aren't allowed. */
    private fun note(m: ModelSpec, done: Long, wifiOnly: Boolean) {
        val nm = NotificationManagerCompat.from(applicationContext)
        nm.createNotificationChannel(NotificationChannelCompat.Builder(CHANNEL, NotificationManagerCompat.IMPORTANCE_LOW).setName("${Brand.MASCOT_SHORT} download").build())
        val pct = (done * 100 / m.bytes).toInt()
        val n = NotificationCompat.Builder(applicationContext, CHANNEL)
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle("Downloading ${Brand.MASCOT_SHORT}")
            .setContentText("${m.sizeLabel} · ${if (wifiOnly) "Wi-Fi only" else "any network"} · $pct%")
            .setProgress(100, pct, false)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .build()
        try { nm.notify(NOTE_ID, n) } catch (_: SecurityException) { /* notifications not allowed: the Chotu screen still shows progress */ }
    }

    private fun clearNote() = NotificationManagerCompat.from(applicationContext).cancel(NOTE_ID)

    private companion object {
        const val CHANNEL = "chotu-download"
        const val NOTE_ID = 4416
    }
}
