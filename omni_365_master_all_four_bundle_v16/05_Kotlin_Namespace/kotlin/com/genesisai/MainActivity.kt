package com.genesisai

import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.appcompat.app.AppCompatActivity

/**
 * GenesisObservatory MainActivity wired to OmniNamespaceVerifier.verifyStartupNamespace()
 * and NativeEngine.isNamespaceVerified() at launch (100% ASCII-7 == plain UTF-8).
 */
class MainActivity : AppCompatActivity() {

    private lateinit var webView: WebView
    private var startupNamespaceOk: Boolean = false

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Verify unified com.genesisai namespace & 18/28-bit zero-sum closure at startup
        startupNamespaceOk = OmniNamespaceVerifier.verifyStartupNamespace()
        val nativeOk = NativeEngine.isNamespaceVerified()
        if (!startupNamespaceOk || !nativeOk) {
            throw IllegalStateException("GenesisObservatory namespace verification failed at startup")
        }

        webView = WebView(this)
        val settings: WebSettings = webView.settings
        settings.javaScriptEnabled = true
        settings.domStorageEnabled = true
        settings.allowFileAccess = true

        webView.addJavascriptInterface(GenesisOmniBridge(), "GenesisOmniBridge")
        webView.webViewClient = WebViewClient()
        webView.loadUrl("file:///android_asset/index.html")
        setContentView(webView)
    }

    inner class GenesisOmniBridge {
        @JavascriptInterface
        fun isNamespaceVerified(): Boolean = startupNamespaceOk && NativeEngine.isNamespaceVerified()

        @JavascriptInterface
        fun verifyNamespace(): String {
            val ok = OmniNamespaceVerifier.verifyStartupNamespace()
            return if (ok) {
                "VERIFIED: com.genesisai | ASCII-7==UTF-8 | 18b/28b Delta=0"
            } else {
                "FAILED: namespace closure check"
            }
        }

        @JavascriptInterface
        fun runRadialCycle(a: Double, b: Double, c: Double, d: Double): Double {
            return NativeEngine.runRadialCycle(doubleArrayOf(a, b, c, d))
        }
    }
}
