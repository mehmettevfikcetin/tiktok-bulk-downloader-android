package com.tevfik.tiktok_downloader

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.chaquo.python.PyObject
import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

object PythonBridge {
    private const val CHANNEL = "com.tevfik.tiktok_downloader/python"
    private const val PROGRESS_CHANNEL = "com.tevfik.tiktok_downloader/link_progress"
    private const val DOWNLOAD_PROGRESS_CHANNEL =
        "com.tevfik.tiktok_downloader/download_progress"
    private const val TAG = "PythonBridge"
    private val executor = Executors.newSingleThreadExecutor()

    // Apart, because fetching a long list keeps the other one busy for minutes.
    private val queueExecutor = Executors.newSingleThreadExecutor()

    // So that looking for a newer yt-dlp keeps nobody waiting.
    private val engineExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var progressSink: EventChannel.EventSink? = null

    @Volatile
    private var downloadProgressSink: EventChannel.EventSink? = null

    /**
     * Python tells it how many videos of a list were found so far, or -1 when
     * it has to look for a newer yt-dlp first.
     */
    class ProgressReporter {
        @Suppress("unused")
        fun report(count: Int) {
            val sink = progressSink ?: return
            mainHandler.post {
                try {
                    sink.success(count)
                } catch (t: Throwable) {
                    Log.w(TAG, "progress sink failed: ${t.message}")
                }
            }
        }
    }

    fun emitDownloadEvent(event: Map<String, Any?>) {
        val sink = downloadProgressSink ?: return
        mainHandler.post {
            try {
                sink.success(event)
            } catch (t: Throwable) {
                Log.w(TAG, "download sink failed: ${t.message}")
            }
        }
    }

    /** The download service may need Python without the app having been opened. */
    @Synchronized
    fun python(context: Context): Python {
        if (!Python.isStarted()) {
            Python.start(AndroidPlatform(context.applicationContext))
        }
        return Python.getInstance()
    }

    fun ffmpegPath(context: Context) =
        "${context.applicationInfo.nativeLibraryDir}/libffmpeg.so"

    fun register(flutterEngine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        python(appContext)
        // Loading yt-dlp takes seconds: done now, the first link need not wait.
        executor.execute {
            try {
                val runner = Python.getInstance().getModule("ytdlp_runner")
                engineExecutor.execute {
                    try {
                        runner.callAttr("update_engine_if_due")
                    } catch (t: Throwable) {
                        Log.w(TAG, "looking for a newer yt-dlp failed", t)
                    }
                }
            } catch (t: Throwable) {
                Log.e(TAG, "yt-dlp does not load", t)
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, PROGRESS_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    progressSink = events
                }

                override fun onCancel(arguments: Any?) {
                    progressSink = null
                }
            })

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOAD_PROGRESS_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    downloadProgressSink = events
                }

                override fun onCancel(arguments: Any?) {
                    downloadProgressSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getYtdlpVersion" -> runOnExecutor(result) {
                        Python.getInstance()
                            .getModule("ytdlp_runner")
                            .callAttr("get_ytdlp_version")
                            .toString()
                    }
                    // Answers with the version to be used after a restart, or
                    // null when the current one is the latest.
                    "updateEngine" -> runOnExecutor(result) {
                        Python.getInstance()
                            .getModule("ytdlp_runner")
                            .callAttr("update_engine")
                            ?.toString()
                    }
                    "restartApp" -> {
                        if (DownloadService.isRunning) {
                            result.error("BUSY", "Downloads are running", null)
                        } else {
                            restartApp(appContext)
                        }
                    }
                    "setCookiePath" -> {
                        val path = call.argument<String>("path")
                        if (path == null) {
                            result.error(
                                "BAD_ARGS",
                                "path is required",
                                null
                            )
                        } else {
                            runOnExecutor(result) {
                                Python.getInstance()
                                    .getModule("ytdlp_runner")
                                    .callAttr("set_cookie_path", path)
                                    .toString()
                            }
                        }
                    }
                    "fetchLinks" -> {
                        val url = call.argument<String>("url")
                        if (url == null) {
                            result.error("BAD_ARGS", "url is required", null)
                        } else {
                            // The list is about to be replaced.
                            DownloadService.dismissResult(appContext)
                            runOnExecutor(result) {
                                Python.getInstance()
                                    .getModule("ytdlp_runner")
                                    .callAttr("fetch_links", url, ProgressReporter())
                                    .toString()
                            }
                        }
                    }
                    // The saved list with its results, and whether it is
                    // being downloaded at the moment. The first time that a
                    // window asks, a list that is over is dropped, unless it
                    // was open just now, before an update.
                    "loadQueue" -> runOnExecutor(result, queueExecutor) {
                        val running = DownloadService.isRunning
                        val opening = call.argument<Boolean>("opening") == true &&
                            !AppUpdater.takeKeepList(appContext)
                        mapOf(
                            "running" to running,
                            "queue" to queueStore().callAttr("load", opening, running).toString()
                        )
                    }
                    "startDownloads" -> {
                        val ids = call.argument<List<String>>("ids")
                        if (ids == null) {
                            result.error("BAD_ARGS", "ids are required", null)
                        } else {
                            val quality = call.argument<Int>("quality")
                            startQueue(result, appContext) {
                                it.callAttr("start", ids.toTypedArray(), quality)
                            }
                        }
                    }
                    "resumeDownloads" -> startQueue(result, appContext) {
                        it.callAttr("resume")
                    }
                    "retryFailedDownloads" -> startQueue(result, appContext) {
                        it.callAttr("retry_failed")
                    }
                    "retryDownload" -> {
                        val id = call.argument<String>("id")
                        if (id == null) {
                            result.error("BAD_ARGS", "id is required", null)
                        } else {
                            ifItCanSave(result, appContext) {
                                runOnExecutor(result, queueExecutor) {
                                    DownloadService.start(appContext, id)
                                }
                            }
                        }
                    }
                    "pauseDownloads" -> {
                        DownloadService.pause()
                        result.success(null)
                    }
                    "cancelDownloads" -> runOnExecutor(result, queueExecutor) {
                        if (DownloadService.isRunning) {
                            DownloadService.cancel()
                        } else {
                            DownloadService.dismissResult(appContext)
                            queueStore().callAttr("cancel")
                            DownloadService.unfinishedFiles(appContext).deleteRecursively()
                        }
                    }
                    "clearQueue" -> runOnExecutor(result, queueExecutor) {
                        check(!DownloadService.isRunning) { "Downloads are running" }
                        DownloadService.dismissResult(appContext)
                        queueStore().callAttr("clear")
                        DownloadService.unfinishedFiles(appContext).deleteRecursively()
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun queueStore(): PyObject =
        Python.getInstance().getModule("queue_store").callAttr("default")

    /** Lets [choose] decide which videos wait, and downloads those. */
    private fun startQueue(
        result: MethodChannel.Result,
        context: Context,
        choose: (PyObject) -> Unit
    ) = ifItCanSave(result, context) {
        runOnExecutor(result, queueExecutor) {
            check(!DownloadService.isRunning) { "Downloads are already running" }
            choose(queueStore())
            DownloadService.start(context)
        }
    }

    /** The app asks for the permission and tries again when it gets this error. */
    private fun ifItCanSave(result: MethodChannel.Result, context: Context, block: () -> Unit) {
        if (FileStorageHelper.canSave(context)) {
            block()
        } else {
            result.error("NO_STORAGE", "The storage permission is missing", null)
        }
    }

    /** Python cannot swap a loaded module, so a new engine needs a new process. */
    private fun restartApp(ctx: Context) {
        ctx.startActivity(
            Intent.makeRestartActivityTask(ComponentName(ctx, MainActivity::class.java))
        )
        Runtime.getRuntime().exit(0)
    }

    private fun runOnExecutor(
        result: MethodChannel.Result,
        on: ExecutorService = executor,
        block: () -> Any?
    ) {
        on.execute {
            try {
                val value = block().takeUnless { it == Unit }
                mainHandler.post { result.success(value) }
            } catch (t: Throwable) {
                val stack = t.stackTraceToString()
                mainHandler.post {
                    result.error("PYTHON_ERROR", t.message ?: "Unknown Python error", stack)
                }
            }
        }
    }
}
