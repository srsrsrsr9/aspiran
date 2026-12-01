package com.upscpods.app.data

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

/** The people this phone has blocked: key (a member id, or [centreKey]) to the name they had. Pure, so it can be tested. */
class BlockList(val people: Map<String, String> = emptyMap()) {
    fun with(key: String, name: String) = if (canBlock(key)) BlockList(people + (key to name.trim().take(60).ifBlank { "Someone" })) else this
    fun without(key: String) = BlockList(people - key)
    operator fun contains(key: String) = key in people
    fun encode(): String = people.entries.joinToString("\n") { it.key + "\t" + it.value.replace('\n', ' ').replace('\t', ' ') }

    companion object {
        /** Chotu, the study helpers and the app's own lines can be reported, not blocked. */
        fun canBlock(key: String) = key.isNotBlank() && key !in setOf("chotu", "system", "compare") && !key.startsWith("friend:")

        /** A centre's chat sends names, not member ids, so a block there is by name within the centre. */
        fun centreKey(name: String) = "centre:" + name.trim()

        fun decode(s: String) = BlockList(s.lines().mapNotNull { l -> l.split("\t", limit = 2).takeIf { it.size == 2 && it[0].isNotBlank() }?.let { it[0] to it[1] } }.toMap())
    }
}

/** Report and block (Google Play's rules for chat and for replies a program writes). The block list never leaves the phone. */
object Safety {
    private var prefs: SharedPreferences? = null
    private var sender: (suspend (String, String, String) -> Boolean)? = null
    var blocked by mutableStateOf(BlockList()); private set

    fun init(context: Context, send: suspend (String, String, String) -> Boolean) {
        val p = context.applicationContext.getSharedPreferences("blocked", Context.MODE_PRIVATE)
        prefs = p; sender = send
        blocked = BlockList.decode(p.getString("people", "") ?: "")
    }

    fun block(key: String, name: String) = set(blocked.with(key, name))
    fun unblock(key: String) = set(blocked.without(key))
    fun forget() = set(BlockList())
    private fun set(b: BlockList) { blocked = b; prefs?.edit()?.putString("people", b.encode())?.apply() }

    /** Reports one piece of text (a reply or a card): that text and a reason, nothing else. False when it didn't get through. */
    suspend fun report(text: String, reason: String): Boolean =
        sender?.invoke(java.util.UUID.randomUUID().toString(), reason, text) ?: false
}
