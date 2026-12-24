package com.wishbox.app;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.view.Window;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

/**
 * 许愿盒 —— 一个把网页应用包进 WebView 的离线壳。
 * 所有内容都在 assets 里，不需要联网，数据存在 WebView 的 localStorage 中。
 */
public class MainActivity extends Activity {

    private WebView web;

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        web = new WebView(this);
        web.setBackgroundColor(Color.parseColor("#0b0918"));

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);   // localStorage —— 数据就存在这里
        s.setDatabaseEnabled(true);
        s.setAllowFileAccess(true);     // targetSdk 30+ 默认关闭，必须显式打开
        s.setAllowContentAccess(true);
        s.setSupportZoom(false);
        s.setBuiltInZoomControls(false);
        s.setDisplayZoomControls(false);
        s.setLoadWithOverviewMode(true);
        s.setUseWideViewPort(true);
        s.setTextZoom(100);             // 不跟随系统字体缩放，避免排版错乱

        web.setWebViewClient(new WebViewClient());
        web.setWebChromeClient(new WebChromeClient()); // 让页面里的 confirm() 弹窗正常工作

        setContentView(web);
        web.loadUrl("file:///android_asset/index.html");

        Window w = getWindow();
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            w.setStatusBarColor(Color.parseColor("#120b26"));
            w.setNavigationBarColor(Color.parseColor("#0b0918"));
        }
    }

    @Override
    public void onBackPressed() {
        if (web != null && web.canGoBack()) {
            web.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    protected void onDestroy() {
        if (web != null) {
            web.destroy();
            web = null;
        }
        super.onDestroy();
    }
}
