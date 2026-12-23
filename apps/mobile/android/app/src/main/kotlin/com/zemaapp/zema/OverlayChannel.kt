package com.zemaapp.zema

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class OverlayChannel(private val context: Context, messenger: BinaryMessenger) {
    private val methods = MethodChannel(messenger, NAME)
    private val events = EventChannel(messenger, "$NAME/events")
    private var stopListening: (() -> Unit)? = null

    init {
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "canShow" -> result.success(LyricsOverlay.canShow(context))
                "openSettings" -> {
                    openSettings()
                    result.success(null)
                }
                "show" -> {
                    val args = call.arguments as? Map<*, *>
                    val sheet = args?.let { LyricsSheet.of(it) }
                    if (sheet == null) {
                        result.error("bad_arguments", "A key, a source and lines are needed", null)
                    } else {
                        result.success(LyricsOverlay.show(context, sheet, modeOf(args["mode"])))
                    }
                }
                "appearance" -> result.success(LyricsOverlay.appearance(context))
                "setAppearance" -> {
                    val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                    LyricsOverlay.setAppearance(
                        context,
                        (args["textSp"] as? Number)?.toFloat(),
                        args["start"] as? String,
                        args["background"] as? String,
                        args["view"] as? String,
                    )
                    result.success(null)
                }
                "setColors" -> {
                    LyricsOverlay.setColors(context, (call.arguments as? Map<*, *>).orEmpty())
                    result.success(null)
                }
                "clock" -> {
                    val args = (call.arguments as? Map<*, *>).orEmpty()
                    val source = args["sourcePackage"] as? String
                    if (source == null) {
                        result.error("bad_arguments", "A source is needed", null)
                    } else {
                        LyricsOverlay.setClock(source, args.entries.associate { (k, v) -> k.toString() to v })
                        result.success(null)
                    }
                }
                "hide" -> {
                    LyricsOverlay.hide()
                    result.success(null)
                }
                "openApp" -> {
                    // Only the apps lyrics float over, which the manifest's
                    // <queries> lets Zema see.
                    val launch = (call.arguments as? String)?.let {
                        context.packageManager.getLaunchIntentForPackage(it)
                    }
                    if (launch == null) {
                        result.success(false)
                    } else {
                        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        result.success(runCatching { context.startActivity(launch) }.isSuccess)
                    }
                }
                else -> result.notImplemented()
            }
        }
        events.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                stopListening?.invoke()
                stopListening = LyricsOverlay.listen { sink.success(it) }
            }

            override fun onCancel(arguments: Any?) {
                stopListening?.invoke()
                stopListening = null
            }
        })
    }

    fun dispose() {
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        stopListening?.invoke()
        stopListening = null
    }

    private fun modeOf(value: Any?) = when (value) {
        "bubble" -> LyricsOverlay.Mode.BUBBLE
        "bar" -> LyricsOverlay.Mode.BAR
        "panel" -> LyricsOverlay.Mode.PANEL
        else -> null
    }

    private fun openSettings() {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${context.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        runCatching { context.startActivity(intent) }
    }

    companion object {
        private const val NAME = "zema/overlay"
    }
}
