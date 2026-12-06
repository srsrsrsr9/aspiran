package com.upscpods.app.data.notes

import android.content.Context
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequest
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.upscpods.app.data.Chotu
import com.upscpods.app.data.ServerPolicy
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.concurrent.TimeUnit

/** The daily update of Chotu's notes and official feeds. Runs only for Plus members (offline Chotu is Plus only). */
class NotesSyncWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        if (!Chotu.plusCached(applicationContext)) return@withContext Result.success()
        val server = ServerPolicy.resolve(applicationContext.getSharedPreferences("pod", Context.MODE_PRIVATE).getString("server", ""))
        if (server.isBlank()) return@withContext Result.success()
        val sync = NotesSync(applicationContext, server)
        val notes = runCatching { sync.syncNotes() }.onFailure { NotesSync.log("notes sync failed", it) }
        val feeds = runCatching { sync.syncFeeds() }.onFailure { NotesSync.log("feed sync failed", it) }
        NotesSync.log("sync: notes ${notes.getOrNull()} file(s), feeds ${feeds.getOrNull()} item(s)")
        if (notes.isFailure && feeds.isFailure && runAttemptCount < 3) Result.retry() else Result.success()
    }
}

object NotesWork {
    const val DAILY = "chotu-notes-daily"
    const val NOW = "chotu-notes-now"
    /** The embedder's download (Chotu's ModelDownloadWorker), then a first sync. */
    const val SETUP = "chotu-notes-setup"

    private val online = Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build()

    fun syncRequest(): OneTimeWorkRequest = OneTimeWorkRequestBuilder<NotesSyncWorker>().setConstraints(online).build()

    fun scheduleDaily(context: Context) {
        val req = PeriodicWorkRequestBuilder<NotesSyncWorker>(24, TimeUnit.HOURS)
            .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).setRequiresBatteryNotLow(true).build())
            .build()
        WorkManager.getInstance(context).enqueueUniquePeriodicWork(DAILY, ExistingPeriodicWorkPolicy.KEEP, req)
    }

    fun syncNow(context: Context) {
        WorkManager.getInstance(context).enqueueUniqueWork(NOW, ExistingWorkPolicy.KEEP, syncRequest())
    }

    fun cancelAll(context: Context) {
        val wm = WorkManager.getInstance(context)
        listOf(DAILY, NOW, SETUP).forEach { wm.cancelUniqueWork(it) }
    }
}
