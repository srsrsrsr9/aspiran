package com.upscpods.app.data.notes

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Test

/** When the phone takes a new full index, and which update packs follow. */
class NotesSyncPlanTest {
    private val sha = "a".repeat(64)
    private fun ref(v: String, f: String = "x-$v.db") = FileRef(v, f, sha, 10)
    private fun manifest(index: String, vararg deltas: String) = NotesManifest(ref(index, "index-$index.db"), deltas.map { ref(it, "delta-$it.db") })

    @Test fun firstRunTakesTheFullIndexThenItsPacks() {
        val p = NotesSyncPlan.plan(manifest("2026.12.06.1", "2026.12.07.1", "2026.12.08.1"), null, null)
        assertEquals("2026.12.06.1", p.fullIndex?.version)
        assertEquals(listOf("2026.12.07.1", "2026.12.08.1"), p.deltas.map { it.version })
    }

    @Test fun sameIndexTakesOnlyNewerPacks() {
        val p = NotesSyncPlan.plan(manifest("2026.12.06.1", "2026.12.07.1", "2026.12.08.1"), "2026.12.06.1", "2026.12.07.1")
        assertNull(p.fullIndex)
        assertEquals(listOf("2026.12.08.1"), p.deltas.map { it.version })
    }

    @Test fun upToDatePhoneDownloadsNothing() {
        val p = NotesSyncPlan.plan(manifest("2026.12.06.1", "2026.12.07.1"), "2026.12.06.1", "2026.12.07.1")
        assertNull(p.fullIndex); assertEquals(emptyList<FileRef>(), p.deltas)
    }

    @Test fun rebuiltIndexReplacesAnOldOneEvenWithNoPacksListed() {
        // build_index.py clears the delta list; before the fix a phone on the old index never moved.
        val p = NotesSyncPlan.plan(manifest("2026.12.20.1"), "2026.12.06.1", "2026.12.19.1")
        assertEquals("2026.12.20.1", p.fullIndex?.version)
        assertEquals(emptyList<FileRef>(), p.deltas)
    }

    @Test fun rebuiltIndexThenItsOwnPacksOnly() {
        val p = NotesSyncPlan.plan(manifest("2026.12.20.1", "2026.12.21.1"), "2026.12.06.1", null)
        assertEquals("2026.12.20.1", p.fullIndex?.version)
        assertEquals(listOf("2026.12.21.1"), p.deltas.map { it.version })
    }

    @Test fun phoneAheadOfAFullIndexKeepsItsPacks() {
        // The phone's packs already carry it past the listed index: no step backwards.
        val p = NotesSyncPlan.plan(manifest("2026.12.06.1", "2026.12.07.1", "2026.12.08.1"), "2026.12.06.1", "2026.12.08.1")
        assertNull(p.fullIndex); assertEquals(emptyList<FileRef>(), p.deltas)
    }

    @Test fun manifestNeedsAChecksumForEveryFile() {
        val ok = """{"index":{"version":"2026.12.06.1","file":"index-2026.12.06.1.db","sha256":"$sha","bytes":6922240},
            "deltas":[{"version":"2026.12.08.1","file":"delta-2026.12.08.1.db","sha256":"$sha","bytes":2},
                      {"version":"2026.12.07.1","file":"delta-2026.12.07.1.db","sha256":"$sha","bytes":1,"added":1,"removed":5}],
            "models":{},"meta":{"chunks":1264}}"""
        val m = NotesManifest.parse(ok)
        assertEquals(listOf("2026.12.07.1", "2026.12.08.1"), m.deltas.map { it.version })
        assertThrows(Exception::class.java) { NotesManifest.parse(ok.replace("\"sha256\":\"$sha\",\"bytes\":2", "\"bytes\":2")) }
        assertThrows(Exception::class.java) { NotesManifest.parse(ok.replace("\"sha256\":\"$sha\",\"bytes\":2", "\"sha256\":null,\"bytes\":2")) }
        assertThrows(Exception::class.java) { NotesManifest.parse(ok.replace("\"sha256\":\"$sha\",\"bytes\":2", "\"sha256\":\"abc\",\"bytes\":2")) }
        assertThrows(Exception::class.java) { NotesManifest.parse(ok.replace("delta-2026.12.08.1.db", "../x.db")) }
    }
}
