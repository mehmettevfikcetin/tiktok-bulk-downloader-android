package com.tevfik.tiktok_downloader

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Puts a new version of the app in the place of this one, and lets the user go
 * on where they were.
 *
 * Android keeps everything the app has stored, and refuses a version that is
 * signed with another key. From Android 12 on, an app may update itself without
 * a further question. Before that, and where a phone does not go along with it,
 * Android's own installer asks the user.
 */
object AppUpdater {
    private const val CHANNEL = "com.tevfik.tiktok_downloader/update"
    private const val EXTRA_APK = "apk"
    private const val TAG = "AppUpdater"

    // Written before the app ends, read by the new version.
    private const val PREFS = "update"
    private const val KEY_BEGUN = "begun"
    private const val KEY_DOWNLOADING = "downloading"
    private const val KEY_SILENT = "silent"
    private const val KEY_KEEP_LIST = "keep_list"

    private const val NOTIF_CHANNEL_ID = "app_update"
    private const val NOTIF_ID = 4714

    // How long the user may take to answer the installer.
    private const val VALID_MS = 60 * 60 * 1000L

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    // Both are used on the main thread.

    /** The silent installation that Android has not answered yet. */
    private var sessionId = -1

    /** Waits for the app to be on screen. */
    private var installer: Intent? = null

    fun register(flutterEngine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "mayInstall" -> result.success(mayInstall(appContext))
                    "isInstalling" -> result.success(sessionId != -1)
                    // Answers when the installation is on its way.
                    "install" -> install(appContext, File(call.argument<String>("path") ?: ""), result)
                    else -> result.notImplemented()
                }
            }
    }

    /** Before Android 8 there is one switch for all apps, and the installer minds it. */
    private fun mayInstall(context: Context) =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            context.packageManager.canRequestPackageInstalls()

    private fun install(context: Context, apk: File, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            answer(result) { openInstaller(context, apk) }
            return
        }
        remember(context, silent = true)
        // Copying the file takes a moment.
        executor.execute {
            val session = try {
                installSilently(context, apk)
            } catch (t: Exception) {
                Log.w(TAG, "a silent update is not possible", t)
                null
            }
            mainHandler.post {
                answer(result) {
                    if (session == null) {
                        sessionId = -1
                        openInstaller(context, apk)
                    }
                }
            }
        }
    }

    private fun answer(result: MethodChannel.Result, block: () -> Unit) {
        try {
            block()
            result.success(null)
        } catch (t: Exception) {
            Log.e(TAG, "the installation cannot be opened", t)
            result.error("NO_INSTALLER", t.message, null)
        }
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun installSilently(context: Context, apk: File): Int {
        val installer = context.packageManager.packageInstaller
        // Left from a try that came to nothing.
        installer.mySessions.forEach { installer.abandonSession(it.sessionId) }
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(context.packageName)
        params.setSize(apk.length())
        params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        val id = installer.createSession(params)
        try {
            installer.openSession(id).use { session ->
                session.openWrite("app", 0, apk.length()).use { out ->
                    apk.inputStream().use { it.copyTo(out) }
                    session.fsync(out)
                }
                val report = Intent(context, UpdateReceiver::class.java)
                    .putExtra(EXTRA_APK, apk.path)
                mainHandler.post { sessionId = id }
                session.commit(
                    // Android adds to it what has become of the installation.
                    PendingIntent.getBroadcast(
                        context, id, report,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                    ).intentSender
                )
            }
        } catch (t: Exception) {
            installer.abandonSession(id)
            throw t
        }
        return id
    }

    /** What has become of the silent installation. Success ends the app first. */
    fun onReport(context: Context, report: Intent) {
        val status = report.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        val message = report.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
        Log.i(TAG, "installation: status $status, $message")
        val id = report.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        if (status == PackageInstaller.STATUS_SUCCESS || id != sessionId) return
        sessionId = -1
        if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            // The phone wants to ask after all. The installer does that better:
            // it can open the new version afterwards.
            try {
                context.packageManager.packageInstaller.abandonSession(id)
            } catch (t: Exception) {
                Log.w(TAG, "cannot abandon session $id", t)
            }
        }
        try {
            openInstaller(context, File(report.getStringExtra(EXTRA_APK) ?: return))
        } catch (t: Exception) {
            Log.e(TAG, "the installer cannot be opened", t)
        }
    }

    /** Lets Android ask the user, at once or when the app is on screen again. */
    private fun openInstaller(context: Context, apk: File) {
        remember(context, silent = false)
        val file = FileProvider.getUriForFile(context, "${context.packageName}.update", apk)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(file, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        if (MainActivity.isVisible) context.startActivity(intent) else installer = intent
    }

    /** The app is on screen. */
    fun onVisible(context: Context) {
        context.getSystemService(NotificationManager::class.java).cancel(NOTIF_ID)
        val intent = installer ?: return
        installer = null
        try {
            context.startActivity(intent)
        } catch (t: Exception) {
            Log.e(TAG, "the installer cannot be opened", t)
        }
    }

    // -- after the update -----------------------------------------------------

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** Waits for the disk: the app may end at any moment. */
    private fun remember(context: Context, silent: Boolean) {
        prefs(context).edit()
            .putLong(KEY_BEGUN, System.currentTimeMillis())
            .putBoolean(KEY_DOWNLOADING, DownloadService.isRunning)
            .putBoolean(KEY_SILENT, silent)
            .commit()
    }

    /** Runs in the new version, which Android starts for this. */
    fun onReplaced(context: Context) {
        File(context.cacheDir, "update").deleteRecursively()
        val prefs = prefs(context)
        val age = System.currentTimeMillis() - prefs.getLong(KEY_BEGUN, 0)
        val downloading = prefs.getBoolean(KEY_DOWNLOADING, false)
        val silent = prefs.getBoolean(KEY_SILENT, false)
        prefs.edit().clear().commit()
        Log.i(TAG, "updated: begun $age ms ago, silent=$silent, downloading=$downloading")
        // Installed in another way, or without the user having the app in mind.
        if (age !in 0..VALID_MS) return
        prefs.edit().putBoolean(KEY_KEEP_LIST, true).commit()
        if (downloading) {
            try {
                DownloadService.start(context)
            } catch (t: Exception) {
                Log.w(TAG, "the downloads cannot go on by themselves", t)
            }
        }
        // The installer has a button that opens the app.
        if (silent) comeBack(context)
    }

    /**
     * Opens the app again. Android usually wants a tap for that, so there is a
     * notification to tap on; it goes when the app is on screen.
     */
    private fun comeBack(context: Context) {
        val app = Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val texts = LocalePrefsBridge.localizedContext(context)
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // High, so that it shows by itself; the user is waiting for it.
            manager.createNotificationChannel(
                NotificationChannel(
                    NOTIF_CHANNEL_ID,
                    texts.getString(R.string.notif_channel_update),
                    NotificationManager.IMPORTANCE_HIGH
                ).apply { setSound(null, null) }
            )
        }
        val version = context.packageManager.getPackageInfo(context.packageName, 0).versionName
        manager.notify(
            NOTIF_ID,
            NotificationCompat.Builder(context, NOTIF_CHANNEL_ID)
                .setContentTitle(texts.getString(R.string.notif_updated, version))
                .setContentText(texts.getString(R.string.notif_updated_sub))
                .setSmallIcon(R.drawable.ic_notification)
                .setColor(context.getColor(R.color.accent))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .setContentIntent(
                    PendingIntent.getActivity(context, 0, app, PendingIntent.FLAG_IMMUTABLE)
                )
                .build()
        )
        // Where it is not allowed, nothing happens.
        context.startActivity(app)
    }

    /**
     * Whether the app was just updated and shall show its list as it was, even
     * one that is over. True only once.
     */
    fun takeKeepList(context: Context): Boolean {
        val keep = prefs(context).getBoolean(KEY_KEEP_LIST, false)
        if (keep) prefs(context).edit().remove(KEY_KEEP_LIST).apply()
        return keep
    }
}

/** Android tells it about the installation, and the new version that it is there. */
class UpdateReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            AppUpdater.onReplaced(context)
        } else {
            AppUpdater.onReport(context, intent)
        }
    }
}

/** Shows the installer the downloaded version, and nothing else. */
class UpdateFileProvider : FileProvider()
