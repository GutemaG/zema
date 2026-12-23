package com.zemaapp.zema

import android.content.Context
import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.net.Uri
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** Decodes audio files to PCM, for the fingerprinter and for clips. */
object AudioDecoder {
    /** A codec that neither takes input nor gives output this long is abandoned. */
    private const val STALL_NANOS = 10_000_000_000L

    /** Decoded PCM: [info] says where in [buffer]; floats when [float], else 16-bit. */
    class Chunk(
        val buffer: ByteBuffer,
        val info: MediaCodec.BufferInfo,
        val rate: Int,
        val channels: Int,
        val float: Boolean,
    )

    class Decoded(val codec: String, val rate: Int, val channels: Int)

    /**
     * Decodes [uri] from the sync point before [startUs] to [endUs], handing
     * each piece to [sink] until it answers false. [step] runs between pieces
     * and may throw to stop.
     *
     * Every codec and extractor is released on every path, failures included:
     * a leaked codec stays alive in the system's media service, and enough of
     * them slow every later decode and can bring the system down.
     */
    fun decode(
        context: Context,
        uri: Uri,
        startUs: Long = 0,
        endUs: Long = Long.MAX_VALUE,
        step: () -> Unit = {},
        sink: (Chunk) -> Boolean,
    ): Decoded {
        val extractor = MediaExtractor()
        try {
            extractor.setDataSource(context, uri, null)
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            } ?: throw IllegalArgumentException("No audio track")
            extractor.selectTrack(track)
            if (startUs > 0) extractor.seekTo(startUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
            val format = extractor.getTrackFormat(track)
            val codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            try {
                codec.configure(format, null, null, 0)
                codec.start()
                return run(extractor, codec, format, endUs, step, sink)
            } finally {
                // stop() throws when the codec failed; release() must still run.
                runCatching { codec.stop() }
                codec.release()
            }
        } finally {
            extractor.release()
        }
    }

    private fun run(
        extractor: MediaExtractor,
        codec: MediaCodec,
        format: MediaFormat,
        endUs: Long,
        step: () -> Unit,
        sink: (Chunk) -> Boolean,
    ): Decoded {
        var rate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
        var channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
        var float = false
        val info = MediaCodec.BufferInfo()
        var inputDone = false
        var lastProgress = System.nanoTime()
        decoding@ while (true) {
            step()
            if (System.nanoTime() - lastProgress > STALL_NANOS) {
                throw IllegalStateException("Codec stopped responding")
            }
            // Feed every free input buffer without waiting, then take every
            // ready output. Waiting only when neither moved keeps a codec
            // that answers late (most hardware ones) from stalling each frame.
            var fed = false
            while (!inputDone) {
                val i = codec.dequeueInputBuffer(0)
                if (i < 0) break
                val size = extractor.readSampleData(codec.getInputBuffer(i)!!, 0)
                if (size < 0 || extractor.sampleTime > endUs) {
                    codec.queueInputBuffer(i, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                    inputDone = true
                } else {
                    codec.queueInputBuffer(i, 0, size, extractor.sampleTime, 0)
                    extractor.advance()
                }
                fed = true
                lastProgress = System.nanoTime()
            }
            var drained = false
            while (true) {
                val o = codec.dequeueOutputBuffer(info, if (fed || drained) 0 else 5_000)
                if (o == MediaCodec.INFO_TRY_AGAIN_LATER) break
                if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    val f = codec.outputFormat
                    rate = f.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                    channels = f.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                    float = f.containsKey(MediaFormat.KEY_PCM_ENCODING) &&
                        f.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_FLOAT
                    continue
                }
                if (o < 0) continue
                drained = true
                lastProgress = System.nanoTime()
                val buffer = codec.getOutputBuffer(o)!!.order(ByteOrder.LITTLE_ENDIAN)
                val more = sink(Chunk(buffer, info, rate, channels, float))
                codec.releaseOutputBuffer(o, false)
                if (!more || info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break@decoding
            }
        }
        return Decoded(codec.name, rate, channels)
    }
}
