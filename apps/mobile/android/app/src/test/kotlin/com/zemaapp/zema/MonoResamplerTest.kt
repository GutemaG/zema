package com.zemaapp.zema

import java.nio.ByteBuffer
import java.nio.ByteOrder
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MonoResamplerTest {
    private fun MonoResampler.samples(): List<Int> {
        val shorts = ByteBuffer.wrap(bytes()).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer()
        return List(shorts.remaining()) { shorts.get(it).toInt() }
    }

    @Test
    fun `stereo is averaged to mono`() {
        val out = MonoResampler(100, 1000)
        out.addShorts(shortArrayOf(16384, 0, -16384, 0), 4, 2, 100)
        assertEquals(listOf(8191, -8191), out.samples())
    }

    @Test
    fun `each output averages the input it covers`() {
        val out = MonoResampler(100, 1000)
        out.addFloats(floatArrayOf(0f, 1f, 0.5f, 0.5f), 4, 1, 200)
        assertEquals(listOf(16383, 16383), out.samples())
    }

    @Test
    fun `a second of audio stays a second`() {
        val out = MonoResampler(11025, 100_000)
        // In pieces, as a codec gives it.
        repeat(441) { out.addShorts(ShortArray(200), 200, 2, 44_100) }
        assertEquals(11025, out.samples().size)
    }

    @Test
    fun `it stops at the most samples asked for`() {
        val out = MonoResampler(100, 3)
        out.addShorts(ShortArray(10), 10, 1, 100)
        assertTrue(out.full)
        assertEquals(3, out.samples().size)
    }
}
