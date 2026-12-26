package com.tevfik.tiktok_downloader

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import org.json.JSONObject
import java.io.File

/**
 * Downloads what waits in the saved queue (queue_store.py), with or without the
 * app on screen. The queue is on disk, so ending this service at any moment
 * only pauses it.
 */
class DownloadService : Service() {
    companion object {
        private const val ACTION_RUN = "com.tevfik.tiktok_downloader.action.RUN"
        private const val ACTION_PAUSE = "com.tevfik.tiktok_downloader.action.PAUSE"
        private const val ACTION_CANCEL = "com.tevfik.tiktok_downloader.action.CANCEL"
        private const val EXTRA_VIDEO_ID = "video_id"

        // Known to the Python side: see _stop_request in downloader.py.
        private const val PAUSE = "pause"
        private const val CANCEL = "cancel"

        private const val PROGRESS_CHANNEL_ID = "tiktok_downloads"

        // A channel keeps its sound and vibration for good, so there is one for
        // each choice in the settings. Only the one in use exists. The first is
        // from before there was a choice.
        private const val RESULT_CHANNEL_ID = "tiktok_results"
        private val RESULT_CHANNEL_SUFFIXES = listOf("", "_cue", "_sound", "_vibration", "_quiet")

        private const val PROGRESS_NOTIF_ID = 4711
        private const val RESULT_NOTIF_ID = 4712
        private const val TAG = "DownloadService"
        private const val NOTIF_THROTTLE_MS = 500L

        // Longer than any wait between two reports, such as the 10 minutes for
        // the internet to return. Each report starts it again.
        private const val WAKE_LOCK_MS = 15 * 60 * 1000L

        @Volatile
        var isRunning: Boolean = false
            private set

        @Volatile
        private var stopRequest: String? = null

        /** Runs what is waiting in the saved queue, or only [videoId]. */
        @Synchronized
        fun start(context: Context, videoId: String? = null) {
            check(!isRunning) { "Downloads are already running" }
            // Set here and not when the service comes up, so that the app is
            // told the truth if it asks in between.
            isRunning = true
            try {
                val intent = runIntent(context, videoId)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (t: Throwable) {
                isRunning = false
                stopRequest = null
                throw t
            }
        }

        fun pause() = requestStop(PAUSE)

        fun cancel() = requestStop(CANCEL)

        private fun requestStop(how: String) {
            if (isRunning) stopRequest = how
        }

        /** Takes away the "continue" button of a queue that is being replaced. */
        fun dismissResult(context: Context) {
            context.getSystemService(NotificationManager::class.java).cancel(RESULT_NOTIF_ID)
        }

        /** Where videos are kept until they are complete. */
        fun unfinishedFiles(context: Context) = File(context.cacheDir, "downloads")

        private fun runIntent(context: Context, videoId: String?) =
            Intent(context, DownloadService::class.java)
                .setAction(ACTION_RUN)
                .putExtra(EXTRA_VIDEO_ID, videoId)
    }

    // Everything here is used on the main thread, except where noted.
    private val mainHandler = Handler(Looper.getMainLooper())
    private var worker: Thread? = null
    private var latestStartId = 0
    private var outOfTime = false
    private var lastNotifUpdate = 0L // worker thread
    private lateinit var wakeLock: PowerManager.WakeLock
    private lateinit var texts: Context
    private val doneSound: Uri by lazy { Uri.parse("android.resource://$packageName/raw/cue_done") }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        texts = LocalePrefsBridge.localizedContext(this)
        wakeLock = getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "TikTokDownloader::Queue")
            .apply { setReferenceCounted(false) }
        createChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.i(TAG, "onStartCommand action=${intent?.action} flags=$flags working=${worker != null}")
        latestStartId = startId
        when (intent?.action) {
            ACTION_PAUSE -> pause()
            ACTION_CANCEL -> cancel()
            ACTION_RUN -> if (worker == null) run(intent.getStringExtra(EXTRA_VIDEO_ID))
        }
        if (worker == null) stopSelf(startId)
        // Android starts the service again with the same intent if it had to
        // kill the app. A pause or a finished queue ends that.
        return if (intent?.action == ACTION_RUN) START_REDELIVER_INTENT else START_NOT_STICKY
    }

    private fun run(videoId: String?) {
        isRunning = true
        dismissResult(this)
        try {
            ServiceCompat.startForeground(
                this,
                PROGRESS_NOTIF_ID,
                progressNotification(texts.getString(R.string.notif_preparing), null),
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                } else {
                    0
                }
            )
        } catch (t: Throwable) {
            // Android may refuse this while the app is not on screen, for
            // example after it had killed the app.
            Log.w(TAG, "not allowed to run in the background", t)
            isRunning = false
            stopRequest = null
            showResult(texts.getString(R.string.notif_interrupted), canContinue = true)
            return
        }
        renewWakeLock()
        worker = Thread({
            val end = try {
                runQueue(videoId)
            } catch (t: Throwable) {
                Log.e(TAG, "queue run failed", t)
                report(mapOf("videoId" to "", "status" to "error", "error" to t.message))
                null
            }
            mainHandler.post { finish(end) }
        }, "DownloadService-Worker").also { it.start() }
    }

    /** On the worker thread. Returns the closing report of the queue. */
    private fun runQueue(videoId: String?): Map<String, Any?>? {
        val idsFile = File(filesDir, "downloaded_ids.txt")
        // Best-effort: seed the ledger from MediaStore so reinstalls don't re-download.
        if (!idsFile.exists()) {
            val existing = FileStorageHelper.listExistingDownloadedIds(applicationContext)
            if (existing.isNotEmpty()) {
                idsFile.writeText(existing.joinToString("\n") + "\n")
            }
        }

        var end: Map<String, Any?>? = null
        PythonBridge.python(this).getModule("ytdlp_runner").callAttr(
            "run_queue",
            videoId,
            PythonBridge.ffmpegPath(this),
            unfinishedFiles(this).absolutePath,
            idsFile.absolutePath,
            Reporter { event ->
                if (event["status"] == "queue_finished") end = event else report(event)
            },
            StopCheck(),
            FileStorageHelper.PythonBridge(applicationContext)
        )
        return end
    }

    /** On the worker thread. */
    private fun report(event: Map<String, Any?>) {
        renewWakeLock()
        PythonBridge.emitDownloadEvent(event)

        val waitingForNetwork = event["status"] == "waiting_network"
        val now = System.currentTimeMillis()
        if (!waitingForNetwork && now - lastNotifUpdate < NOTIF_THROTTLE_MS) return
        // Always show what comes after the wait.
        lastNotifUpdate = if (waitingForNetwork) 0 else now

        val total = (event["total"] as? Int) ?: return
        val title = texts.getString(
            R.string.notif_downloading, ((event["index"] as? Int) ?: 0) + 1, total
        )
        val text = if (waitingForNetwork) {
            texts.getString(R.string.notif_waiting_network)
        } else {
            event["title"] as String
        }
        val percent = if (waitingForNetwork) null else event["percent"] as Int
        mainHandler.post {
            // Once stopped, this would bring back a notification nobody removes.
            if (worker != null && !outOfTime) {
                notify(PROGRESS_NOTIF_ID, progressNotification(text, percent, title))
            }
        }
    }

    /** The worker is done: let go of everything before the app is told so. */
    private fun finish(end: Map<String, Any?>?) {
        Log.i(TAG, "finished: $end")
        val cancelled = stopRequest == CANCEL
        worker = null
        stopRequest = null
        isRunning = false
        if (wakeLock.isHeld) wakeLock.release()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        if (!cancelled && !MainActivity.isVisible) showResultOf(end)
        PythonBridge.emitDownloadEvent(end ?: mapOf("videoId" to "", "status" to "queue_finished"))
        // Not if another start is already on its way.
        stopSelf(latestStartId)
    }

    /**
     * Android 15 allows a service like this 6 hours a day without the app being
     * opened, and crashes the app if it does not end within seconds after that.
     */
    override fun onTimeout(startId: Int, fgsType: Int) {
        Log.w(TAG, "out of background time")
        outOfTime = true
        pause()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        // The worker, if any, still calls finish().
        if (worker != null) pause()
        super.onDestroy()
    }

    // -- notifications --------------------------------------------------------

    private fun showResultOf(end: Map<String, Any?>?) {
        val waiting = (end?.get("waiting") as? Int) ?: 0
        when {
            // Opening the app is what gives it new background time.
            outOfTime -> showResult(
                texts.getString(R.string.notif_out_of_time, waiting), canContinue = false
            )
            end == null || end["stopReason"] != null -> showResult(
                texts.getString(R.string.notif_stopped), canContinue = false
            )
            waiting > 0 -> showResult(
                texts.getString(R.string.notif_paused, waiting), canContinue = true
            )
            else -> showResult(
                texts.getString(
                    R.string.notif_done, end["completed"], end["skipped"], end["errors"]
                ),
                canContinue = false
            )
        }
    }

    private fun showResult(text: String, canContinue: Boolean) {
        val builder = notification(updateResultChannel(), text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setAutoCancel(true)
            // From Android 8 on, the channel decides about these two.
            .setSound(doneSound.takeIf { LocalePrefsBridge.soundsOn(this) })
            .setVibrate(Cues.DONE_PATTERN.takeIf { LocalePrefsBridge.hapticsOn(this) })
        if (canContinue) {
            val run = runIntent(this, null)
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            val pending = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                PendingIntent.getForegroundService(this, 3, run, flags)
            } else {
                PendingIntent.getService(this, 3, run, flags)
            }
            builder.addAction(0, texts.getString(R.string.notif_continue), pending)
        }
        notify(RESULT_NOTIF_ID, builder.build())
    }

    /** Without [percent] the bar only shows that something is going on. */
    private fun progressNotification(
        text: String,
        percent: Int?,
        title: String = texts.getString(R.string.notif_app_title)
    ): Notification =
        notification(PROGRESS_CHANNEL_ID, text)
            .setContentTitle(title)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setProgress(100, percent ?: 0, percent == null)
            .addAction(0, texts.getString(R.string.notif_pause), serviceButton(1, ACTION_PAUSE))
            .addAction(0, texts.getString(R.string.notif_cancel), serviceButton(2, ACTION_CANCEL))
            .build()

    private fun notification(channelId: String, text: String): NotificationCompat.Builder {
        val openApp = Intent(this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return NotificationCompat.Builder(this, channelId)
            .setContentTitle(texts.getString(R.string.notif_app_title))
            .setContentText(text)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(getColor(R.color.accent))
            .setContentIntent(
                PendingIntent.getActivity(this, 0, openApp, PendingIntent.FLAG_IMMUTABLE)
            )
    }

    private fun serviceButton(requestCode: Int, action: String): PendingIntent =
        PendingIntent.getService(
            this,
            requestCode,
            Intent(this, DownloadService::class.java).setAction(action),
            PendingIntent.FLAG_IMMUTABLE
        )

    private fun notify(id: Int, notification: Notification) {
        getSystemService(NotificationManager::class.java).notify(id, notification)
    }

    private fun createChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val progress = NotificationChannel(
            PROGRESS_CHANNEL_ID,
            texts.getString(R.string.notif_channel_progress),
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            description = texts.getString(R.string.notif_channel_desc)
            setShowBadge(false)
        }
        // For an existing channel this only updates the texts.
        getSystemService(NotificationManager::class.java).createNotificationChannel(progress)
        updateResultChannel()
    }

    /** Returns the channel that sounds and vibrates as chosen in the settings. */
    private fun updateResultChannel(): String {
        val sounds = LocalePrefsBridge.soundsOn(this)
        val haptics = LocalePrefsBridge.hapticsOn(this)
        val id = RESULT_CHANNEL_ID + when {
            sounds && haptics -> "_cue"
            sounds -> "_sound"
            haptics -> "_vibration"
            else -> "_quiet"
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return id
        val manager = getSystemService(NotificationManager::class.java)
        val others = RESULT_CHANNEL_SUFFIXES.map { RESULT_CHANNEL_ID + it } - id
        // Whoever has switched off the one before does not want this one either.
        val importance = others.firstNotNullOfOrNull { manager.getNotificationChannel(it) }
            ?.importance ?: NotificationManager.IMPORTANCE_DEFAULT
        val channel = NotificationChannel(
            id, texts.getString(R.string.notif_channel_result), importance
        ).apply {
            setSound(doneSound.takeIf { sounds }, Cues.NOTIFICATION_SOUND)
            enableVibration(haptics)
            if (haptics) vibrationPattern = Cues.DONE_PATTERN
        }
        manager.createNotificationChannel(channel)
        others.forEach(manager::deleteNotificationChannel)
        return id
    }

    private fun renewWakeLock() {
        wakeLock.acquire(WAKE_LOCK_MS)
    }

    /** Python asks this before each request and while a file comes in. */
    class StopCheck {
        @Suppress("unused")
        fun requested(): String? = stopRequest
    }

    /**
     * Reporter for the Python side. Python calls `report(jsonPayload)` with a
     * JSON-encoded string — see `_emit` in downloader.py. Chaquopy does not
     * auto-convert Python dicts to java.util.Map for loosely typed params, so
     * a string is the unambiguous wire format.
     */
    class Reporter(private val sink: (Map<String, Any?>) -> Unit) {
        @Suppress("unused")
        fun report(payloadJson: String) {
            val json = JSONObject(payloadJson)
            sink(json.keys().asSequence().associateWith { key ->
                json.get(key).takeUnless { it == JSONObject.NULL }
            })
        }
    }
}
