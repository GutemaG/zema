package com.zemaapp.zema

import android.content.Context
import java.io.File
import java.util.Date

/**
 * Keeps the last native crash on the phone, for the listener to add to their
 * feedback (lib/app/crash_log.dart reads it). Nothing is sent by itself. Only
 * error types and places in the code are kept, never messages: those can hold
 * file names or song titles.
 */
object CrashLog {
    /** Matches CrashLog.nativeFile in Dart, in the app's files folder. */
    const val FILE = "last_native_crash.txt"
    private const val MAX_FRAMES = 12

    private var installed = false

    fun install(context: Context) {
        if (installed) return
        installed = true
        val file = File(context.applicationContext.filesDir, FILE)
        val version = runCatching {
            context.packageManager.getPackageInfo(context.packageName, 0).versionName
        }.getOrNull()
        val before = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            runCatching { file.writeText("${Date()} · Zema $version\n${describe(error)}") }
            before?.uncaughtException(thread, error)
        }
    }

    /** [error] and what caused it, the cause closest to the mistake first. */
    fun describe(error: Throwable): String =
        generateSequence(error) { it.cause }.take(5).toList().asReversed().joinToString("\n") { e ->
            (listOf(e.javaClass.name) + e.stackTrace.take(MAX_FRAMES).map { "  at $it" }).joinToString("\n")
        }
}
