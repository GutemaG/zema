package com.zemaapp.zema

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class TapSyncChannel(context: Context, messenger: BinaryMessenger) {
    private val methods = MethodChannel(messenger, NAME)
    private val events = EventChannel(messenger, "$NAME/events")

    init {
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "show" -> {
                    val view = TapSyncOverlay.Shown.of(call.arguments as? Map<*, *>)
                    if (view == null) {
                        result.error("bad_arguments", "A source and words are needed", null)
                    } else {
                        result.success(TapSyncOverlay.show(context, view))
                    }
                }
                "hide" -> {
                    TapSyncOverlay.hide()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        events.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                TapSyncOverlay.listener = { sink.success(it) }
            }

            override fun onCancel(arguments: Any?) {
                TapSyncOverlay.listener = null
            }
        })
    }

    fun dispose() {
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        TapSyncOverlay.listener = null
        TapSyncOverlay.hide()
    }

    companion object {
        private const val NAME = "zema/tap_sync"
    }
}
