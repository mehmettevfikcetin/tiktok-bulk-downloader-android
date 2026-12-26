package com.tevfik.tiktok_downloader

import android.app.Activity
import android.app.DownloadManager
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * What the app asks of the device around it: sounds and vibration, and other
 * apps that show the saved files. Answers with whether that worked.
 */
class DeviceBridge(flutterEngine: FlutterEngine, private val activity: Activity) {
    companion object {
        private const val CHANNEL = "com.tevfik.tiktok_downloader/device"
        private const val TAG = "DeviceBridge"
    }

    private val cues = Cues(activity.applicationContext)
    private val executor = Executors.newSingleThreadExecutor()

    init {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        // In the background the notification makes the sound.
                        if (MainActivity.isVisible) {
                            cues.play(
                                call.argument<String>("cue") ?: "",
                                sound = call.argument<Boolean>("sound") == true,
                                haptic = call.argument<Boolean>("haptic") == true
                            )
                        }
                        result.success(true)
                    }
                    "openVideo" -> {
                        val id = call.argument<String>("id") ?: ""
                        // Looking through many thousand files takes a moment.
                        executor.execute {
                            val file = FileStorageHelper.findSaved(activity, id)
                            activity.runOnUiThread {
                                result.success(file != null && open(viewFile(file)))
                            }
                        }
                    }
                    "openDownloads" -> result.success(
                        open(viewFolder()) || open(Intent(DownloadManager.ACTION_VIEW_DOWNLOADS))
                    )
                    else -> result.notImplemented()
                }
            }
    }

    fun release() {
        cues.release()
        executor.shutdown()
    }

    private fun viewFile(file: Uri) =
        Intent(Intent.ACTION_VIEW)
            .setDataAndType(file, activity.contentResolver.getType(file))
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)

    private fun viewFolder() =
        Intent(Intent.ACTION_VIEW).setDataAndType(
            DocumentsContract.buildDocumentUri(
                "com.android.externalstorage.documents", "primary:${FileStorageHelper.FOLDER}"
            ),
            DocumentsContract.Document.MIME_TYPE_DIR
        )

    private fun open(intent: Intent): Boolean =
        try {
            activity.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            true
        } catch (t: Exception) {
            // No app for it, or one that does not let others in.
            Log.i(TAG, "cannot open $intent: $t")
            false
        }
}
