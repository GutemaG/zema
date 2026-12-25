package com.zemaapp.zema

/** 16-bit sound, [channels] samples per frame. */
class Pcm(val samples: ShortArray, val rate: Int, val channels: Int) {
    val frames: Int get() = samples.size / channels
}

object ClipSound {
    /** How long a repeated sound fades at its ends, so the join doesn't click. */
    private const val JOIN_MS = 10

    /**
     * Plays [added] over [base], in place: each at its volume, [added] from
     * the start and, if it [repeats], again and again. Rates and channels may
     * differ.
     */
    fun mix(base: Pcm, baseVolume: Float, added: Pcm, addedVolume: Float, repeats: Boolean) {
        val length = added.frames
        if (length == 0) return
        val step = added.rate.toDouble() / base.rate
        val join = (added.rate * JOIN_MS / 1000).coerceAtMost(length / 2)
        for (f in 0 until base.frames) {
            val exact = f * step
            val sounding = repeats || exact < length
            val at = exact % length
            val i = at.toInt()
            val next = if (i + 1 < length) i + 1 else i
            val part = (at - i).toFloat()
            val edge = if (repeats && join > 0) (minOf(i, length - 1 - i).toFloat() / join).coerceAtMost(1f) else 1f
            for (c in 0 until base.channels) {
                val k = f * base.channels + c
                var sum = base.samples[k] * baseVolume
                if (sounding) {
                    val a = added.sample(i, c, base.channels)
                    sum += (a + (added.sample(next, c, base.channels) - a) * part) * edge * addedVolume
                }
                base.samples[k] = sum.toInt().coerceIn(-32768, 32767).toShort()
            }
        }
    }

    /** Frame [f] for channel [c] of [of]: mono goes to both, two are averaged for one. */
    private fun Pcm.sample(f: Int, c: Int, of: Int): Float = when {
        channels == of -> samples[f * channels + c].toFloat()
        channels == 1 -> samples[f].toFloat()
        else -> (samples[f * channels] + samples[f * channels + 1]) / 2f
    }
}
