package com.zemaapp.zema

import android.annotation.SuppressLint
import android.content.Context
import android.content.res.ColorStateList
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.HorizontalScrollView
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import kotlin.math.roundToInt

/** The sheet at the bottom of the screen where the floating lyrics are styled. */
@SuppressLint("ViewConstructor")
class OverlayStyleSheet(
    private val context: Context,
    private val windows: WindowManager,
    private val actions: Actions,
) {
    interface Actions {
        fun pickBackground(background: OverlayBackground)
        fun pickFocus(on: Boolean)
        fun changeText(delta: Float)
        fun changeTiming(delta: Long)
    }

    data class State(
        val base: OverlayLook,
        val background: OverlayBackground,
        val focus: Boolean,
        val textSp: Float,
        /** Null when the lines have no times. */
        val timing: String?,
    )

    private var root: FrameLayout? = null
    private var card: LinearLayout? = null
    private var swatches: HorizontalScrollView? = null

    val open get() = root != null

    fun show(state: State) {
        if (root != null) return update(state)
        val sheet = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            isClickable = true
            setPadding(0, dp(16), 0, dp(56))
            background = GradientDrawable().apply {
                val r = dp(28).toFloat()
                cornerRadii = floatArrayOf(r, r, r, r, 0f, 0f, 0f, 0f)
                setColor(state.base.surface)
            }
        }
        val frame = FrameLayout(context).apply {
            setOnClickListener { hide() }
            addView(
                sheet,
                FrameLayout.LayoutParams(
                    minOf(context.resources.displayMetrics.widthPixels, dp(520)),
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                    Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL,
                ),
            )
        }
        val layout = WindowManager.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            // Down to the edge, behind the navigation bar.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) fitInsetsTypes = 0
        }
        if (runCatching { windows.addView(frame, layout) }.isFailure) return
        root = frame
        card = sheet
        fill(state)
        sheet.translationY = dp(320).toFloat()
        sheet.animate().translationY(0f).setDuration(220).start()
    }

    fun update(state: State) {
        if (root != null) fill(state)
    }

    fun hide() {
        root?.let { runCatching { windows.removeView(it) } }
        root = null
        card = null
        swatches = null
    }

    private fun fill(state: State) {
        val sheet = card ?: return
        val look = state.base
        val scrolled = swatches?.scrollX ?: 0
        sheet.removeAllViews()

        sheet.addView(
            line(
                text(context.getString(R.string.overlay_style), 18f, look.text, bold = true),
                ImageView(context).apply {
                    setImageResource(R.drawable.ic_overlay_close)
                    imageTintList = ColorStateList.valueOf(look.muted)
                    setPadding(dp(11), dp(11), dp(11), dp(11))
                    layoutParams = LinearLayout.LayoutParams(dp(44), dp(44))
                    contentDescription = context.getString(R.string.overlay_close_style)
                    setOnClickListener { hide() }
                },
            ),
        )

        val drawn = state.background.look(look)
        sheet.addView(
            line(
                tile(state, drawn, focus = true),
                View(context).apply { layoutParams = LinearLayout.LayoutParams(dp(12), 1) },
                tile(state, drawn, focus = false),
            ),
        )

        val dots = LinearLayout(context).apply { setPadding(dp(14), dp(12), dp(14), dp(12)) }
        for ((i, background) in OverlayBackground.entries.withIndex()) {
            dots.addView(swatch(background, i + 1, look, picked = background == state.background))
        }
        val scroll = HorizontalScrollView(context).apply {
            isHorizontalScrollBarEnabled = false
            addView(dots)
            post { scrollTo(scrolled, 0) }
        }
        swatches = scroll
        sheet.addView(scroll)

        sheet.addView(
            line(
                text(
                    "${context.getString(R.string.overlay_text_size)} ${state.textSp.roundToInt()}",
                    15f,
                    look.text,
                ),
                chip("A−", R.string.overlay_text_smaller, look) { actions.changeText(-2f) },
                chip("A+", R.string.overlay_text_bigger, look) { actions.changeText(2f) },
            ),
        )
        if (state.timing != null) {
            sheet.addView(
                line(
                    text(state.timing, 15f, look.text),
                    chip("−0.5", R.string.overlay_sync_later, look) { actions.changeTiming(-500) },
                    chip("+0.5", R.string.overlay_sync_earlier, look) { actions.changeTiming(500) },
                ),
            )
        }
    }

    /** A small picture of the lyrics in one of the two views, over its name. */
    private fun tile(state: State, drawn: OverlayLook, focus: Boolean): View {
        val picked = state.focus == focus
        val lines = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(18), 0, dp(18), 0)
            val widths = if (focus) listOf(96, 60) else listOf(80, 56, 88, 48, 72)
            for ((i, width) in widths.withIndex()) {
                addView(
                    View(context).apply {
                        background = GradientDrawable().apply {
                            cornerRadius = dp(6).toFloat()
                            setColor(if (focus || i == 1) drawn.primaryText else drawn.faint)
                        }
                    },
                    LinearLayout.LayoutParams(dp(width), dp(if (focus) 11 else 4)).apply {
                        topMargin = dp(if (focus) 4 else 3)
                        bottomMargin = topMargin
                    },
                )
            }
            background = drawn.gradient().apply {
                cornerRadius = dp(16).toFloat()
                setStroke(dp(if (picked) 3 else 1), if (picked) state.base.primary else state.base.line)
            }
        }
        val name = context.getString(if (focus) R.string.overlay_view_focus else R.string.overlay_view_list)
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            addView(lines, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(84)))
            addView(
                text(name, 13f, if (picked) state.base.text else state.base.muted, bold = picked).apply {
                    setPadding(dp(2), dp(6), 0, 0)
                },
                LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT),
            )
            isSelected = picked
            contentDescription = name
            setOnClickListener { actions.pickFocus(focus) }
        }
    }

    private fun swatch(background: OverlayBackground, number: Int, base: OverlayLook, picked: Boolean) =
        ImageView(context).apply {
            this.background = background.look(base).gradient().apply {
                shape = GradientDrawable.OVAL
                setStroke(dp(if (picked) 3 else 1), if (picked) base.text else base.muted)
            }
            if (picked) {
                setImageResource(R.drawable.ic_overlay_check)
                imageTintList = ColorStateList.valueOf(base.text)
                setPadding(dp(12), dp(12), dp(12), dp(12))
            }
            layoutParams = LinearLayout.LayoutParams(dp(46), dp(46)).apply {
                marginStart = dp(6)
                marginEnd = dp(6)
            }
            isSelected = picked
            contentDescription = context.getString(R.string.overlay_background, number)
            setOnClickListener { actions.pickBackground(background) }
        }

    private fun text(label: String, sp: Float, color: Int, bold: Boolean = false) = TextView(context).apply {
        text = label
        setTextSize(TypedValue.COMPLEX_UNIT_SP, sp)
        setTextColor(color)
        if (bold) setTypeface(typeface, Typeface.BOLD)
        layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
    }

    private fun chip(label: String, description: Int, look: OverlayLook, onTap: () -> Unit) =
        text(label, 15f, look.text, bold = true).apply {
            gravity = Gravity.CENTER
            background = GradientDrawable().apply {
                cornerRadius = dp(22).toFloat()
                setColor(look.line)
            }
            layoutParams = LinearLayout.LayoutParams(dp(68), dp(44)).apply { marginStart = dp(8) }
            contentDescription = context.getString(description)
            setOnClickListener { onTap() }
        }

    private fun line(vararg views: View) = LinearLayout(context).apply {
        gravity = Gravity.CENTER_VERTICAL
        setPadding(dp(20), dp(4), dp(20), dp(4))
        for (view in views) addView(view)
    }

    private fun dp(value: Number) = (value.toFloat() * context.resources.displayMetrics.density).roundToInt()
}
