package com.zemaapp.zema

import android.graphics.Bitmap
import android.graphics.SurfaceTexture
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.view.Surface
import java.io.ByteArrayOutputStream

/**
 * Plays the pictures of the video at [path] onto the external GL [texture],
 * for a clip's background: from [startUs] to its end, again and again. Its
 * sound is left to [ClipSound]. [step] runs while waiting and may throw to stop.
 *
 * Use it on the thread whose GL context owns [texture]; [release] it on every
 * path. A constructor that throws leaves nothing open.
 */
class VideoBackdrop(
    path: String,
    texture: Int,
    private val startUs: Long,
    private val step: () -> Unit,
) {
    private class Picture(val index: Int, val ptsUs: Long)

    private val extractor = MediaExtractor()
    private val thread = HandlerThread("zema-clip-video").apply { start() }
    private val pictures = SurfaceTexture(texture)
    private val surface = Surface(pictures)
    private var codec: MediaCodec? = null

    /** The size it shows at, its rotation applied. */
    val width: Int
    val height: Int

    /** Where the current picture is in the texture. */
    val matrix = FloatArray(16)

    private val lock = Object()
    private var arrived = 0

    private val info = MediaCodec.BufferInfo()
    private var inputDone = false
    private var outputDone = false
    private var pending: Picture? = null
    private val timeline = LoopTimeline()
    private var frozen = false

    init {
        try {
            pictures.setOnFrameAvailableListener({
                synchronized(lock) {
                    arrived++
                    lock.notifyAll()
                }
            }, Handler(thread.looper))
            extractor.setDataSource(path)
            val track = videoTrack(extractor)
            extractor.selectTrack(track)
            val format = extractor.getTrackFormat(track)
            val turned = format.containsKey(ROTATION) && format.getInteger(ROTATION) % 180 != 0
            val w = format.getInteger(MediaFormat.KEY_WIDTH)
            val h = format.getInteger(MediaFormat.KEY_HEIGHT)
            width = if (turned) h else w
            height = if (turned) w else h
            if (Build.VERSION.SDK_INT >= 31) {
                // HDR videos look washed out unless the decoder turns them to SDR.
                format.setInteger(MediaFormat.KEY_COLOR_TRANSFER_REQUEST, MediaFormat.COLOR_TRANSFER_SDR_VIDEO)
            }
            extractor.seekTo(startUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
            val decoder = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec = decoder
            decoder.configure(format, surface, null, 0)
            decoder.start()
        } catch (e: Throwable) {
            release()
            throw e
        }
    }

    /** Puts the picture for [tUs] into the clip on the texture. Times only go up. */
    fun advance(tUs: Long) {
        if (frozen) return
        var held: Picture? = null
        while (true) {
            val next = peek()
            if (next == null) {
                // Shown before the flush below, which takes its buffer away.
                held?.let { show(it) }
                held = null
                if (!timeline.loops) {
                    frozen = true
                    return
                }
                if (tUs < timeline.nextPassUs) return
                restart()
                continue
            }
            if (next.ptsUs > tUs) break
            held?.let { codec!!.releaseOutputBuffer(it.index, false) }
            held = next
            pending = null
            timeline.took(next.ptsUs)
        }
        held?.let { show(it) }
    }

    /** The next decoded picture, or null at the end of the video. */
    private fun peek(): Picture? {
        pending?.let { return it }
        if (outputDone) return null
        val codec = codec!!
        var lastProgress = System.nanoTime()
        while (true) {
            step()
            if (System.nanoTime() - lastProgress > STALL_NANOS) {
                throw IllegalStateException("Video decoder stopped")
            }
            while (!inputDone) {
                val i = codec.dequeueInputBuffer(0)
                if (i < 0) break
                val size = extractor.readSampleData(codec.getInputBuffer(i)!!, 0)
                if (size < 0) {
                    codec.queueInputBuffer(i, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                    inputDone = true
                } else {
                    codec.queueInputBuffer(i, 0, size, extractor.sampleTime, 0)
                    extractor.advance()
                }
                lastProgress = System.nanoTime()
            }
            val o = codec.dequeueOutputBuffer(info, 5_000)
            if (o < 0) continue
            lastProgress = System.nanoTime()
            if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
            if (info.size > 0 && info.presentationTimeUs >= startUs) {
                return Picture(o, timeline.place(info.presentationTimeUs)).also { pending = it }
            }
            codec.releaseOutputBuffer(o, false)
            if (outputDone) {
                check(!timeline.isEmpty) { "No pictures in the video" }
                return null
            }
        }
    }

    private fun show(picture: Picture) {
        codec!!.releaseOutputBuffer(picture.index, true)
        val until = System.nanoTime() + FRAME_NANOS
        synchronized(lock) {
            while (arrived == 0) {
                val left = (until - System.nanoTime()) / 1_000_000
                check(left > 0) { "No picture from the video decoder" }
                lock.wait(left)
            }
            arrived--
        }
        pictures.updateTexImage()
        pictures.getTransformMatrix(matrix)
    }

    private fun restart() {
        extractor.seekTo(startUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
        codec!!.flush()
        inputDone = false
        outputDone = false
        timeline.restart()
    }

    fun release() {
        codec?.let {
            // stop() throws when the codec failed; release() must still run.
            runCatching { it.stop() }
            it.release()
        }
        codec = null
        surface.release()
        pictures.release()
        extractor.release()
        thread.quitSafely()
    }

    /** What the clip editor needs to know of a picked video. */
    class Info(val durationMs: Long, val poster: ByteArray, val hasSound: Boolean)

    /** One play of a video, from its picture at [startUs]. */
    class Pass(val startUs: Long, val lengthUs: Long, val repeats: Boolean)

    companion object {
        private const val ROTATION = "rotation-degrees"
        private const val STALL_NANOS = 10_000_000_000L
        private const val FRAME_NANOS = 3_000_000_000L

        /**
         * The length of the video at [path], and the brightest of a few of its
         * pictures as a JPEG: what the lyrics must stay readable on.
         */
        fun read(path: String): Info {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(path)
                val ms = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
                    ?: throw IllegalArgumentException("No duration")
                val best = (0 until 5).map { ms * 1000 * it / 5 }.maxByOrNull { at ->
                    picture(retriever, at, 64)?.let { b -> brightness(b).also { b.recycle() } } ?: -1L
                } ?: 0L
                val poster = picture(retriever, best, 1920) ?: throw IllegalArgumentException("No picture")
                val out = ByteArrayOutputStream()
                poster.compress(Bitmap.CompressFormat.JPEG, 90, out)
                poster.recycle()
                val sound = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) == "yes"
                return Info(ms, out.toByteArray(), sound)
            } finally {
                retriever.release()
            }
        }

        /**
         * One play of the video at [path] from [startUs], as a [VideoBackdrop]
         * plays its pictures, so its sound can repeat with them.
         */
        fun passOf(path: String, startUs: Long): Pass {
            val extractor = MediaExtractor()
            try {
                extractor.setDataSource(path)
                val track = videoTrack(extractor)
                extractor.selectTrack(track)
                extractor.seekTo(startUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
                // Pictures are stored in the order they decode, not show.
                val times = mutableListOf<Long>()
                while (extractor.sampleTime >= 0) {
                    if (extractor.sampleTime >= startUs) times += extractor.sampleTime
                    if (!extractor.advance()) break
                }
                require(times.isNotEmpty()) { "No pictures in the video" }
                times.sort()
                val timeline = LoopTimeline()
                for (t in times) timeline.took(timeline.place(t))
                return Pass(times.first(), timeline.nextPassUs, timeline.loops)
            } finally {
                extractor.release()
            }
        }

        private fun videoTrack(extractor: MediaExtractor): Int =
            (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("video/") == true
            } ?: throw IllegalArgumentException("No video track")

        private fun picture(retriever: MediaMetadataRetriever, atUs: Long, side: Int): Bitmap? {
            val option = MediaMetadataRetriever.OPTION_CLOSEST_SYNC
            return if (Build.VERSION.SDK_INT >= 27) {
                retriever.getScaledFrameAtTime(atUs, option, side, side)
            } else {
                retriever.getFrameAtTime(atUs, option)
            }
        }

        private fun brightness(bitmap: Bitmap): Long {
            val small = Bitmap.createScaledBitmap(bitmap, 16, 16, true)
            val pixels = IntArray(256)
            small.getPixels(pixels, 0, 16, 0, 0, 16, 16)
            if (small !== bitmap) small.recycle()
            return pixels.sumOf { (2L * (it shr 16 and 255) + 7L * (it shr 8 and 255) + (it and 255)) }
        }
    }
}

/**
 * Places a video's pictures on one time line that starts at zero and runs on
 * through every repeat, whatever time the video's first picture has.
 */
class LoopTimeline {
    private var baseUs = 0L
    private var firstUs = -1L
    private var lastUs = 0L
    private var gapUs = DEFAULT_GAP_US
    private var taken = 0

    /** Whether no picture of this pass was taken. */
    val isEmpty: Boolean get() = taken == 0

    /** When the next pass starts: one gap after this one's last picture. */
    val nextPassUs: Long get() = lastUs + gapUs

    /** Whether a pass is long enough to repeat; a shorter one stays on its last picture. */
    val loops: Boolean get() = taken > 1 && nextPassUs - baseUs >= MIN_PASS_US

    /** Where the picture the video has at [ptsUs] goes. */
    fun place(ptsUs: Long): Long {
        if (firstUs < 0) firstUs = ptsUs
        return baseUs + (ptsUs - firstUs).coerceAtLeast(0)
    }

    /** The picture placed at [atUs] is this pass's latest. */
    fun took(atUs: Long) {
        if (taken > 0) gapUs = (atUs - lastUs).coerceIn(1_000, 100_000)
        lastUs = atUs
        taken++
    }

    fun restart() {
        baseUs = nextPassUs
        firstUs = -1
        taken = 0
    }

    private companion object {
        const val DEFAULT_GAP_US = 33_333L
        const val MIN_PASS_US = 300_000L
    }
}
