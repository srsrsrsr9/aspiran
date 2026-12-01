package com.upscpods.app.ui

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import com.upscpods.app.data.Safety
import kotlinx.coroutines.launch

/** "Report" under a reply the app wrote: the reply's text and a reason are sent, nothing else. Says so when it couldn't send. */
@Composable
fun ReportReply(text: String, hindi: Boolean = false, where: String = "reply") {
    val scope = rememberCoroutineScope()
    // "" not sent, "sending", "sent", "failed"
    var state by rememberSaveable(text) { mutableStateOf("") }
    var choosing by remember { mutableStateOf(false) }
    TextButton(onClick = { choosing = true }, enabled = state == "" || state == "failed") {
        Text(when (state) {
            "sending" -> if (hindi) "भेज रहे हैं…" else "Sending…"
            "sent" -> if (hindi) "रिपोर्ट मिल गई, धन्यवाद" else "Reported, thank you"
            "failed" -> if (hindi) "भेजा नहीं जा सका। फिर कोशिश करें" else "Couldn't send. Try again"
            else -> if (hindi) "इस जवाब की रिपोर्ट करें" else "Report this reply"
        }, style = MaterialTheme.typography.labelMedium)
    }
    if (choosing) AlertDialog(
        onDismissRequest = { choosing = false },
        title = { Text(if (hindi) "इस जवाब की रिपोर्ट करें" else "Report this reply") },
        text = {
            Column {
                Text(if (hindi) "सिर्फ़ यह जवाब और आपकी वजह भेजी जाएगी।" else "Only this reply and your reason are sent.")
                listOf("Wrong or misleading" to "गलत या भ्रामक", "Offensive or unsafe" to "आपत्तिजनक या असुरक्षित", "Something else" to "कुछ और").forEach { (en, hi) ->
                    TextButton(onClick = {
                        choosing = false; state = "sending"
                        scope.launch { state = if (Safety.report(text, "$where: $en")) "sent" else "failed" }
                    }) { Text(if (hindi) hi else en) }
                }
            }
        },
        confirmButton = { TextButton(onClick = { choosing = false }) { Text(if (hindi) "रहने दें" else "Cancel") } },
    )
}

/** What a tap on a message's ⋮ opens: report it, or block the person. */
@Composable
fun ReportOrBlock(name: String, canBlock: Boolean, note: String, onReport: () -> Unit, onBlock: () -> Unit, onDismiss: () -> Unit, extra: @Composable () -> Unit = {}) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(if (canBlock) "Report or block" else "Report this message?") },
        text = {
            Column {
                Text(note)
                extra()
                if (canBlock) {
                    Text("Blocking hides everything $name writes, on this phone. They aren't told. Unblock any time in Me → Privacy.", style = MaterialTheme.typography.bodySmall)
                    TextButton(onClick = onBlock) { Text("Block $name") }
                }
            }
        },
        confirmButton = { TextButton(onClick = onReport) { Text("Report") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } },
    )
}
