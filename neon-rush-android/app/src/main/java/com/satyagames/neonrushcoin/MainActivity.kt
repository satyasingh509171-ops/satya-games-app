package com.satyagames.neonrushcoin

import android.annotation.SuppressLint
import android.app.Activity
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.LinearLayout
import com.google.android.gms.ads.AdRequest
import com.google.android.gms.ads.AdSize
import com.google.android.gms.ads.AdView
import com.google.android.gms.ads.LoadAdError
import com.google.android.gms.ads.MobileAds
import com.google.android.gms.ads.interstitial.InterstitialAd
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback
import com.google.android.gms.ads.rewarded.RewardedAd
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback

class MainActivity : Activity() {
    private lateinit var webView: WebView
    private var banner: AdView? = null
    private var interstitial: InterstitialAd? = null
    private var rewarded: RewardedAd? = null

    companion object {
        // Google-provided test ad unit IDs. Do not replace with live IDs during testing.
        private const val TEST_BANNER = "ca-app-pub-3940256099942544/6300978111"
        private const val TEST_INTERSTITIAL = "ca-app-pub-3940256099942544/1033173712"
        private const val TEST_REWARDED = "ca-app-pub-3940256099942544/5224354917"
    }

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(android.graphics.Color.rgb(8, 20, 38))
        }
        webView = WebView(this).apply {
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.allowFileAccess = true
            webViewClient = WebViewClient()
            webChromeClient = WebChromeClient()
            addJavascriptInterface(AdsBridge(), "AndroidAds")
        }
        root.addView(webView, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f
        ))

        banner = AdView(this).apply {
            adUnitId = TEST_BANNER
            val widthDp = (resources.displayMetrics.widthPixels / resources.displayMetrics.density).toInt()
            setAdSize(AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(this@MainActivity, widthDp))
        }
        root.addView(banner, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
        ))
        setContentView(root)

        MobileAds.initialize(this) {
            runOnUiThread {
                banner?.loadAd(AdRequest.Builder().build())
                loadInterstitial()
                loadRewarded()
            }
        }
        webView.loadUrl("file:///android_asset/index.html")
    }

    private fun loadInterstitial() {
        InterstitialAd.load(this, TEST_INTERSTITIAL, AdRequest.Builder().build(),
            object : InterstitialAdLoadCallback() {
                override fun onAdLoaded(ad: InterstitialAd) { interstitial = ad }
                override fun onAdFailedToLoad(error: LoadAdError) { interstitial = null }
            })
    }

    private fun loadRewarded() {
        RewardedAd.load(this, TEST_REWARDED, AdRequest.Builder().build(),
            object : RewardedAdLoadCallback() {
                override fun onAdLoaded(ad: RewardedAd) { rewarded = ad }
                override fun onAdFailedToLoad(error: LoadAdError) { rewarded = null }
            })
    }

    private inner class AdsBridge {
        @JavascriptInterface fun showInterstitialAd() {
            runOnUiThread {
                val ad = interstitial ?: return@runOnUiThread
                interstitial = null
                ad.show(this@MainActivity)
                loadInterstitial()
            }
        }

        @JavascriptInterface fun showInterstitial() = showInterstitialAd()

        @JavascriptInterface fun showRewardedAd() {
            runOnUiThread {
                val ad = rewarded
                if (ad == null) {
                    webView.evaluateJavascript(
                        "document.getElementById('overlayText').textContent='Reward ad is not ready yet. Try again shortly.';", null
                    )
                    loadRewarded()
                    return@runOnUiThread
                }
                rewarded = null
                ad.show(this@MainActivity) {
                    webView.evaluateJavascript(
                        "window.onRewardedAdEarned && window.onRewardedAdEarned();", null
                    )
                    loadRewarded()
                }
            }
        }
    }

    override fun onDestroy() {
        banner?.destroy()
        webView.destroy()
        super.onDestroy()
    }
}
