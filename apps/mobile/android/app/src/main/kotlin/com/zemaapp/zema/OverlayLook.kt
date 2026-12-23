package com.zemaapp.zema

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Shader
import android.graphics.Typeface
import android.view.View
import androidx.core.graphics.ColorUtils

/**
 * The floating lyrics' colors: the dark version of the palette picked in Zema,
 * kept here because lyrics also float while the app is closed.
 */
data class OverlayLook(
    val surface: Int = 0xFF1C2638.toInt(),
    val line: Int = 0xFF2C3850.toInt(),
    val text: Int = 0xFFF4F6FA.toInt(),
    val muted: Int = 0xFF9BA7BA.toInt(),
    val faint: Int = 0xFF66728A.toInt(),
    val primary: Int = 0xFF6EA8FF.toInt(),
    val onPrimary: Int = 0xFF0E1522.toInt(),
    val primaryText: Int = 0xFFFFFFFF.toInt(),
    val soft: Int = 0xFF1F3354.toInt(),
    /** The ends of the card's gradient. */
    val from: Int = surface,
    val to: Int = surface,
    /** Whether text needs a shadow, as what's behind it shows through. */
    val shadow: Boolean = false,
) {
    /** The far end of the cards' gradient. */
    val glow: Int get() = ColorUtils.blendARGB(surface, soft, 0.7f)

    companion object {
        private val NAMES = listOf(
            "surface", "line", "text", "muted", "faint", "primary", "onPrimary", "primaryText", "soft",
        )

        fun save(prefs: SharedPreferences, colors: Map<*, *>) {
            val edit = prefs.edit()
            for (name in NAMES) (colors[name] as? Number)?.let { edit.putInt("color_$name", it.toInt()) }
            edit.apply()
        }

        fun of(prefs: SharedPreferences): OverlayLook {
            val base = OverlayLook()
            fun color(name: String, otherwise: Int) = prefs.getInt("color_$name", otherwise)
            return OverlayLook(
                surface = color("surface", base.surface),
                line = color("line", base.line),
                text = color("text", base.text),
                muted = color("muted", base.muted),
                faint = color("faint", base.faint),
                primary = color("primary", base.primary),
                onPrimary = color("onPrimary", base.onPrimary),
                primaryText = color("primaryText", base.primaryText),
                soft = color("soft", base.soft),
            )
        }
    }
}

/** The app's own lyrics font, from Flutter's assets. */
class OverlayFonts(context: Context) {
    val medium: Typeface = load(context, "Medium", Typeface.DEFAULT)
    val bold: Typeface = load(context, "Bold", Typeface.DEFAULT_BOLD)

    private fun load(context: Context, weight: String, otherwise: Typeface) = runCatching {
        Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/NotoSansEthiopic-$weight.ttf")
    }.getOrDefault(otherwise)
}

/** The small round button: Zema's mark in a ring. */
class BubbleView(context: Context, private val look: OverlayLook, private val asks: Boolean) : View(context) {
    private val density = resources.displayMetrics.density
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val mark = context.getDrawable(R.drawable.overlay_mark)?.mutate()?.apply { setTint(look.primaryText) }

    override fun onDraw(canvas: Canvas) {
        val c = width / 2f
        val stroke = 3 * density
        val r = c - stroke
        paint.style = Paint.Style.FILL
        paint.color = look.surface
        canvas.drawCircle(c, c, c, paint)
        paint.shader = LinearGradient(2 * c, 0f, 0f, 2 * c, look.from, look.to, Shader.TileMode.CLAMP)
        canvas.drawCircle(c, c, c, paint)
        paint.shader = null
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = stroke
        paint.strokeCap = Paint.Cap.ROUND
        paint.color = look.primary
        canvas.drawCircle(c, c, r, paint)
        mark?.apply {
            val h = width * 0.42f
            val w = h * intrinsicWidth / intrinsicHeight
            setBounds((c - w / 2).toInt(), (c - h / 2).toInt(), (c + w / 2).toInt(), (c + h / 2).toInt())
            draw(canvas)
        }
        if (asks) {
            paint.style = Paint.Style.FILL
            val dot = 7 * density
            paint.color = look.surface
            canvas.drawCircle(width - dot, dot, dot, paint)
            paint.color = look.primary
            canvas.drawCircle(width - dot, dot, dot - 2 * density, paint)
        }
    }
}
