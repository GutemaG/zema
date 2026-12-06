package com.zemaapp.zema

import android.app.Activity
import android.app.RecoverableSecurityException
import android.content.IntentSender
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.jaudiotagger.audio.AudioFileIO
import org.jaudiotagger.tag.FieldKey
import org.jaudiotagger.tag.TagOptionSingleton
import java.io.File
import java.util.concurrent.Executors
import java.util.logging.Level
import java.util.logging.Logger

/**
 * Reads and writes the tags inside a music file, for the Dart `MusicFileTags`.
 *
 * Methods:
 * - `read` {uri} → {title, artist, album, albumArtist, year, genre, track, disc}
 *   (strings; missing tags left out). Errors: `failed`
 * - `write` {uri, path, tags: {same keys}}: a key with an empty string removes
 *   that tag, a key left out keeps it. Android asks the user to allow changing
 *   the file first (Android 10 and later) → `saved`, `denied` or `failed`
 * - `delete` {uris}: deletes the files, after Android asks the user (Android
 *   10 and later) → `deleted`, `denied` or `failed`
 *
 * The file is copied to the cache, tagged there, and written back in place.
 */
class TagChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, NAME)
    private val executor = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** The write waiting for the user's answer. */
    private var pending: (() -> Unit)? = null
    private var pendingResult: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(this)
        TagOptionSingleton.getInstance().isAndroid = true
        Logger.getLogger("org.jaudiotagger").level = Level.OFF
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pendingResult?.success("denied")
        pending = null
        pendingResult = null
        executor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "delete") {
            val uris = call.argument<List<String>>("uris").orEmpty().map(Uri::parse)
            if (uris.isEmpty()) result.error("bad_args", "uris are required", null)
            else askThenDelete(uris, result)
            return
        }
        val uri = (call.argument<String>("uri"))?.let(Uri::parse)
        if (uri == null) {
            result.error("bad_args", "uri is required", null)
            return
        }
        when (call.method) {
            "read" -> executor.execute {
                val tags = runCatching { read(uri) }
                    .onFailure { Log.w(TAG, "read failed", it) }
                    .getOrNull()
                main.post {
                    if (tags == null) result.error("failed", "Couldn't read the file", null)
                    else result.success(tags)
                }
            }
            "write" -> {
                val tags = call.argument<Map<String, String>>("tags").orEmpty()
                val path = call.argument<String>("path")
                askThenWrite(uri, path, tags, result)
            }
            else -> result.notImplemented()
        }
    }

    /** Called by [MainActivity] with the answer to the request to change a file. */
    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_WRITE) return false
        val write = pending
        val result = pendingResult
        pending = null
        pendingResult = null
        if (resultCode == Activity.RESULT_OK && write != null) write()
        else result?.success("denied")
        return true
    }

    private fun askThenWrite(
        uri: Uri,
        path: String?,
        tags: Map<String, String>,
        result: MethodChannel.Result,
    ) {
        val write = {
            executor.execute {
                val outcome = runCatching { write(uri, path, tags); "saved" }
                    .getOrElse { Log.w(TAG, "write failed", it); "failed" }
                main.post { result.success(outcome) }
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val request = MediaStore.createWriteRequest(activity.contentResolver, listOf(uri))
            ask(request.intentSender, result) { write() }
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            write()
            return
        }
        // Android 10 answers a write it doesn't allow with a question to ask.
        executor.execute {
            val problem = runCatching {
                activity.contentResolver.openOutputStream(uri, "wa")?.close()
            }.exceptionOrNull()
            val sender = (problem as? RecoverableSecurityException)
                ?.userAction?.actionIntent?.intentSender
            main.post {
                when {
                    sender != null -> ask(sender, result) { write() }
                    problem != null -> result.success("failed")
                    else -> write()
                }
            }
        }
    }

    private fun askThenDelete(uris: List<Uri>, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            // Android deletes the files itself once the user allows it.
            val request = MediaStore.createDeleteRequest(activity.contentResolver, uris)
            ask(request.intentSender, result) { result.success("deleted") }
            return
        }
        executor.execute {
            val problem = runCatching {
                uris.forEach { activity.contentResolver.delete(it, null, null) }
            }.exceptionOrNull()
            val sender = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                (problem as? RecoverableSecurityException)
                    ?.userAction?.actionIntent?.intentSender
            } else null
            main.post {
                when {
                    sender != null -> ask(sender, result) { askThenDelete(uris, result) }
                    problem != null -> {
                        Log.w(TAG, "delete failed", problem)
                        result.success("failed")
                    }
                    else -> result.success("deleted")
                }
            }
        }
    }

    private fun ask(sender: IntentSender, result: MethodChannel.Result, then: () -> Unit) {
        pendingResult?.success("denied")
        pending = then
        pendingResult = result
        try {
            activity.startIntentSenderForResult(sender, REQUEST_WRITE, null, 0, 0, 0)
        } catch (e: IntentSender.SendIntentException) {
            Log.w(TAG, "couldn't ask to change the file", e)
            pending = null
            pendingResult = null
            result.success("failed")
        }
    }

    private fun read(uri: Uri): Map<String, String> {
        val copy = copyToCache(uri)
        try {
            val tag = AudioFileIO.read(copy).tag ?: return emptyMap()
            return FIELDS.mapNotNull { (name, key) ->
                tag.getFirst(key)?.trim()?.takeIf { it.isNotEmpty() }?.let { name to it }
            }.toMap()
        } finally {
            copy.delete()
        }
    }

    private fun write(uri: Uri, path: String?, tags: Map<String, String>) {
        val copy = copyToCache(uri)
        try {
            val audio = AudioFileIO.read(copy)
            val tag = audio.tagOrCreateAndSetDefault
            for ((name, key) in FIELDS) {
                val value = tags[name] ?: continue
                if (value.isBlank()) tag.deleteField(key) else tag.setField(key, value.trim())
            }
            audio.commit()
            activity.contentResolver.openOutputStream(uri, "wt")!!.use { out ->
                copy.inputStream().use { it.copyTo(out) }
            }
        } finally {
            copy.delete()
        }
        if (path != null) {
            MediaScannerConnection.scanFile(activity.applicationContext, arrayOf(path), null, null)
        }
    }

    /** The file at [uri] copied into the cache, keeping its extension (the tag format). */
    private fun copyToCache(uri: Uri): File {
        val resolver = activity.contentResolver
        val name = resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
        val extension = name?.substringAfterLast('.', "")?.lowercase().orEmpty()
        require(extension.isNotEmpty()) { "No file extension" }
        val folder = File(activity.cacheDir, "tags").apply { mkdirs() }
        val copy = File.createTempFile("edit", ".$extension", folder)
        resolver.openInputStream(uri)!!.use { input ->
            copy.outputStream().use { input.copyTo(it) }
        }
        return copy
    }

    companion object {
        const val NAME = "zema/tags"
        private const val TAG = "ZemaTags"
        private const val REQUEST_WRITE = 7301
        private val FIELDS = listOf(
            "title" to FieldKey.TITLE,
            "artist" to FieldKey.ARTIST,
            "album" to FieldKey.ALBUM,
            "albumArtist" to FieldKey.ALBUM_ARTIST,
            "year" to FieldKey.YEAR,
            "genre" to FieldKey.GENRE,
            "track" to FieldKey.TRACK,
            "disc" to FieldKey.DISC_NO,
        )
    }
}
