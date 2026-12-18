package com.amrbarzani.youtubefastpc

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.Switch
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import java.io.ByteArrayInputStream

class MainActivity : AppCompatActivity() {

    private lateinit var webView: WebView
    private lateinit var drawer: ScrollView
    private lateinit var netBadge: TextView
    private lateinit var statsText: TextView
    private var adsBlocked = 0

    private val prefs by lazy { getSharedPreferences("ytfpc_v103_plus", Context.MODE_PRIVATE) }
    private var adBypassOn: Boolean get() = prefs.getBoolean("adBypassOn", true); set(v) = prefs.edit().putBoolean("adBypassOn", v).apply()
    private var auto4K: Boolean get() = prefs.getBoolean("auto4K", true); set(v) = prefs.edit().putBoolean("auto4K", v).apply()
    private var plusBgAudio: Boolean get() = prefs.getBoolean("plusBgAudio", true); set(v) = prefs.edit().putBoolean("plusBgAudio", v).apply()
    private var potatoMode: Boolean get() = prefs.getBoolean("potatoMode", false); set(v) = prefs.edit().putBoolean("potatoMode", v).apply()
    private var hideShorts: Boolean get() = prefs.getBoolean("hideShorts", false); set(v) = prefs.edit().putBoolean("hideShorts", v).apply()
    private var hideComments: Boolean get() = prefs.getBoolean("hideComments", false); set(v) = prefs.edit().putBoolean("hideComments", v).apply()
    private var focusMode: Boolean get() = prefs.getBoolean("focusMode", false); set(v) = prefs.edit().putBoolean("focusMode", v).apply()
    private var pcMode: Boolean get() = prefs.getBoolean("pcMode", true); set(v) = prefs.edit().putBoolean("pcMode", v).apply()

    private val pcUA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"
    private val mobileUA = "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Mobile Safari/537.36"

    private fun dp(value: Int): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value.toFloat(), resources.displayMetrics).toInt()

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = FrameLayout(this).apply { setBackgroundColor(Color.BLACK) }

        webView = WebView(this).apply {
            setBackgroundColor(Color.BLACK)
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.databaseEnabled = true
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN_MR1) {
                settings.mediaPlaybackRequiresUserGesture = false
            }
            settings.useWideViewPort = true
            settings.loadWithOverviewMode = true
            settings.setSupportZoom(true)
            settings.builtInZoomControls = true
            settings.displayZoomControls = false
            settings.cacheMode = if (potatoMode) WebSettings.LOAD_CACHE_ELSE_NETWORK else WebSettings.LOAD_DEFAULT
            settings.userAgentString = if (pcMode) pcUA else mobileUA

            webChromeClient = WebChromeClient()
            webViewClient = object : WebViewClient() {
                override fun shouldInterceptRequest(view: WebView?, request: WebResourceRequest?): WebResourceResponse? {
                    val url = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                        request?.url?.toString().orEmpty()
                    } else ""
                    if (adBypassOn && isAdEndpoint(url)) {
                        adsBlocked++
                        runOnUiThread { updateStats() }
                        return WebResourceResponse("text/plain", "UTF-8", ByteArrayInputStream(ByteArray(0)))
                    }
                    return super.shouldInterceptRequest(view, request)
                }

                override fun onPageFinished(view: WebView?, url: String?) {
                    super.onPageFinished(view, url)
                    injectPlusJS()
                    updateNetBadge()
                }
            }
        }
        root.addView(webView, FrameLayout.LayoutParams(-1, -1))

        netBadge = TextView(this).apply {
            textSize = 10f
            setTextColor(Color.WHITE)
            setPadding(dp(10), dp(4), dp(10), dp(4))
            background = box("#120A1C", "#FF1034", dp(12).toFloat())
        }
        root.addView(netBadge, FrameLayout.LayoutParams(-2, -2).apply {
            gravity = Gravity.TOP or Gravity.END
            setMargins(0, dp(12), dp(12), 0)
        })

        // Responsive menu size: fits old small phones AND large tablets/iPad layouts
        val dm = resources.displayMetrics
        val menuW = minOf((dm.widthPixels * 0.86f).toInt(), dp(360))
        val menuH = minOf((dm.heightPixels * 0.72f).toInt(), dp(480))
        drawer = buildDrawer()
        root.addView(drawer, FrameLayout.LayoutParams(menuW, menuH).apply {
            gravity = Gravity.CENTER
        })

        val fab = Button(this).apply {
            text = "PLUS"
            setTextColor(Color.WHITE)
            textSize = 11f
            setPadding(0, 0, 0, 0)
            background = box("#100818", "#FF1034", dp(20).toFloat())
            setOnClickListener {
                drawer.visibility = if (drawer.visibility == View.VISIBLE) View.GONE else View.VISIBLE
                updateNetBadge()
                updateStats()
            }
        }
        root.addView(fab, FrameLayout.LayoutParams(dp(64), dp(36)).apply {
            gravity = Gravity.BOTTOM or Gravity.END
            setMargins(0, 0, dp(14), dp(20))
        })

        setContentView(root)
        updateNetBadge()
        webView.loadUrl("https://www.youtube.com/?app=desktop&persist_app=1")
    }

    override fun onPause() {
        super.onPause()
        if (plusBgAudio) {
            webView.onResume()
            webView.resumeTimers()
        }
    }

    private fun isAdEndpoint(url: String): Boolean =
        url.contains("doubleclick.net") ||
            url.contains("googlesyndication.com") ||
            url.contains("googleadservices.com") ||
            url.contains("/pagead/") ||
            url.contains("/api/stats/ads") ||
            url.contains("youtube.com/ptracking")

    private fun updateStats() {
        statsText.text = "Ads Blocked: $adsBlocked • Bypass: ${if (adBypassOn) "ON" else "OFF"}"
    }

    @Suppress("DEPRECATION")
    private fun updateNetBadge() {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val label = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val caps = cm.getNetworkCapabilities(cm.activeNetwork)
            when {
                caps == null -> "OFFLINE"
                caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "WIFI ON"
                caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "CELLULAR"
                else -> "ONLINE"
            }
        } else {
            val info = cm.activeNetworkInfo
            when {
                info == null || !info.isConnected -> "OFFLINE"
                info.type == ConnectivityManager.TYPE_WIFI -> "WIFI ON"
                else -> "MOBILE"
            }
        }
        netBadge.text = "● $label"
    }

    private fun buildDrawer(): ScrollView {
        val scroll = ScrollView(this).apply {
            visibility = View.GONE
            background = box("#0B0714", "#FF1034", dp(16).toFloat())
            setPadding(dp(14), dp(14), dp(14), dp(14))
        }
        val col = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }

        val headerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        headerRow.addView(TextView(this).apply {
            text = "YouTube Fast PC Plus v10.3"
            textSize = 15f
            setTextColor(Color.parseColor("#FF1838"))
        }, LinearLayout.LayoutParams(0, -2, 1f))
        headerRow.addView(Button(this).apply {
            text = "✕"
            textSize = 12f
            setTextColor(Color.WHITE)
            background = box("#2A0816", "#FF1034", dp(10).toFloat())
            setOnClickListener { drawer.visibility = View.GONE }
        }, LinearLayout.LayoutParams(dp(34), dp(30)))
        col.addView(headerRow)

        statsText = TextView(this).apply {
            textSize = 11f
            setTextColor(Color.LTGRAY)
            setPadding(0, dp(4), 0, dp(8))
        }
        updateStats()
        col.addView(statsText)

        col.addView(sw("Ad Bypass (ON)", adBypassOn) { adBypassOn = it; updateStats(); injectPlusJS() })
        col.addView(sw("Auto-4K Lock", auto4K) { auto4K = it; injectPlusJS() })
        col.addView(sw("Background Audio", plusBgAudio) { plusBgAudio = it; injectPlusJS() })
        col.addView(sw("Potato / Old Device Boost", potatoMode) {
            potatoMode = it
            webView.settings.cacheMode = if (it) WebSettings.LOAD_CACHE_ELSE_NETWORK else WebSettings.LOAD_DEFAULT
            injectPlusJS()
        })
        col.addView(sw("Hide Shorts", hideShorts) { hideShorts = it; injectPlusJS() })
        col.addView(sw("Hide Comments", hideComments) { hideComments = it; injectPlusJS() })
        col.addView(sw("Focus Mode (No Sidebar)", focusMode) { focusMode = it; injectPlusJS() })
        col.addView(sw("PC Desktop Mode", pcMode) {
            pcMode = it
            webView.settings.userAgentString = if (it) pcUA else mobileUA
            webView.loadUrl("https://www.youtube.com/?app=desktop&persist_app=1")
        })

        // Row 1: Seek + Loop + Mute
        col.addView(actionBar(listOf(
            "-10s" to "v=document.querySelector('video');if(v)v.currentTime-=10",
            "+10s" to "v=document.querySelector('video');if(v)v.currentTime+=10",
            "Loop" to "v=document.querySelector('video');if(v)v.loop=!v.loop",
            "Mute" to "v=document.querySelector('video');if(v)v.muted=!v.muted"
        )))

        // Row 2: Speed controls
        col.addView(actionBar(listOf(
            "1x" to "v=document.querySelector('video');if(v)v.playbackRate=1",
            "1.5x" to "v=document.querySelector('video');if(v)v.playbackRate=1.5",
            "2x" to "v=document.querySelector('video');if(v)v.playbackRate=2",
            "2.5x" to "v=document.querySelector('video');if(v)v.playbackRate=2.5"
        )))

        scroll.addView(col)
        return scroll
    }

    private fun actionBar(items: List<Pair<String, String>>): LinearLayout {
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, dp(6), 0, 0)
        }
        items.forEach { (label, js) ->
            bar.addView(Button(this).apply {
                text = label
                textSize = 11f
                setTextColor(Color.WHITE)
                setPadding(0, 0, 0, 0)
                background = box("#2A0816", "#FF1034", dp(8).toFloat())
                setOnClickListener { webView.evaluateJavascript(js, null) }
            }, LinearLayout.LayoutParams(0, dp(34), 1f).apply { setMargins(dp(3), 0, dp(3), 0) })
        }
        return bar
    }

    private fun sw(label: String, initial: Boolean, onChange: (Boolean) -> Unit): Switch =
        Switch(this).apply {
            text = label
            textSize = 12f
            isChecked = initial
            setTextColor(Color.WHITE)
            setPadding(0, dp(5), 0, dp(5))
            setOnCheckedChangeListener { _, v -> onChange(v) }
        }

    private fun box(fill: String, stroke: String, radius: Float): GradientDrawable =
        GradientDrawable().apply {
            setColor(Color.parseColor(fill))
            setStroke(dp(1), Color.parseColor(stroke))
            cornerRadius = radius
        }

    private fun injectPlusJS() {
        val js = """
            (function(){
              let m=document.querySelector('meta[name=viewport]')||document.createElement('meta');
              m.name='viewport';m.content='width=880, initial-scale=0.75, user-scalable=yes';
              if(!m.parentNode)document.head.appendChild(m);
              let st=document.getElementById('ytfpc-plus-css')||document.createElement('style');
              st.id='ytfpc-plus-css';
              st.textContent=`
                html,body,ytd-app{background:#000 !important;zoom:1.12;}
                #cinematics,.ytp-ad-module,.ytp-ad-overlay-container{display:none !important;}
                ${if (potatoMode) "*{animation:none !important;transition:none !important;}" else ""}
                ${if (hideShorts) "ytd-rich-section-renderer,ytd-reel-shelf-renderer{display:none !important;}" else ""}
                ${if (hideComments) "#comments{display:none !important;}" else ""}
                ${if (focusMode) "#secondary{display:none !important;}" else ""}
              `;
              if(!st.parentNode)document.head.appendChild(st);
              if($plusBgAudio){
                Object.defineProperty(document,'hidden',{get:()=>false});
                Object.defineProperty(document,'visibilityState',{get:()=>'visible'});
                document.addEventListener('visibilitychange',e=>e.stopImmediatePropagation(),true);
              }
              clearInterval(window._ytfpcPlusLoop);
              window._ytfpcPlusLoop=setInterval(()=>{
                const v=document.querySelector('video');
                const p=document.getElementById('movie_player');
                if($adBypassOn){
                  const ad=document.querySelector('.ad-showing,.ad-interrupting');
                  if(ad && v && isFinite(v.duration)){ v.currentTime=v.duration; v.playbackRate=16; }
                  document.querySelectorAll('.ytp-ad-skip-button,.ytp-skip-ad-button,.ytp-ad-overlay-close-button').forEach(b=>b.click());
                }
                if($auto4K && p && p.setPlaybackQualityRange){
                  try{ p.setPlaybackQualityRange('hd2160','hd2160'); }catch(e){}
                }
              },500);
            })();
        """.trimIndent()
        webView.evaluateJavascript(js, null)
    }
}
