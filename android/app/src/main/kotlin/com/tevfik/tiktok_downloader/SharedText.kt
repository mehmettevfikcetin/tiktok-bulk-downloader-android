package com.tevfik.tiktok_downloader

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/**
 * What other apps share with this one, such as a link from TikTok. A text that
 * arrives before the app is ready for it waits. Used on the main thread only.
 */
object SharedText {
    private const val CHANNEL = "com.tevfik.tiktok_downloader/shared_text"

    private var sink: EventChannel.EventSink? = null
    private var waiting: String? = null

    fun offer(text: String) {
        waiting = text
        deliver()
    }

    fun register(flutterEngine: FlutterEngine) {
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sink = events
                    deliver()
                }

                override fun onCancel(arguments: Any?) = unregister()
            })
    }

    /** The app window is gone: keep what comes from now on for the next one. */
    fun unregister() {
        sink = null
    }

    private fun deliver() {
        val text = waiting ?: return
        val target = sink ?: return
        waiting = null
        target.success(text)
    }
}

/**
 * The entry in the share sheet. It has no window: it hands the text over and
 * opens the app. MainActivity cannot take its place, since Android would start
 * a second one inside the app that shares.
 */
class ShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.let { SharedText.offer(it.toString()) }
        startActivity(
            Intent(this, MainActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            )
        )
        finish()
    }
}
