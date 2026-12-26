package com.tevfik.tiktok_downloader

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.webkit.CookieManager
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebStorage
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.ImageButton
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import android.widget.Toast
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat

/**
 * TikTok's own login page. It closes by itself once the user is logged in and
 * answers with the cookies of that session, as "name=value; name=value". The
 * password goes to TikTok only, and nothing of the session stays in the browser.
 */
class LoginActivity : Activity() {
    companion object {
        const val EXTRA_COOKIES = "cookies"

        /** Whether the app itself is dark at the moment. */
        const val EXTRA_DARK = "dark"

        private const val TAG = "LoginActivity"
        private const val SITE = "https://www.tiktok.com/"

        // Straight to the form: the other ways, such as Google, need a browser.
        private const val LOGIN_PAGE = "${SITE}login/phone-or-email/email"
        private const val CHECK_EVERY_MS = 1000L

        /** The cookies of a logged-in session, or null. */
        internal fun sessionOf(cookies: String?): String? =
            cookies?.takeIf { Regex("(^|; )sessionid=[^;]+").containsMatchIn(it) }
    }

    private val handler = Handler(Looper.getMainLooper())
    private val cookies: CookieManager by lazy { CookieManager.getInstance() }
    private lateinit var texts: Context
    private lateinit var address: TextView
    private lateinit var loading: ProgressBar
    private var web: WebView? = null
    private var wasLoggedIn = false

    // The app can be dark on a light phone and the other way round.
    private val isDark by lazy { intent.getBooleanExtra(EXTRA_DARK, true) }
    private val colors: Context by lazy {
        createConfigurationContext(
            Configuration(resources.configuration).apply {
                val night = if (isDark) {
                    Configuration.UI_MODE_NIGHT_YES
                } else {
                    Configuration.UI_MODE_NIGHT_NO
                }
                uiMode = (uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or night
            }
        )
    }

    // The page logs in without loading a new one, so there is no event for it.
    private val checkLogin = object : Runnable {
        override fun run() {
            val session = sessionOf(cookies.getCookie(SITE))
            if (session != null && wasLoggedIn) {
                setResult(RESULT_OK, Intent().putExtra(EXTRA_COOKIES, session))
                finish()
                return
            }
            // Once more, so that cookies set right after the first are there too.
            wasLoggedIn = session != null
            handler.postDelayed(this, CHECK_EVERY_MS)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        texts = LocalePrefsBridge.localizedContext(this)
        val browser = try {
            createBrowser()
        } catch (t: Throwable) {
            // Android's WebView is an app of its own: it can be disabled, or be
            // in the middle of an update.
            Log.e(TAG, "no WebView", t)
            Toast.makeText(this, texts.getString(R.string.login_no_browser), Toast.LENGTH_LONG)
                .show()
            finish()
            return
        }
        web = browser
        val layout = createLayout(browser)
        setContentView(layout)
        colorSystemBars(layout)
        // Not the session of the last time, which would end this at once.
        WebStorage.getInstance().deleteAllData()
        cookies.removeAllCookies {
            browser.loadUrl(LOGIN_PAGE)
            handler.postDelayed(checkLogin, CHECK_EVERY_MS)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        val browser = web
        if (browser != null && browser.canGoBack()) {
            browser.goBack()
        } else {
            @Suppress("DEPRECATION")
            super.onBackPressed()
        }
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        web?.let {
            it.clearCache(true)
            it.destroy()
            cookies.removeAllCookies(null)
            cookies.flush()
            WebStorage.getInstance().deleteAllData()
        }
        super.onDestroy()
    }

    @Suppress("DEPRECATION") // From Android 15 on, the page itself lies under the bars.
    private fun colorSystemBars(layout: View) {
        val bars = WindowCompat.getInsetsController(window, layout)
        window.statusBarColor = colors.getColor(R.color.background)
        bars.isAppearanceLightStatusBars = !isDark
        // Before, the buttons there are always white.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            window.navigationBarColor = colors.getColor(R.color.background)
            bars.isAppearanceLightNavigationBars = !isDark
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun createBrowser() = WebView(this).apply {
        settings.javaScriptEnabled = true
        settings.domStorageEnabled = true
        // TikTok's puzzle against robots comes from another address.
        cookies.setAcceptThirdPartyCookies(this, true)
        webViewClient = object : WebViewClient() {
            // Links into the TikTok app lead nowhere from here.
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest) =
                request.isForMainFrame && request.url.scheme != "https"

            override fun onPageStarted(view: WebView, url: String, favicon: Bitmap?) {
                address.text = Uri.parse(url).host
            }
        }
        webChromeClient = object : WebChromeClient() {
            override fun onProgressChanged(view: WebView, percent: Int) {
                loading.progress = percent
                loading.visibility = if (percent < 100) View.VISIBLE else View.INVISIBLE
            }
        }
    }

    private fun createLayout(browser: WebView): View {
        fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

        val title = TextView(this).apply {
            text = texts.getString(R.string.login_title)
            textSize = 18f
            setTextColor(colors.getColor(R.color.text))
        }
        address = TextView(this).apply {
            textSize = 12f
            setTextColor(colors.getColor(R.color.muted))
        }
        val close = ImageButton(this).apply {
            setImageResource(R.drawable.ic_close)
            setColorFilter(colors.getColor(R.color.text))
            setBackgroundColor(Color.TRANSPARENT)
            contentDescription = texts.getString(R.string.login_close)
            setOnClickListener { finish() }
        }
        val bar = LinearLayout(this).apply {
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(16), dp(8), dp(4), dp(8))
            addView(
                LinearLayout(context).apply {
                    orientation = LinearLayout.VERTICAL
                    addView(title)
                    addView(address)
                },
                LinearLayout.LayoutParams(0, WRAP_CONTENT, 1f)
            )
            addView(close, LinearLayout.LayoutParams(dp(48), dp(48)))
        }
        loading = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            progressTintList = ColorStateList.valueOf(colors.getColor(R.color.accent))
        }
        val hint = TextView(this).apply {
            text = texts.getString(R.string.login_hint)
            textSize = 12f
            setTextColor(colors.getColor(R.color.text))
            setBackgroundColor(colors.getColor(R.color.raised))
            setPadding(dp(16), dp(10), dp(16), dp(10))
        }
        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(colors.getColor(R.color.background))
            addView(bar, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
            addView(loading, LinearLayout.LayoutParams(MATCH_PARENT, dp(3)))
            addView(browser, LinearLayout.LayoutParams(MATCH_PARENT, 0, 1f))
            addView(hint, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
            // Android 15 draws the app under the system bars and the keyboard.
            ViewCompat.setOnApplyWindowInsetsListener(this) { view, insets ->
                val used = insets.getInsets(
                    WindowInsetsCompat.Type.systemBars() or
                        WindowInsetsCompat.Type.displayCutout() or
                        WindowInsetsCompat.Type.ime()
                )
                view.setPadding(used.left, used.top, used.right, used.bottom)
                // The form needs the room beside the keyboard.
                val typing = insets.isVisible(WindowInsetsCompat.Type.ime())
                hint.visibility = if (typing) View.GONE else View.VISIBLE
                WindowInsetsCompat.CONSUMED
            }
        }
    }
}
