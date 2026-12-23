package com.zemaapp.zema

import android.app.Application
import android.content.Context
import android.view.WindowManager
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowSettings
import org.robolectric.shadows.ShadowWindowManagerImpl

@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class, sdk = [34])
class LyricsOverlayTest {
    private val context: Context get() = RuntimeEnvironment.getApplication()
    private val sheet = LyricsSheet.of(
        mapOf(
            "key" to "song",
            "source" to "com.google.android.youtube",
            "title" to "Title",
            "lines" to listOf(mapOf("atMs" to 0, "text" to "one"), mapOf("atMs" to 5000, "text" to "two")),
        ),
    )!!

    private fun windows(): Int {
        val manager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        return (shadowOf(manager) as ShadowWindowManagerImpl).views.size
    }

    @After
    fun reset() {
        LyricsOverlay.hide()
        LyricsOverlay.setAppInFront(false)
    }

    // One test: the overlay is one object for the whole process, and the first
    // part needs it untouched.
    @Test
    fun `it survives Zema opening first, then steps aside and comes back`() {
        // The release that crashed on every start: Zema in front before any
        // lyrics had floated.
        LyricsOverlay.setAppInFront(true)
        LyricsOverlay.hide()
        LyricsOverlay.setAppInFront(false)

        ShadowSettings.setCanDrawOverlays(false)
        assertFalse(LyricsOverlay.show(context, sheet, null))

        ShadowSettings.setCanDrawOverlays(true)
        for (mode in LyricsOverlay.Mode.entries) {
            assertTrue(LyricsOverlay.show(context, sheet, mode))
            assertEquals("$mode shows", 1, windows())
        }
        LyricsOverlay.setAppInFront(true)
        assertEquals("Zema in front", 0, windows())
        LyricsOverlay.setAppInFront(false)
        assertEquals("back in the other app", 1, windows())
        LyricsOverlay.hide()
        assertEquals("hidden", 0, windows())
    }
}
