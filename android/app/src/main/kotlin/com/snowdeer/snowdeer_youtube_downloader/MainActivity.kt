package com.snowdeer.snowdeer_youtube_downloader

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.Settings
import com.chaquo.python.android.AndroidPlatform
import com.chaquo.python.Python
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private var downloaderChannel: DownloaderChannel? = null
    private var sharedUrlChannel: MethodChannel? = null
    private var storagePermissionRequested = false

    // 앱이 시작될 때 공유된 URL을 임시 저장
    private var pendingSharedUrl: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        extractSharedUrl(intent)
        requestStoragePermissionIfNeeded()
    }

    // 앱이 이미 실행 중일 때 공유하면 onNewIntent 호출됨 (launchMode=singleTop)
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        extractSharedUrl(intent)
        // Flutter가 이미 실행 중이므로 바로 전달
        pendingSharedUrl?.let { url ->
            sharedUrlChannel?.invokeMethod("onSharedUrl", url)
            pendingSharedUrl = null
        }
    }

    private fun extractSharedUrl(intent: Intent) {
        if (intent.action == Intent.ACTION_SEND && intent.type == "text/plain") {
            pendingSharedUrl = intent.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        if (!Python.isStarted()) {
            Python.start(AndroidPlatform(this))
        }

        val methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.snowdeer.youtube_downloader/download",
        )
        val eventChannel = EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.snowdeer.youtube_downloader/progress",
        )
        downloaderChannel = DownloaderChannel(methodChannel, eventChannel)

        // Flutter가 앱 시작 시 초기 공유 URL을 요청하는 채널
        sharedUrlChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.snowdeer.youtube_downloader/shared_url",
        )
        sharedUrlChannel!!.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialSharedUrl" -> {
                    result.success(pendingSharedUrl)
                    pendingSharedUrl = null
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        if (storagePermissionRequested) {
            storagePermissionRequested = false
            requestStoragePermissionIfNeeded()
        }
    }

    private fun requestStoragePermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            if (!Environment.isExternalStorageManager()) {
                storagePermissionRequested = true
                val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
                intent.data = Uri.parse("package:${packageName}")
                startActivity(intent)
            }
        }
    }

    override fun onDestroy() {
        downloaderChannel?.dispose()
        super.onDestroy()
    }
}
