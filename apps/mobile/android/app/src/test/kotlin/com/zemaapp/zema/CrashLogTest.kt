package com.zemaapp.zema

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CrashLogTest {
    @Test
    fun `it keeps the types and places, never the messages`() {
        val cause = IllegalStateException("/storage/My private song.mp3")
        val text = CrashLog.describe(RuntimeException("secret", cause))
        assertTrue(text.startsWith("java.lang.IllegalStateException\n  at com.zemaapp.zema.CrashLogTest"))
        assertTrue(text.contains("java.lang.RuntimeException"))
        assertFalse(text.contains("private"))
        assertFalse(text.contains("secret"))
    }
}
