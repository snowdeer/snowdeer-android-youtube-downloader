package com.snowdeer.snowdeer_youtube_downloader

import com.chaquo.python.android.AndroidPlatform
import com.chaquo.python.Python
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private var downloaderChannel: DownloaderChannel? = null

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
    }

    override fun onDestroy() {
        downloaderChannel?.dispose()
        super.onDestroy()
    }
}
