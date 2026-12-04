package com.notescan.app

import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Receives PDF / Word files from "Open with" and "Share to": copies the file
 * into the app cache (an email app only gives a temporary content:// link) and
 * hands the path to Flutter over the "notescan/incoming" channel.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null
    private var dartReady = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val c = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "notescan/incoming")
        c.setMethodCallHandler { call, result ->
            if (call.method == "takeInitial") {
                dartReady = true
                result.success(pending)
                pending = null
            } else {
                result.notImplemented()
            }
        }
        channel = c
        handle(intent)
    }

    /** The file address must not be used as an app route (it caused "Page Not Found"). */
    override fun shouldHandleDeeplinking(): Boolean = false

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handle(intent)
    }

    private fun handle(intent: Intent?) {
        if (intent == null) return
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uri: Uri? = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> @Suppress("DEPRECATION") intent.getParcelableExtra(Intent.EXTRA_STREAM)
            else -> null
        }
        if (uri == null) return
        val type = intent.type
        Thread {
            val path = copyToCache(uri, type)
            if (path != null) {
                Handler(Looper.getMainLooper()).post {
                    if (dartReady) channel?.invokeMethod("opened", path) else pending = path
                }
            }
        }.start()
    }

    /** Copies [uri] to cache/incoming/<time>/<name> and returns the path, or null. */
    private fun copyToCache(uri: Uri, mime: String?): String? {
        return try {
            var name = displayName(uri) ?: uri.lastPathSegment ?: "document"
            name = name.substringAfterLast('/').replace(Regex("[\\:*?\"<>|]"), "_")
            val lower = name.lowercase()
            val isPdf = lower.endsWith(".pdf") || mime == "application/pdf"
            val isDocx = lower.endsWith(".docx") ||
                mime == "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            val isPptx = lower.endsWith(".pptx") ||
                mime == "application/vnd.openxmlformats-officedocument.presentationml.presentation"
            if (!isPdf && !isDocx && !isPptx) return null
            if (isPdf && !lower.endsWith(".pdf")) name += ".pdf"
            if (isDocx && !lower.endsWith(".docx")) name += ".docx"
            if (isPptx && !lower.endsWith(".pptx")) name += ".pptx"
            val dir = File(cacheDir, "incoming/" + System.currentTimeMillis())
            dir.mkdirs()
            val out = File(dir, name)
            contentResolver.openInputStream(uri)?.use { input ->
                out.outputStream().use { input.copyTo(it) }
            } ?: return null
            out.absolutePath
        } catch (e: Exception) {
            null
        }
    }

    private fun displayName(uri: Uri): String? {
        if (uri.scheme != "content") return null
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(0) else null
            }
        } catch (e: Exception) {
            null
        }
    }
}
