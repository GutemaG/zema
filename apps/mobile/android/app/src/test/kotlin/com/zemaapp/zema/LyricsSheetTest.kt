package com.zemaapp.zema

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test

class LyricsSheetTest {
    private fun sheet(vararg starts: Long?) = LyricsSheet.of(
        mapOf(
            "key" to "k",
            "source" to "s",
            "lines" to starts.map { mapOf("atMs" to it, "text" to "line $it") },
        ),
    )!!

    @Test
    fun `the line sung is the last one started`() {
        val sheet = sheet(1000, 2000, 3000)
        assertEquals(-1, sheet.lineAt(999))
        assertEquals(0, sheet.lineAt(1000))
        assertEquals(1, sheet.lineAt(2999))
        assertEquals(2, sheet.lineAt(60_000))
    }

    @Test
    fun `lines out of order are sorted`() {
        assertEquals(listOf(1000L, 2000L), sheet(2000, 1000).lines.map { it.atMs })
    }

    @Test
    fun `lyrics with a line untimed have no current line`() {
        val sheet = sheet(1000, null)
        assertFalse(sheet.timed)
        assertEquals(-1, sheet.lineAt(5000))
    }

    @Test
    fun `a message without a key or source is refused`() {
        assertNull(LyricsSheet.of(mapOf("source" to "s")))
        assertNull(LyricsSheet.of(mapOf("key" to "k")))
    }
}

class PlaybackClockTest {
    private fun clock(playing: Boolean = true, speed: Double = 1.0, duration: Long? = null) =
        PlaybackClock(playing, 10_000, 1_000, speed, duration)

    @Test
    fun `it moves with the time while playing`() {
        assertEquals(12_000, clock().positionAt(3_000))
        assertEquals(13_000, clock(speed = 1.5).positionAt(3_000))
    }

    @Test
    fun `it stands still while paused`() {
        assertEquals(10_000, clock(playing = false).positionAt(3_000))
    }

    @Test
    fun `it stops at the end and never runs back`() {
        assertEquals(11_000, clock(duration = 11_000).positionAt(60_000))
        assertEquals(10_000, clock().positionAt(0))
    }

    @Test
    fun `a speed of zero counts as normal`() {
        val event = mapOf("positionMs" to 1, "speed" to 0.0, "playbackState" to "playing")
        assertEquals(1.0, PlaybackClock.of(event)!!.speed, 0.0)
        assertNull(PlaybackClock.of(mapOf("playbackState" to "playing")))
    }
}
