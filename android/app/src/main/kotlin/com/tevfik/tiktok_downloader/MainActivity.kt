package com.tevfik.tiktok_downloader

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        /** Whether the user can see what the app itself shows. */
        @Volatile
        var isVisible = false
            private set

        private const val LOGIN_CHANNEL = "com.tevfik.tiktok_downloader/login"
        private const val LOGIN_REQUEST = 4713
    }

    private var loginAnswer: MethodChannel.Result? = null
    private var device: DeviceBridge? = null

    override fun onStart() {
        super.onStart()
        isVisible = true
        AppUpdater.onVisible(this)
    }

    override fun onStop() {
        isVisible = false
        super.onStop()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PythonBridge.register(flutterEngine, applicationContext)
        LocalePrefsBridge.register(flutterEngine, applicationContext)
        SharedText.register(flutterEngine)
        AppUpdater.register(flutterEngine, applicationContext)
        device = DeviceBridge(flutterEngine, this)
        // "login" answers with the cookies of the new session, or null when the
        // user closed the page.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOGIN_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "login") {
                    loginAnswer?.success(null)
                    loginAnswer = result
                    val page = Intent(this, LoginActivity::class.java)
                        .putExtra(LoginActivity.EXTRA_DARK, call.argument<Boolean>("dark") != false)
                    startActivityForResult(page, LOGIN_REQUEST)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        SharedText.unregister()
        device?.release()
        device = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == LOGIN_REQUEST) {
            loginAnswer?.success(data?.getStringExtra(LoginActivity.EXTRA_COOKIES))
            loginAnswer = null
        } else {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }
}
