package com.zemaapp.zema

import android.animation.ValueAnimator
import android.annotation.SuppressLint
import android.content.ComponentCallbacks
import android.content.Context
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.text.TextUtils
import android.util.TypedValue
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.view.WindowManager
import android.view.accessibility.AccessibilityManager
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.core.graphics.ColorUtils
import androidx.core.widget.TextViewCompat
import java.util.Locale
import kotlin.math.hypot
import kotlin.math.roundToInt

@SuppressLint("StaticFieldLeak", "ClickableViewAccessibility")
object LyricsOverlay {
    enum class Mode { BUBBLE, BAR, PANEL }

    private const val PREFS = "zema_overlay"
    private val STARTS = setOf("bubble", "bar", "tap")
    private const val TOUCH_THROUGH_ALPHA = 0.8f
    private const val FOLLOW_AFTER_SCROLL_MS = 3000L
    private const val CONTROLS_MS = 5000L
    private const val BUBBLE_DP = 60

    private val main = Handler(Looper.getMainLooper())
    private val listeners = LinkedHashSet<(Map<String, Any?>) -> Unit>()
    private lateinit var app: Context
    private lateinit var themed: Context
    private lateinit var windows: WindowManager
    private lateinit var prefs: SharedPreferences
    private lateinit var fonts: OverlayFonts
    private lateinit var dismiss: DismissTarget
    private lateinit var style: OverlayStyleSheet

    /** The palette's colors, and those for the picked background. */
    private var base = OverlayLook()
    private var look = OverlayLook()

    private var sheet: LyricsSheet? = null
    private var clock: PlaybackClock? = null
    private val givenClocks = mutableMapOf<String, PlaybackClock>()
    private var mode = Mode.BUBBLE
    private var locked = false
    private var appInFront = false
    private var tapSyncing = false
    private var suspended = false
    private var root: FrameLayout? = null
    private var params: WindowManager.LayoutParams? = null
    private var handle: View? = null
    private var dragging = false
    private var controls = false
    private var snapping: ValueAnimator? = null
    private var stopWatching: (() -> Unit)? = null
    private var shownLine = Int.MIN_VALUE
    private var userScrolledAt = 0L

    private var barWords: View? = null
    private var barNow: TextView? = null
    private var barNext: TextView? = null
    private var barControls: View? = null
    private var panelScroll: ScrollView? = null
    private var panelLines: List<TextView> = emptyList()

    private val tick = object : Runnable {
        override fun run() {
            render()
            if (clock?.playing == true) main.postDelayed(this, 120)
        }
    }

    private val hideControls = Runnable { setControls(false) }

    fun canShow(context: Context) = Settings.canDrawOverlays(context)

    fun listen(listener: (Map<String, Any?>) -> Unit): () -> Unit {
        listeners.add(listener)
        return { listeners.remove(listener) }
    }

    fun show(context: Context, next: LyricsSheet, start: Mode?): Boolean {
        if (!canShow(context)) return false
        attach(context)
        val previous = sheet
        sheet = next
        if (previous?.source != next.source || stopWatching == null) watch(next.source)
        val wanted = if (next.question && start == Mode.PANEL) Mode.BAR else start
        when {
            previous?.key != next.key || (root == null && !suspended) -> {
                removeHandle()
                locked = false
                controls = false
                mode = wanted ?: startMode()
                build()
            }
            wanted != null && wanted != mode -> switchTo(wanted)
            previous.question != next.question || previous.failed != next.failed ||
                previous.lines != next.lines || previous.title != next.title ||
                previous.artist != next.artist || previous.songId != next.songId -> build()
            else -> {
                showSync()
                shownLine = Int.MIN_VALUE
                render()
            }
        }
        return true
    }

    fun hide() {
        main.removeCallbacks(tick)
        stopWatching?.invoke()
        stopWatching = null
        closeStyle()
        endDrag()
        removeHandle()
        root?.let { runCatching { windows.removeView(it) } }
        root = null
        params = null
        sheet = null
        clock = null
        locked = false
        forgetViews()
    }

    /** The clock of [source] when Android doesn't report it (Zema's own player). */
    fun setClock(source: String, event: Map<String, Any?>) {
        val given = PlaybackClock.of(event) ?: return
        givenClocks[source] = given
        if (sheet?.source != source) return
        clock = given
        main.removeCallbacks(tick)
        tick.run()
    }

    fun setAppInFront(front: Boolean) {
        appInFront = front
        suspend()
    }

    /** Steps aside while lines are being timed in [TapSyncOverlay]. */
    fun setTapSyncing(on: Boolean) {
        tapSyncing = on
        suspend()
    }

    private fun suspend() {
        val aside = appInFront || tapSyncing
        if (aside == suspended) return
        suspended = aside
        if (aside) {
            main.removeCallbacks(tick)
            closeStyle()
            endDrag()
            removeHandle()
            root?.let { runCatching { windows.removeView(it) } }
            root = null
            locked = false
            forgetViews()
        } else if (sheet != null) {
            build()
        }
    }

    /** Zema opens, and calls [suspend], before any lyrics have floated: there's no sheet yet. */
    private fun closeStyle() {
        if (::style.isInitialized) style.hide()
    }

    private fun attach(context: Context) {
        if (::app.isInitialized) return
        app = context.applicationContext
        themed = ContextThemeWrapper(app, android.R.style.Theme_DeviceDefault)
        windows = app.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        prefs = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        base = OverlayLook.of(prefs)
        look = background().look(base)
        fonts = OverlayFonts(app)
        dismiss = DismissTarget(themed, windows)
        style = OverlayStyleSheet(themed, windows, styling)
        app.registerComponentCallbacks(object : ComponentCallbacks {
            // The screen turned: keep the window on it.
            override fun onConfigurationChanged(config: Configuration) {
                style.hide()
                if (root != null) build()
            }

            @Deprecated("Deprecated in Java")
            override fun onLowMemory() = Unit
        })
    }

    private fun watch(source: String) {
        stopWatching?.invoke()
        clock = givenClocks[source]
        stopWatching = PlaybackHub.listen { event ->
            if (event["sourcePackage"] != source || sheet?.source != source) return@listen
            if (event["playbackState"] == "gone") {
                hide()
                return@listen
            }
            clock = PlaybackClock.of(event)
            main.removeCallbacks(tick)
            tick.run()
        }
    }

    private fun emit(event: Map<String, Any?>) {
        for (listener in listeners.toList()) listener(event)
    }

    private fun build() {
        if (suspended) return
        val current = sheet ?: return
        endDrag()
        forgetViews()
        if (current.question && mode == Mode.PANEL) mode = Mode.BAR
        val content = when {
            mode == Mode.BUBBLE -> bubbleView(current)
            current.question -> questionView(current)
            mode == Mode.BAR -> barView(current)
            else -> panelView(current)
        }
        val layout = params ?: WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            0,
            PixelFormat.TRANSLUCENT,
        ).apply { gravity = Gravity.TOP or Gravity.START }
        place(layout)
        val frame = root
        if (frame == null) {
            val made = FrameLayout(themed)
            made.addView(content)
            made.addOnLayoutChangeListener { _, _, top, _, bottom, _, oldTop, _, oldBottom ->
                if (bottom - top != oldBottom - oldTop) made.post { refit() }
            }
            windows.addView(made, layout)
            root = made
            params = layout
        } else {
            frame.removeAllViews()
            frame.addView(content)
            windows.updateViewLayout(frame, layout)
        }
        if (locked) {
            removeHandle()
            showHandle()
        }
        shownLine = Int.MIN_VALUE
        userScrolledAt = 0L
        main.removeCallbacks(tick)
        tick.run()
    }

    /** Keeps the bar on the screen when its height changes. */
    private fun refit() {
        val p = params ?: return
        val frame = root ?: return
        if (mode != Mode.BAR || dragging) return
        val x = p.x
        val y = p.y
        place(p, frame.height)
        if (p.x == x && p.y == y) return
        windows.updateViewLayout(frame, p)
        if (locked) {
            removeHandle()
            showHandle()
        }
    }

    private fun switchTo(next: Mode) {
        removeHandle()
        locked = false
        style.hide()
        mode = next
        build()
        // Shows once where the buttons are; a tap brings them back.
        if (next == Mode.BAR) setControls(true)
    }

    private fun close() {
        val key = sheet?.key
        hide()
        emit(mapOf("type" to "closed", "key" to key))
    }

    private fun openApp() {
        val current = sheet ?: return
        runCatching { app.startActivity(LaunchChannel.songIntent(app, current.songId)) }
        emit(mapOf("type" to "open", "key" to current.key, "songId" to current.songId))
    }

    private fun sync(delta: Long) {
        val current = sheet ?: return
        val next = current.copy(offsetMs = current.offsetMs + delta)
        sheet = next
        showSync()
        shownLine = Int.MIN_VALUE
        render()
        emit(mapOf("type" to "offset", "key" to next.key, "offsetMs" to next.offsetMs))
    }

    private fun render() {
        val current = sheet ?: return
        val now = clock
        val position = (now?.positionAt(System.currentTimeMillis()) ?: 0L) + current.offsetMs
        val index = current.lineAt(position)
        val dim = if (now == null || now.playing) 1f else 0.6f
        barNow?.alpha = dim
        barNext?.alpha = dim
        if (index == shownLine) return
        val first = shownLine == Int.MIN_VALUE
        shownLine = index
        renderBar(current, index, animate = !first)
        renderPanel(index, animate = !first)
    }

    private fun renderBar(current: LyricsSheet, index: Int, animate: Boolean) {
        val now = barNow ?: return
        val next = barNext ?: return
        val (top, bottom) = when {
            current.failed -> current.title to app.getString(R.string.overlay_failed)
            current.lines.isEmpty() -> current.title to app.getString(R.string.overlay_no_lyrics)
            !current.timed -> current.title to app.getString(R.string.overlay_not_synced)
            index < 0 -> "♪ ${current.title}" to current.lines.first().text
            else -> current.lines[index].text to (current.lines.getOrNull(index + 1)?.text ?: "")
        }
        now.text = top
        next.text = bottom
        if (!animate) return
        // The next line moves up into place, also when it repeats the last one.
        barWords?.apply {
            animate().cancel()
            alpha = 0.3f
            translationY = dp(10).toFloat()
            animate().alpha(1f).translationY(0f).setDuration(220).start()
        }
    }

    private fun renderPanel(index: Int, animate: Boolean) {
        if (panelLines.isEmpty()) return
        for ((i, view) in panelLines.withIndex()) {
            view.setTextColor(
                when {
                    i == index -> look.primaryText
                    i < index -> look.faint
                    else -> look.text
                },
            )
            view.typeface = if (i == index) fonts.bold else fonts.medium
            view.background = if (i == index) pill() else null
        }
        val scroll = panelScroll ?: return
        val target = panelLines.getOrNull(index) ?: return
        if (userScrolledAt != 0L && SystemClock.uptimeMillis() - userScrolledAt < FOLLOW_AFTER_SCROLL_MS) return
        // Once laid out: bold text may take more lines.
        scroll.viewTreeObserver.addOnPreDrawListener(object : ViewTreeObserver.OnPreDrawListener {
            override fun onPreDraw(): Boolean {
                scroll.viewTreeObserver.removeOnPreDrawListener(this)
                val y = (target.top - (scroll.height - target.height) / 2).coerceAtLeast(0)
                if (animate) scroll.smoothScrollTo(0, y) else scroll.scrollTo(0, y)
                return true
            }
        })
        scroll.invalidate()
    }

    private fun place(p: WindowManager.LayoutParams, barHeight: Int = dp(96)) {
        val screen = app.resources.displayMetrics
        val w = screen.widthPixels
        val h = screen.heightPixels
        when (mode) {
            Mode.BUBBLE -> {
                p.width = WindowManager.LayoutParams.WRAP_CONTENT
                p.height = WindowManager.LayoutParams.WRAP_CONTENT
                p.x = prefs.getInt("bubble_x", w - dp(BUBBLE_DP + 4))
                p.y = prefs.getInt("bubble_y", h / 3)
            }
            Mode.BAR -> {
                p.width = minOf(w - dp(24), dp(520))
                p.height = WindowManager.LayoutParams.WRAP_CONTENT
                p.x = prefs.getInt("bar_x", (w - p.width) / 2)
                p.y = prefs.getInt("bar_y", h - dp(240))
            }
            Mode.PANEL -> {
                p.width = prefs.getInt("panel_w", minOf(w - dp(24), dp(420))).coerceIn(dp(240), w)
                p.height = prefs.getInt("panel_h", h / 2).coerceIn(dp(220), h)
                p.x = prefs.getInt("panel_x", (w - p.width) / 2)
                p.y = prefs.getInt("panel_y", h / 4)
            }
        }
        applyTouch(p)
        clamp(
            p,
            width = if (p.width > 0) p.width else dp(BUBBLE_DP),
            height = if (p.height > 0) p.height else if (mode == Mode.BAR) barHeight else dp(BUBBLE_DP),
        )
    }

    private fun applyTouch(p: WindowManager.LayoutParams) {
        p.flags = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
            (if (locked) WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE else 0)
        p.alpha = if (locked) TOUCH_THROUGH_ALPHA else 1f
    }

    private fun clamp(
        p: WindowManager.LayoutParams,
        width: Int = root?.width ?: 0,
        height: Int = root?.height ?: 0,
    ) {
        val screen = app.resources.displayMetrics
        p.x = p.x.coerceIn(0, maxOf(0, screen.widthPixels - width))
        p.y = p.y.coerceIn(0, maxOf(0, screen.heightPixels - height))
    }

    private fun setLocked(on: Boolean) {
        val p = params ?: return
        val frame = root ?: return
        locked = on
        setControls(false)
        applyTouch(p)
        windows.updateViewLayout(frame, p)
        if (on) showHandle() else removeHandle()
    }

    /** The bar's buttons, which hide again so the lyrics have the room. */
    private fun setControls(on: Boolean) {
        main.removeCallbacks(hideControls)
        // Someone using a screen reader needs them to stay.
        val stay = app.getSystemService(AccessibilityManager::class.java)?.isTouchExplorationEnabled == true
        controls = !locked && (on || stay)
        barControls?.visibility = if (controls) View.VISIBLE else View.GONE
        if (controls && !stay) main.postDelayed(hideControls, CONTROLS_MS)
    }

    /** The unlock button on the locked bar's top corner: the bar itself lets touches through. */
    private fun showHandle() {
        val p = params ?: return
        if (!locked || handle != null || root == null) return
        val size = dp(40)
        val view = icon(R.drawable.ic_overlay_lock, R.string.overlay_unlock, look.primary) { setLocked(false) }
        view.background = GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(look.surface)
            setStroke(dp(1), look.line)
        }
        val layout = WindowManager.LayoutParams(
            size,
            size,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = p.x + p.width - size - dp(8)
            y = (p.y - size / 2).coerceAtLeast(0)
        }
        windows.addView(view, layout)
        handle = view
    }

    private fun removeHandle() {
        handle?.let { runCatching { windows.removeView(it) } }
        handle = null
    }

    private fun forgetViews() {
        main.removeCallbacks(hideControls)
        barWords = null
        barNow = null
        barNext = null
        barControls = null
        panelScroll = null
        panelLines = emptyList()
    }

    private fun bubbleView(current: LyricsSheet): View = BubbleView(themed, look, current.question).apply {
        layoutParams = FrameLayout.LayoutParams(dp(BUBBLE_DP), dp(BUBBLE_DP))
        contentDescription = app.getString(R.string.overlay_show)
        setOnClickListener { switchTo(Mode.BAR) }
        draggable(this, "bubble")
    }

    private fun barView(current: LyricsSheet): View {
        val size = textSp()
        val now = lyric(size * 1.1f, look.primaryText, bold = true).apply {
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
        }
        val next = lyric(size * 0.8f, look.muted).apply {
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
        val words = LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            addView(now)
            addView(next)
        }
        val buttons = row(
            songName(current),
            icon(R.drawable.ic_overlay_lock_open, R.string.overlay_lock) { setLocked(true) },
            icon(R.drawable.ic_overlay_minimize, R.string.overlay_minimize) { switchTo(Mode.BUBBLE) },
            icon(R.drawable.ic_overlay_expand, R.string.overlay_expand) { switchTo(Mode.PANEL) },
            icon(R.drawable.ic_overlay_close, R.string.overlay_close) { close() },
        ).apply { setPadding(0, dp(10), 0, 0) }
        barNow = now
        barNext = next
        barWords = words
        barControls = buttons
        setControls(controls)
        return LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            background = card()
            setPadding(dp(18), dp(12), dp(18), dp(10))
            addView(words)
            addView(buttons)
            setOnClickListener { setControls(!controls) }
            draggable(this, "bar")
        }
    }

    private fun panelView(current: LyricsSheet): View {
        val size = textSp()
        val header = row(
            songName(current),
            icon(R.drawable.ic_overlay_minimize, R.string.overlay_minimize) { switchTo(Mode.BUBBLE) },
            icon(R.drawable.ic_overlay_collapse, R.string.overlay_collapse) { switchTo(Mode.BAR) },
            icon(R.drawable.ic_overlay_close, R.string.overlay_close) { close() },
        ).apply { setPadding(dp(12), dp(2), 0, dp(2)) }
        draggable(header, "panel")
        val lineViews = if (current.lines.isEmpty()) {
            val note = if (current.failed) R.string.overlay_failed else R.string.overlay_no_lyrics
            listOf(lyric(size, look.muted).apply { text = app.getString(note) })
        } else {
            current.lines.map { line -> lyric(size, look.text).apply { text = line.text } }
        }
        val column = LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(0, dp(12), 0, dp(12))
            for (view in lineViews) {
                view.setPadding(dp(12), dp(6), dp(12), dp(6))
                addView(view, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
            }
        }
        val scroll = ScrollView(themed).apply {
            isVerticalScrollBarEnabled = false
            isVerticalFadingEdgeEnabled = true
            setFadingEdgeLength(dp(36))
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f)
            addView(column)
            setOnTouchListener { _, _ ->
                userScrolledAt = SystemClock.uptimeMillis()
                false
            }
        }
        panelScroll = scroll
        // Without times there is no current line to show large.
        val focused = focus() && current.timed
        panelLines = if (current.timed && !focused) lineViews else emptyList()

        val tune = icon(R.drawable.ic_overlay_tune, R.string.overlay_style, look.muted) { style.show(styleState()) }
        val resize = icon(R.drawable.ic_overlay_resize, R.string.overlay_resize, look.muted) {}
        resizable(resize)
        val actions = row(
            tune,
            icon(R.drawable.ic_overlay_open, R.string.overlay_open_app, look.muted) { openApp() },
            View(themed).apply { layoutParams = LinearLayout.LayoutParams(0, 1, 1f) },
            resize,
        )
        showSync()

        return LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            background = card()
            setPadding(dp(8), dp(6), dp(8), dp(4))
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            )
            addView(header)
            addView(if (focused) focusView() else scroll)
            addView(actions)
        }
    }

    /** The current line, as large as fits, over the next one. */
    private fun focusView(): View {
        val size = textSp()
        val now = lyric(size * 2, look.primaryText, bold = true).apply {
            gravity = Gravity.CENTER_VERTICAL or Gravity.START
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f)
            TextViewCompat.setAutoSizeTextTypeUniformWithConfiguration(
                this,
                12,
                (size * 2).roundToInt().coerceAtLeast(13),
                1,
                TypedValue.COMPLEX_UNIT_SP,
            )
        }
        val next = lyric(size, look.muted).apply {
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
            minHeight = dp(44)
        }
        barNow = now
        barNext = next
        barWords = now
        return LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f)
            setPadding(dp(16), dp(8), dp(16), dp(4))
            addView(now)
            addView(next)
            // Nothing scrolls here, so the whole face moves the window.
            draggable(this, "panel")
        }
    }

    /** The song's title over its artist, filling its row. */
    private fun songName(current: LyricsSheet) = LinearLayout(themed).apply {
        orientation = LinearLayout.VERTICAL
        layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        for ((i, name) in listOf(current.title, current.artist.orEmpty()).withIndex()) {
            if (name.isEmpty()) continue
            addView(
                text(if (i == 0) 14f else 12f, if (i == 0) look.text else look.muted, bold = i == 0).apply {
                    text = name
                    maxLines = 1
                    ellipsize = TextUtils.TruncateAt.END
                },
            )
        }
    }

    private fun questionView(current: LyricsSheet): View {
        val ask = text(13f, look.muted).apply {
            text = app.getString(R.string.overlay_question)
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        }
        val header = row(
            *listOfNotNull(
                ask,
                if (Features.LISTEN) icon(R.drawable.ic_listen_mic, R.string.overlay_listen) { askInApp("listen") } else null,
                icon(R.drawable.ic_overlay_close, R.string.overlay_close) { close() },
            ).toTypedArray(),
        )
        val title = lyric(textSp(), look.primaryText, bold = true).apply {
            text = current.title
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
        }
        val artist = text(14f, look.muted).apply {
            text = current.artist.orEmpty()
            visibility = if (current.artist.isNullOrEmpty()) View.GONE else View.VISIBLE
        }
        val answers = row(
            chip(app.getString(R.string.overlay_yes), R.string.overlay_yes, primary = true) { confirm() },
            chip(app.getString(R.string.overlay_choose), R.string.overlay_choose) { askInApp("choose") },
            chip(app.getString(R.string.overlay_not_mezmur), R.string.overlay_not_mezmur) { notMezmur() },
        ).apply { setPadding(0, dp(8), 0, dp(2)) }
        return LinearLayout(themed).apply {
            orientation = LinearLayout.VERTICAL
            background = card()
            setPadding(dp(16), dp(4), dp(6), dp(10))
            addView(header)
            addView(title)
            addView(artist)
            addView(answers)
            draggable(this, "bar")
        }
    }

    private fun confirm() {
        val current = sheet ?: return
        emit(mapOf("type" to "confirm", "key" to current.key, "songId" to current.songId))
    }

    private fun notMezmur() {
        val key = sheet?.key ?: return
        hide()
        emit(mapOf("type" to "notMezmur", "key" to key))
    }

    private fun askInApp(ask: String) {
        val current = sheet ?: return
        runCatching { app.startActivity(LaunchChannel.detectedIntent(app, current.key, ask)) }
        switchTo(Mode.BUBBLE)
    }

    private fun showSync() = style.update(styleState())

    private fun styleState() = OverlayStyleSheet.State(
        base = base,
        background = background(),
        focus = focus(),
        textSp = textSp(),
        timing = sheet?.takeIf { it.timed }?.let {
            app.getString(R.string.overlay_sync, String.format(Locale.US, "%+.1f", it.offsetMs / 1000.0))
        },
    )

    private val styling = object : OverlayStyleSheet.Actions {
        override fun pickBackground(background: OverlayBackground) {
            prefs.edit().putString("background", background.id).apply()
            restyle()
        }

        override fun pickFocus(on: Boolean) {
            prefs.edit().putString("view", if (on) "focus" else "list").apply()
            restyle()
        }

        override fun changeText(delta: Float) = textSize(delta)

        override fun changeTiming(delta: Long) = sync(delta)
    }

    private fun restyle() {
        look = background().look(base)
        if (root != null) build()
        style.update(styleState())
    }

    private fun background() = OverlayBackground.of(prefs.getString("background", null))

    /** Whether the open lyrics show one big line, not all of them. */
    private fun focus() = prefs.getString("view", null) != "list"

    private fun textSize(delta: Float) {
        prefs.edit().putFloat("text_sp", (textSp() + delta).coerceIn(12f, 30f)).apply()
        restyle()
    }

    fun appearance(context: Context): Map<String, Any> {
        attach(context)
        return mapOf(
            "textSp" to textSp().toDouble(),
            "start" to start(),
            "view" to if (focus()) "focus" else "list",
            "background" to background().id,
            "backgrounds" to OverlayBackground.entries.map {
                val on = it.look(base)
                mapOf(
                    "id" to it.id,
                    "from" to on.from,
                    "to" to on.to,
                    "text" to on.primaryText,
                    "muted" to on.muted,
                )
            },
        )
    }

    fun setAppearance(context: Context, textSp: Float?, start: String?, background: String?, view: String?) {
        attach(context)
        prefs.edit().apply {
            textSp?.let { putFloat("text_sp", it.coerceIn(12f, 30f)) }
            remove("opacity")
            start?.takeIf { it in STARTS }?.let { putString("start", it) }
            background?.let { putString("background", OverlayBackground.of(it).id) }
            view?.let { putString("view", it) }
        }.apply()
        restyle()
    }

    /** Takes the colors of the palette picked in Zema. */
    fun setColors(context: Context, colors: Map<*, *>) {
        attach(context)
        OverlayLook.save(prefs, colors)
        val next = OverlayLook.of(prefs)
        if (next == base) return
        base = next
        restyle()
    }

    fun onTapOnly(context: Context): Boolean {
        attach(context)
        return start() == "tap"
    }

    private fun start() = prefs.getString("start", null)?.takeIf { it in STARTS } ?: "bubble"

    private fun startMode() = if (start() == "bar") Mode.BAR else Mode.BUBBLE

    private fun textSp() = prefs.getFloat("text_sp", 18f)

    /** Moves the window by [view]; let go over the ✕ at the bottom, it closes. */
    private fun draggable(view: View, name: String) {
        val slop = ViewConfiguration.get(app).scaledTouchSlop
        var downX = 0f
        var downY = 0f
        var startX = 0
        var startY = 0
        view.setOnTouchListener { v, e ->
            val p = params ?: return@setOnTouchListener false
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    snapping?.cancel()
                    downX = e.rawX
                    downY = e.rawY
                    startX = p.x
                    startY = p.y
                    dragging = false
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = e.rawX - downX
                    val dy = e.rawY - downY
                    if (!dragging && hypot(dx, dy) > slop) {
                        dragging = true
                        main.removeCallbacks(hideControls)
                        dismiss.show(look)
                    }
                    if (dragging) {
                        p.x = startX + dx.toInt()
                        p.y = startY + dy.toInt()
                        clamp(p)
                        root?.let { windows.updateViewLayout(it, p) }
                        if (dismiss.move(e.rawX, e.rawY, look)) shrink(dismiss.active)
                    }
                }
                MotionEvent.ACTION_UP -> when {
                    !dragging -> v.performClick()
                    dismiss.active -> close()
                    else -> {
                        endDrag()
                        if (mode == Mode.BUBBLE) snap(p)
                        prefs.edit().putInt("${name}_y", p.y).apply()
                        if (mode != Mode.BUBBLE) prefs.edit().putInt("${name}_x", p.x).apply()
                        if (controls) setControls(true)
                    }
                }
                MotionEvent.ACTION_CANCEL -> endDrag()
            }
            true
        }
    }

    private fun endDrag() {
        snapping?.cancel()
        if (!dragging) return
        dragging = false
        dismiss.hide()
        shrink(false)
    }

    /** Shows that letting go now closes the window. */
    private fun shrink(on: Boolean) {
        val scale = if (on) 0.85f else 1f
        root?.getChildAt(0)?.animate()?.scaleX(scale)?.scaleY(scale)
            ?.alpha(if (on) 0.5f else 1f)?.setDuration(120)?.start()
    }

    /** Slides the bubble to the nearer side of the screen, out of the way. */
    private fun snap(p: WindowManager.LayoutParams) {
        val frame = root ?: return
        val far = app.resources.displayMetrics.widthPixels - frame.width - dp(4)
        val to = if (p.x + frame.width / 2 < app.resources.displayMetrics.widthPixels / 2) dp(4) else far
        prefs.edit().putInt("bubble_x", to).apply()
        snapping = ValueAnimator.ofInt(p.x, to).apply {
            duration = 220
            interpolator = DecelerateInterpolator()
            addUpdateListener {
                p.x = it.animatedValue as Int
                runCatching { windows.updateViewLayout(frame, p) }
            }
            start()
        }
    }

    private fun resizable(view: View) {
        var downX = 0f
        var downY = 0f
        var startW = 0
        var startH = 0
        view.setOnTouchListener { _, e ->
            val p = params ?: return@setOnTouchListener false
            val screen = app.resources.displayMetrics
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downX = e.rawX
                    downY = e.rawY
                    startW = p.width
                    startH = p.height
                }
                MotionEvent.ACTION_MOVE -> {
                    p.width = (startW + (e.rawX - downX).toInt())
                        .coerceIn(dp(240), maxOf(dp(240), screen.widthPixels - p.x))
                    p.height = (startH + (e.rawY - downY).toInt())
                        .coerceIn(dp(220), maxOf(dp(220), screen.heightPixels - p.y))
                    root?.let { windows.updateViewLayout(it, p) }
                }
                MotionEvent.ACTION_UP ->
                    prefs.edit().putInt("panel_w", p.width).putInt("panel_h", p.height).apply()
            }
            true
        }
    }

    private fun text(sp: Float, color: Int, bold: Boolean = false) = TextView(themed).apply {
        setTextSize(TypedValue.COMPLEX_UNIT_SP, sp)
        setTextColor(color)
        if (bold) setTypeface(typeface, Typeface.BOLD)
    }

    /** Text in the lyrics font, with the room Ethiopic letters need. */
    private fun lyric(sp: Float, color: Int, bold: Boolean = false) = text(sp, color).apply {
        typeface = if (bold) fonts.bold else fonts.medium
        includeFontPadding = false
        if (look.shadow) setShadowLayer(dp(3).toFloat(), 0f, dp(1).toFloat(), 0xCC000000.toInt())
        setLineSpacing(0f, 1.1f)
    }

    private fun icon(res: Int, label: Int, tint: Int = look.text, onTap: () -> Unit) = ImageView(themed).apply {
        val size = dp(44)
        layoutParams = LinearLayout.LayoutParams(size, size)
        setImageResource(res)
        imageTintList = ColorStateList.valueOf(tint)
        setPadding(dp(11), dp(11), dp(11), dp(11))
        background = RippleDrawable(ColorStateList.valueOf(0x33FFFFFF), null, null)
        contentDescription = app.getString(label)
        setOnClickListener { onTap() }
    }

    private fun chip(
        label: String,
        description: Int,
        primary: Boolean = false,
        onTap: () -> Unit,
    ) = TextView(themed).apply {
        text = label
        setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
        setTextColor(if (primary) look.onPrimary else look.text)
        if (primary) setTypeface(typeface, Typeface.BOLD)
        gravity = Gravity.CENTER
        minWidth = dp(44)
        minHeight = dp(40)
        setPadding(dp(14), dp(6), dp(14), dp(6))
        background = GradientDrawable().apply {
            cornerRadius = dp(20).toFloat()
            setColor(if (primary) look.primary else look.line)
        }
        layoutParams = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
        ).apply { marginEnd = dp(6) }
        contentDescription = app.getString(description)
        setOnClickListener { onTap() }
    }

    private fun row(vararg views: View) = LinearLayout(themed).apply {
        orientation = LinearLayout.HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        setPadding(0, dp(2), 0, dp(2))
        for (view in views) addView(view)
    }

    private fun card() = look.gradient().apply {
        cornerRadius = dp(24).toFloat()
        setStroke(dp(1), look.line)
    }

    /** Behind the line being sung. */
    private fun pill() = GradientDrawable().apply {
        cornerRadius = dp(14).toFloat()
        setColor(ColorUtils.setAlphaComponent(look.primary, 0x38))
    }

    private fun dp(value: Number) = (value.toFloat() * app.resources.displayMetrics.density).roundToInt()
}
