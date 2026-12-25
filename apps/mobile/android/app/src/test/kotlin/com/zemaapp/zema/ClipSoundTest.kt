package com.zemaapp.zema

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Test

class ClipSoundTest {
    private fun flat(value: Int, frames: Int, rate: Int, channels: Int) =
        Pcm(ShortArray(frames * channels) { value.toShort() }, rate, channels)

    @Test
    fun `a sound is added at its volume, mono to both sides`() {
        val song = flat(1000, 10, 100, 2)
        ClipSound.mix(song, 0.5f, flat(2000, 10, 100, 1), 0.25f, repeats = false)
        assertArrayEquals(ShortArray(20) { 1000 }, song.samples)
    }

    @Test
    fun `a short sound ends, or repeats to the end`() {
        val once = flat(0, 10, 100, 1)
        ClipSound.mix(once, 1f, flat(500, 4, 100, 2), 1f, repeats = false)
        assertEquals(listOf(500, 500, 500, 500, 0, 0, 0, 0, 0, 0), once.samples.map { it.toInt() })
        val again = flat(0, 10, 100, 1)
        ClipSound.mix(again, 1f, flat(500, 4, 100, 2), 1f, repeats = true)
        // One frame at each end of a pass fades for the join.
        assertEquals(listOf(0, 500, 500, 0, 0, 500, 500, 0, 0, 500), again.samples.map { it.toInt() })
    }

    @Test
    fun `another rate keeps its speed`() {
        val song = flat(0, 8, 200, 1)
        ClipSound.mix(song, 1f, Pcm(shortArrayOf(0, 100, 200, 300), 100, 1), 1f, repeats = false)
        assertEquals(listOf(0, 50, 100, 150, 200, 250, 300, 300), song.samples.map { it.toInt() })
    }

    @Test
    fun `loud sounds stop at the loudest value`() {
        val song = flat(30000, 4, 100, 1)
        ClipSound.mix(song, 1f, flat(30000, 4, 100, 1), 1f, repeats = false)
        assertEquals(List(4) { 32767 }, song.samples.map { it.toInt() })
    }
}
