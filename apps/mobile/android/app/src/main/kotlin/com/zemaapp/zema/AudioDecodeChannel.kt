package com.zemaapp.zema

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Decodes audio files for the Dart fingerprinter.
 *
 * Methods:
 * - `decode` {uri, maxSeconds} → {pcm, codec, millis}: 16-bit little-endian
 *   mono PCM at [RATE] Hz, at most the first `maxSeconds` (default 15
 *   minutes, so a long recording can't exhaust memory); the codec that
 *   decoded it and how long that took, for the details on the Listen screen
 * - `device` → {cores, powerSave}: CPU cores and whether battery saver is on
 *
 * Channels are averaged to mono, then each output sample averages the input
 * samples it covers (the same as zema_core's `resampleMono`). Errors:
 * `decode_failed`. Up to [WORKERS] files decode at once, each on its own
 * thread: a software audio codec uses one core, and phones have several.
 */
class AudioDecodeChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, NAME)
    private val executor = Executors.newFixedThreadPool(WORKERS)
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "decode" -> {
                val uri = call.argument<String>("uri")
                if (uri == null) {
                    result.error("bad_args", "decode needs a uri", null)
                    return
                }
                val maxSeconds = call.argument<Number>("maxSeconds")?.toInt() ?: 900
                executor.execute {
                    try {
                        val started = System.nanoTime()
                        val (pcm, codec) = decode(Uri.parse(uri), maxSeconds.toLong() * RATE)
                        val millis = (System.nanoTime() - started) / 1_000_000
                        main.post {
                            result.success(mapOf("pcm" to pcm, "codec" to codec, "millis" to millis))
                        }
                    } catch (e: Exception) {
                        Log.w(TAG, "Decode failed for $uri", e)
                        main.post { result.error("decode_failed", e.message, null) }
                    }
                }
            }
            "device" -> {
                val power = context.getSystemService(Context.POWER_SERVICE) as PowerManager
                result.success(
                    mapOf(
                        "cores" to Runtime.getRuntime().availableProcessors(),
                        "powerSave" to power.isPowerSaveMode,
                    ),
                )
            }
            else -> result.notImplemented()
        }
    }

    private fun decode(uri: Uri, maxSamples: Long): Pair<ByteArray, String> {
        val out = MonoResampler(RATE, maxSamples)
        var shorts = ShortArray(0)
        var floats = FloatArray(0)
        val decoded = AudioDecoder.decode(context, uri) { chunk ->
            val buffer = chunk.buffer
            buffer.position(chunk.info.offset)
            buffer.limit(chunk.info.offset + chunk.info.size)
            if (chunk.float) {
                val samples = buffer.asFloatBuffer()
                val n = samples.remaining()
                if (floats.size < n) floats = FloatArray(n)
                samples.get(floats, 0, n)
                out.addFloats(floats, n, chunk.channels, chunk.rate)
            } else {
                val samples = buffer.asShortBuffer()
                val n = samples.remaining()
                if (shorts.size < n) shorts = ShortArray(n)
                samples.get(shorts, 0, n)
                out.addShorts(shorts, n, chunk.channels, chunk.rate)
            }
            !out.full
        }
        return out.bytes() to decoded.codec
    }

    companion object {
        private const val NAME = "zema/audio_decode"
        private const val TAG = "ZemaAudioDecode"
        private const val RATE = 11025

        /** Files decoded at the same time; Dart sends no more than this. */
        const val WORKERS = 3
    }
}
