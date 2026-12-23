package com.zemaapp.zema

import android.graphics.drawable.GradientDrawable
import androidx.core.graphics.ColorUtils

/**
 * What the floating lyrics are drawn on. The colorful ones are dark enough for
 * white text (4.5:1 or more).
 */
enum class OverlayBackground(private val from: Long = 0, private val to: Long = 0) {
    /** From the palette picked in Zema. */
    ZEMA,
    DUSK(0xFFC2376A, 0xFF7040C4),
    EMBER(0xFFBF3A22, 0xFF861A4A),
    HONEY(0xFF9C5D0A, 0xFF70300F),
    FOREST(0xFF1B7755, 0xFF0F464B),
    OCEAN(0xFF1570AE, 0xFF26358F),
    VIOLET(0xFF6B46D6, 0xFF3A1F8F),
    SLATE(0xFF434B5E, 0xFF2A3040),

    /** Zema's own dark cards. */
    NIGHT,

    /** See-through, over the video or the home screen. */
    CLEAR(0x99000000, 0x99000000);

    val id get() = name.lowercase()

    /** [base], the palette's colors, changed to be read on this background. */
    fun look(base: OverlayLook): OverlayLook {
        if (this == NIGHT) return base.copy(from = base.surface, to = base.glow)
        val ends = if (this == ZEMA) {
            val hsl = FloatArray(3)
            ColorUtils.colorToHSL(base.primary, hsl)
            ColorUtils.HSLToColor(floatArrayOf(hsl[0], 0.6f, 0.42f)) to
                ColorUtils.HSLToColor(floatArrayOf((hsl[0] + 325f) % 360f, 0.65f, 0.24f))
        } else {
            from.toInt() to to.toInt()
        }
        return base.copy(
            from = ends.first,
            to = ends.second,
            line = 0x40FFFFFF,
            text = WHITE,
            muted = 0xCCFFFFFF.toInt(),
            faint = 0x99FFFFFF.toInt(),
            primary = WHITE,
            onPrimary = 0xFF14161C.toInt(),
            primaryText = WHITE,
            shadow = this == CLEAR,
        )
    }

    companion object {
        private const val WHITE = 0xFFFFFFFF.toInt()

        fun of(id: String?) = entries.firstOrNull { it.id == id } ?: ZEMA
    }
}

/** The gradient of a card or a swatch in this look. */
fun OverlayLook.gradient() = GradientDrawable(GradientDrawable.Orientation.TR_BL, intArrayOf(from, to))
