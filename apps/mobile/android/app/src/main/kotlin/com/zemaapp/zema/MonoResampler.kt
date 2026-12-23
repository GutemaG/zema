package com.zemaapp.zema

import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * Averages audio into mono [target] Hz, 16-bit, like `resampleMono`: input
 * sample k belongs to output i when floor(i * ratio) <= k < floor((i + 1) * ratio).
 */
class MonoResampler(private val target: Int, private val maxSamples: Long) {
    private var output = ShortArray(target * 60)
    private var length = 0
    private var inputIndex = 0L
    private var boundary = -1L
    private var ratio = 0.0
    private var sum = 0.0
    private var count = 0

    val full: Boolean get() = length >= maxSamples

    fun addShorts(samples: ShortArray, n: Int, channels: Int, rate: Int) {
        var i = 0
        while (i + channels <= n) {
            var s = 0
            for (c in 0 until channels) s += samples[i + c]
            add(s / (32768.0 * channels), rate)
            i += channels
        }
    }

    fun addFloats(samples: FloatArray, n: Int, channels: Int, rate: Int) {
        var i = 0
        while (i + channels <= n) {
            var s = 0.0
            for (c in 0 until channels) s += samples[i + c]
            add(s / channels, rate)
            i += channels
        }
    }

    private fun add(sample: Double, rate: Int) {
        val r = rate.toDouble() / target
        if (r != ratio) {
            ratio = r
            boundary = Math.floor((length + 1) * ratio).toLong()
        }
        if (inputIndex >= boundary && count > 0) {
            emit()
            boundary = Math.floor((length + 1) * ratio).toLong()
        }
        sum += sample
        count++
        inputIndex++
    }

    private fun emit() {
        if (length == output.size) output = output.copyOf(output.size * 2)
        output[length++] = (sum / count * 32767).toInt().coerceIn(-32768, 32767).toShort()
        sum = 0.0
        count = 0
    }

    fun bytes(): ByteArray {
        if (count > 0) emit()
        val n = minOf(length.toLong(), maxSamples).toInt()
        val bytes = ByteBuffer.allocate(n * 2).order(ByteOrder.LITTLE_ENDIAN)
        bytes.asShortBuffer().put(output, 0, n)
        return bytes.array()
    }
}
