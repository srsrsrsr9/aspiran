package com.upscpods.app.data.notes

import android.content.Context
import android.util.Log
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import okhttp3.OkHttpClient
import okhttp3.Request
import java.io.File
import java.io.IOException
import java.security.MessageDigest
import java.time.LocalDate
import java.util.concurrent.TimeUnit

/** One file the phone may download, checked by size and SHA-256 (always required). */
@Serializable
data class FileRef(val version: String, val file: String, val sha256: String, val bytes: Long)

/** `/notes/manifest.json` on the pod server: the current full index and the daily update packs after it. */
@Serializable
data class NotesManifest(val index: FileRef, val deltas: List<FileRef> = emptyList()) {
    companion object {
        private val json = Json { ignoreUnknownKeys = true }
        private val SHA = Regex("^[0-9a-f]{64}$")
        private val NAME = Regex("^[\\w.-]+\\.db$")

        /** Throws when any file lacks a proper SHA-256 or a plain file name: such a manifest is never used. */
        fun parse(text: String): NotesManifest {
            val m = json.decodeFromString(serializer(), text)
            for (f in listOf(m.index) + m.deltas) {
                require(SHA.matches(f.sha256)) { "manifest entry ${f.file} has no valid sha256" }
                require(NAME.matches(f.file)) { "manifest entry ${f.file} is not a plain .db name" }
                require(f.bytes > 0 && f.version.isNotBlank()) { "manifest entry ${f.file} is incomplete" }
            }
            return m.copy(deltas = m.deltas.sortedBy { it.version })
        }
    }
}

/** What the phone should download: a new full index (or none) and then the update packs after it, oldest first. */
data class SyncPlan(val fullIndex: FileRef?, val deltas: List<FileRef>)

object NotesSyncPlan {
    /**
     * The phone holds index [phoneIndex] with updates applied up to [phoneDelta] (null when none, or no index at all).
     * A full index newer than what the phone has replaces it (a rebuild clears the server's delta list, so deltas
     * alone would leave the phone on old notes for ever); then every pack newer than the phone's new position follows.
     */
    fun plan(manifest: NotesManifest, phoneIndex: String?, phoneDelta: String?): SyncPlan {
        val current = phoneDelta ?: phoneIndex
        return if (current == null || manifest.index.version > current) {
            SyncPlan(manifest.index, manifest.deltas.filter { it.version > manifest.index.version })
        } else {
            SyncPlan(null, manifest.deltas.filter { it.version > current })
        }
    }
}

/**
 * The daily update for Chotu's Prep answers: (1) Aspiran notes, as a full index or update packs from the pod server
 * (`/notes/...`), and (2) official feed items read straight from PIB and RBI and embedded on the phone.
 */
class NotesSync(private val context: Context, private val server: String) {
    private val http = OkHttpClient.Builder().connectTimeout(20, TimeUnit.SECONDS).readTimeout(60, TimeUnit.SECONDS).followRedirects(true).build()
    private val notes get() = Notes.get(context)

    fun manifest(): NotesManifest = http.newCall(Request.Builder().url("$server/notes/manifest.json").build()).execute().use {
        if (!it.isSuccessful) throw IOException("notes manifest HTTP ${it.code}")
        NotesManifest.parse(it.body.string())
    }

    /** Brings the notes up to date. Returns how many files were applied. */
    fun syncNotes(): Int {
        val manifest = manifest()
        val index = notes.index()
        val phoneIndex = index?.meta("version")
        val plan = NotesSyncPlan.plan(manifest, phoneIndex, index?.meta("delta_version"))
        var applied = 0
        plan.fullIndex?.let { f ->
            val tmp = File(notes.dir, "incoming-${f.file}")
            download("$server/notes/files/${f.file}", tmp, f.bytes, f.sha256)
            notes.installIndex(tmp)
            applied++
        }
        for (d in plan.deltas) {
            val tmp = File(context.cacheDir, "notes-${d.file}")
            download("$server/notes/files/${d.file}", tmp, d.bytes, d.sha256)
            notes.applyDelta(tmp, d.version)
            tmp.delete(); applied++
        }
        return applied
    }

    /** Reads the official feeds, embeds new items on the phone and drops ones older than [retentionDays]. */
    fun syncFeeds(sources: List<FeedSource> = FeedSources.DEFAULT, retentionDays: Long = 90): Int {
        val index = notes.index() ?: return 0
        if (!notes.canEmbed) return 0
        var added = 0
        for (src in sources) {
            val xml = runCatching {
                http.newCall(Request.Builder().url(src.url).header("User-Agent", "Mozilla/5.0 (Android) Aspiran").build()).execute().use {
                    if (it.isSuccessful) it.body.string() else null
                }
            }.getOrNull() ?: continue
            val fresh = RssParser.parse(xml).filter { !index.hasKey("feed:${it.link}") }.take(60)
            if (fresh.isEmpty()) continue
            val rows = fresh.map { item ->
                val text = item.description.ifEmpty { item.title }
                Chunk(0, "feed:${item.link}", "feed-${src.id}", src.lang, item.title, src.name, text, src.name, item.link, item.date) to
                    notes.embedDocument(item.title, text)
            }
            index.transaction { rows.forEach { (c, v) -> index.upsert(c, v) } }
            added += fresh.size
        }
        val old = index.feedKeysOlderThan(LocalDate.now().minusDays(retentionDays).toString())
        if (old.isNotEmpty()) index.transaction { old.forEach { index.deleteKey(it) } }
        if (added > 0 || old.isNotEmpty()) index.reloadVectors()
        return added
    }

    /** Downloads [url] to [dest] through a .part file, then checks the size and SHA-256 before keeping it. */
    private fun download(url: String, dest: File, bytes: Long, sha256: String) {
        dest.parentFile?.mkdirs()
        val part = File(dest.path + ".part")
        http.newCall(Request.Builder().url(url).build()).execute().use { r ->
            if (!r.isSuccessful) throw IOException("HTTP ${r.code} for ${dest.name}")
            part.outputStream().use { out -> r.body.byteStream().copyTo(out) }
        }
        if (part.length() != bytes) { part.delete(); throw IOException("${dest.name}: ${part.length()} bytes, expected $bytes") }
        if (sha256(part) != sha256) { part.delete(); throw IOException("${dest.name}: checksum mismatch") }
        if (!part.renameTo(dest)) { part.delete(); throw IOException("couldn't keep ${dest.name}") }
    }

    companion object {
        private const val TAG = "ChotuNotes"
        fun sha256(f: File): String {
            val md = MessageDigest.getInstance("SHA-256")
            f.inputStream().use { s -> val buf = ByteArray(1 shl 16); while (true) { val n = s.read(buf); if (n < 0) break; md.update(buf, 0, n) } }
            return md.digest().joinToString("") { "%02x".format(it) }
        }
        internal fun log(msg: String, e: Throwable? = null) { if (e == null) Log.i(TAG, msg) else Log.w(TAG, msg, e) }
    }
}
