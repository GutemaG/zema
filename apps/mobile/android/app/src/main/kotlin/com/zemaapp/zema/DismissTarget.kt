package com.zemaapp.zema

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ImageView
import kotlin.math.hypot
import kotlin.math.roundToInt

/** The ✕ at the bottom of the screen while floating lyrics are dragged. */
class DismissTarget(private val context: Context, private val windows: WindowManager) {
    private var root: FrameLayout? = null
    private var circle: ImageView? = null

    /** Whether the finger is over it, so letting go closes the lyrics. */
    var active = false
        private set

    fun show(look: OverlayLook) {
        if (root != null) return
        active = false
        val button = ImageView(context).apply {
            setImageResource(R.drawable.ic_overlay_close)
            imageTintList = ColorStateList.valueOf(look.text)
            setPadding(dp(18), dp(18), dp(18), dp(18))
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(look.surface)
                setStroke(dp(1.5f), look.muted)
            }
            layoutParams = FrameLayout.LayoutParams(dp(60), dp(60), Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL)
                .apply { bottomMargin = dp(64) }
        }
        val frame = FrameLayout(context).apply {
            background = GradientDrawable(
                GradientDrawable.Orientation.BOTTOM_TOP,
                intArrayOf(0xCC000000.toInt(), 0x00000000),
            )
            clipChildren = false
            addView(button)
            alpha = 0f
        }
        val layout = WindowManager.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            dp(200),
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT,
        ).apply { gravity = Gravity.BOTTOM or Gravity.START }
        if (runCatching { windows.addView(frame, layout) }.isFailure) return
        root = frame
        circle = button
        button.translationY = dp(40).toFloat()
        button.animate().translationY(0f).setDuration(180).start()
        frame.animate().alpha(1f).setDuration(150).start()
    }

    /** Follows the finger at [x], [y] on the screen; true when [active] changed. */
    fun move(x: Float, y: Float, look: OverlayLook): Boolean {
        val frame = root ?: return false
        val button = circle ?: return false
        if (button.width == 0) return false
        val at = IntArray(2)
        frame.getLocationOnScreen(at)
        val dx = x - (at[0] + button.left + button.width / 2)
        val dy = y - (at[1] + button.top + button.height / 2)
        val over = hypot(dx, dy) < dp(80)
        if (over == active) return false
        active = over
        val scale = if (over) 1.25f else 1f
        button.animate().scaleX(scale).scaleY(scale).setDuration(120).start()
        (button.background as GradientDrawable).setColor(if (over) CLOSING else look.surface)
        if (over) button.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
        return true
    }

    fun hide() {
        active = false
        val frame = root ?: return
        root = null
        circle = null
        frame.animate().alpha(0f).setDuration(120)
            .withEndAction { runCatching { windows.removeView(frame) } }
            .start()
    }

    private fun dp(value: Number) = (value.toFloat() * context.resources.displayMetrics.density).roundToInt()

    private companion object {
        const val CLOSING = 0xFFD9434E.toInt()
    }
}
