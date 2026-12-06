package com.upscpods.app.ui

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import java.io.File

/**
 * Test accounts only (owner, 6 Dec 2026): "Reset everything" erases the account on the server (progress, Plus, the
 * sign-in) and every file the app keeps on the phone, then opens the app again as on a fresh install. Shown when the
 * server says this account is a tester (an email on Admin → Payments → Test accounts, or a Play test buyer) and in
 * debug builds. The server step reuses Delete my data; this file does the phone part and the restart.
 */
object TesterReset {
    /** Every preference file, database and file of the app, then a cold start. Falls back to Android's own wipe. */
    fun wipeAndRestart(context: Context) {
        val app = context.applicationContext
        val wiped = runCatching {
            File(app.applicationInfo.dataDir, "shared_prefs").listFiles()?.forEach { f ->
                app.deleteSharedPreferences(f.name.removeSuffix(".xml")); f.delete()
            }
            app.databaseList().forEach { app.deleteDatabase(it) }
            listOf(app.filesDir, app.cacheDir, app.noBackupFilesDir).forEach { dir -> dir.listFiles()?.forEach { it.deleteRecursively() } }
        }.isSuccess
        val launch = app.packageManager.getLaunchIntentForPackage(app.packageName)
        if (!wiped || launch?.component == null) {
            // Android's own "Clear storage": wipes the lot and closes the app; it opens fresh next time.
            app.getSystemService(ActivityManager::class.java)?.clearApplicationUserData()
            return
        }
        app.startActivity(Intent.makeRestartActivityTask(launch.component))
        Runtime.getRuntime().exit(0)
    }
}

/** The card on Me for test accounts: two taps, then everything goes. [busy] while the server part runs. */
@Composable
fun TesterResetCard(hindi: Boolean, busy: Boolean, onReset: () -> Unit) {
    var confirm by remember { mutableStateOf(false) }
    Card(
        Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant),
        border = BorderStroke(1.dp, Color(0xFFB45309)),
    ) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text(if (hindi) "टेस्ट अकाउंट" else "TEST ACCOUNT", style = MaterialTheme.typography.labelMedium, color = Color(0xFFB45309), fontWeight = FontWeight.Bold)
            Text(if (hindi) "सब कुछ रीसेट करें" else "Reset everything", style = MaterialTheme.typography.titleMedium)
            Text(
                if (hindi) "यह अकाउंट, सारी प्रगति, Plus और फ़ोन का सारा डेटा मिटा देता है। ऐप फिर से ऐसे खुलेगा जैसे पहली बार इंस्टॉल किया हो।"
                else "Erases this account, all progress, Plus and everything on this phone. The app then opens like a brand new install, so you can test the welcome and a purchase again.",
                style = MaterialTheme.typography.bodySmall,
            )
            if (busy) Text(if (hindi) "रीसेट हो रहा है…" else "Resetting…", style = MaterialTheme.typography.bodySmall)
            else if (!confirm) OutlinedButton(onClick = { confirm = true }) { Text(if (hindi) "सब रीसेट करें" else "Reset everything") }
            else Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(onClick = { confirm = false }) { Text(if (hindi) "रहने दें" else "Keep it") }
                Button(onClick = { confirm = false; onReset() }) { Text(if (hindi) "हाँ, सब मिटाएँ" else "Yes, erase it all") }
            }
        }
    }
}
