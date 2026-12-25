package com.zemaapp.zema

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LoopTimelineTest {
    /** Plays one pass of [times] and gives where each picture went. */
    private fun LoopTimeline.pass(vararg times: Long) =
        times.map { t -> place(t).also { took(it) } }

    @Test
    fun `a video starts at zero whatever its first time, and repeats without a gap`() {
        val line = LoopTimeline()
        assertEquals(listOf(0L, 100_000L, 200_000L, 300_000L), line.pass(50_000, 150_000, 250_000, 350_000))
        assertTrue(line.loops)
        assertEquals(400_000, line.nextPassUs)
        line.restart()
        assertTrue(line.isEmpty)
        assertEquals(listOf(400_000L, 500_000L), line.pass(50_000, 150_000))
    }

    @Test
    fun `a video of a picture or two stays on its last one`() {
        val one = LoopTimeline()
        one.pass(0)
        assertFalse(one.loops)
        val short = LoopTimeline()
        short.pass(0, 40_000)
        assertFalse(short.loops)
    }
}
