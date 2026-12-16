package com.zemaapp.zema

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.provider.Settings
import android.text.TextUtils
import android.util.TypedValue
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import kotlin.math.roundToInt

/**
 * The window for timing lines while the YouTube app plays. The user opens it from
 * the sync step and can move or close it. It starts at the bottom, away from the
 * video, only reads the app's position, and never controls or covers its player.
 */
@SuppressLint("StaticFieldLeak", "ClickableViewAccessibility")
object TapSyncOverlay {
    data class Shown(
        val source: String,
        val header: String,
        val line: String,
        val next: String,
        val button: String,
        val action: String?,
        val undo: String,
        val close: String,
    ) {
        companion object {
            fun of(map: Map<*, *>?): Shown? {
                fun word(key: String) = map?.get(key) as? String
                return Shown(
                    source = word("source") ?: return null,
                    header = word("header") ?: return null,
                    line = word("line") ?: return null,
                    next = word("next").orEmpty(),
                    button = word("button") ?: return null,
                    action = word("action"),
                    undo = word("undo").orEmpty(),
                    close = word("close").orEmpty(),
                )
            }
        }
    }

    private const val SURFACE = 0xFF1C2638.toInt()
    private const val LINE = 0xFF2C3850.toInt()
    private const val TEXT = 0xFFF4F6FA.toInt()
    private const val MUTED = 0xFF9BA7BA.toInt()
    private const val PRIMARY = 0xFF6EA8FF.toInt()

    var listener: ((Map<String, Any?>) -> Unit)? = null

    private lateinit var app: Context
    private var root: LinearLayout? = null
    private var params: WindowManager.LayoutParams? = null
    private var header: TextView? = null
    private var line: TextView? = null
    private var next: TextView? = null
    private var button: TextView? = null
    private var shown: Shown? = null
    private var clock: PlaybackClock? = null
    private var stopWatching: (() -> Unit)? = null

    private val windows get() = app.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    fun show(context: Context, view: Shown): Boolean {
        if (!Settings.canDrawOverlays(context)) return false
        app = context.applicationContext
        val source = shown?.source
        shown = view
        if (root == null) {
            build(view)
            LyricsOverlay.setTapSyncing(true)
        }
        if (source != view.source || stopWatching == null) {
            stopWatching?.invoke()
            clock = null
            stopWatching = PlaybackHub.listen { event ->
                if (event["sourcePackage"] == shown?.source) clock = PlaybackClock.of(event)
            }
        }
        header?.text = view.header
        line?.text = view.line
        next?.text = view.next
        button?.apply {
            text = view.button
            alpha = if (view.action == null) 0.5f else 1f
        }
        return true
    }

    fun hide() {
        stopWatching?.invoke()
        stopWatching = null
        root?.let { runCatching { windows.removeView(it) } }
        root = null
        params = null
        header = null
        line = null
        next = null
        button = null
        shown = null
        clock = null
        LyricsOverlay.setTapSyncing(false)
    }

    private fun emit(type: String, positionMs: Long? = null) {
        listener?.invoke(mapOf("type" to type, "positionMs" to positionMs))
    }

    private fun press() {
        when (shown?.action) {
            "tap" -> clock?.takeIf { it.playing }?.let { emit("tap", it.positionAt(System.currentTimeMillis())) }
            "use" -> emit("use")
            "done" -> {
                val intent = Intent(app, MainActivity::class.java)
                    .setAction(Intent.ACTION_MAIN)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                runCatching { app.startActivity(intent) }
                emit("closed")
            }
        }
    }

    private fun build(view: Shown) {
        val themed = ContextThemeWrapper(app, android.R.style.Theme_DeviceDefault)
        fun text(sp: Float, color: Int, lines: Int) = TextView(themed).apply {
            setTextSize(TypedValue.COMPLEX_UNIT_SP, sp)
            setTextColor(color)
            maxLines = lines
            ellipsize = TextUtils.TruncateAt.END
        }

        val count = text(13f, MUTED, 1).apply {
            layoutParams = LinearLayout.LayoutParams(0, dp(40), 1f)
            gravity = Gravity.CENTER_VERTICAL
        }
        val undo = text(13f, TEXT, 1).apply {
            text = view.undo
            gravity = Gravity.CENTER
            setPadding(dp(12), 0, dp(12), 0)
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, dp(40))
            setOnClickListener { emit("undo") }
        }
        val close = ImageView(themed).apply {
            setImageResource(R.drawable.ic_overlay_close)
            imageTintList = ColorStateList.valueOf(TEXT)
            setPadding(dp(9), dp(9), dp(9), dp(9))
            layoutParams = LinearLayout.LayoutParams(dp(40), dp(40))
            contentDescription = view.close
            setOnClickListener {
                hide()
                emit("closed")
            }
        }
        val top = LinearLayout(themed).apply {
            orientation = LinearLayout.HORIZONTAL
            addView(count)
            addView(undo)
            addView(close)
        }
        val now = text(18f, TEXT, 2).apply { setTypeface(typeface, Typeface.BOLD) }
        val after = text(14f, MUTED, 1)
        val tap = text(17f, SURFACE, 2).apply {
            setTypeface(typeface, Typeface.BOLD)
            gravity = Gravity.CENTER
            background = GradientDrawable().apply {
                cornerRadius = dp(16).toFloat()
                setColor(PRIMARY)
            }
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(72)).apply {
                topMargin = dp(8)
                marginEnd = dp(8)
            }
            setOnClickListener { press() }
            // The time is when the finger lands, not when it lifts.
            setOnTouchListener { v, e ->
                when (e.actionMasked) {
                    MotionEvent.ACTION_DOWN -> {
                        v.isPressed = true
                        v.performClick()
                    }
                    MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> v.isPressed = false
                }
                true
            }
        }
        val card = LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(4), dp(8), dp(12))
            background = GradientDrawable().apply {
                cornerRadius = dp(18).toFloat()
                setColor(SURFACE)
                setStroke(dp(1), LINE)
            }
            addView(top)
            addView(now)
            addView(after)
            addView(tap)
        }
        val screen = app.resources.displayMetrics
        val layout = WindowManager.LayoutParams(
            minOf(screen.widthPixels - dp(24), dp(480)),
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
            y = dp(72)
        }
        drag(top, card, layout)
        drag(now, card, layout)
        windows.addView(card, layout)
        root = card
        params = layout
        header = count
        line = now
        next = after
        button = tap
    }

    /** Moves the window up and down; it stays centred. */
    private fun drag(handle: View, window: View, layout: WindowManager.LayoutParams) {
        var downY = 0f
        var startY = 0
        handle.setOnTouchListener { _, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downY = e.rawY
                    startY = layout.y
                }
                MotionEvent.ACTION_MOVE -> {
                    // Not over the top third, where YouTube plays the video.
                    val screen = app.resources.displayMetrics.heightPixels
                    val highest = maxOf(0, screen - screen / 3 - window.height)
                    layout.y = (startY - (e.rawY - downY).toInt()).coerceIn(0, highest)
                    runCatching { windows.updateViewLayout(window, layout) }
                }
            }
            true
        }
    }

    private fun dp(value: Number) = (value.toFloat() * app.resources.displayMetrics.density).roundToInt()
}
