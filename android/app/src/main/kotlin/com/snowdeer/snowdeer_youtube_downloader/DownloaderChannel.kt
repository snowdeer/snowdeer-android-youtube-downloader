package com.snowdeer.snowdeer_youtube_downloader

import android.os.Environment
import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import java.io.File

fun interface ProgressCallback {
    fun onProgress(percentage: Double)
}

class DownloaderChannel(
    private val methodChannel: MethodChannel,
    private val eventChannel: EventChannel,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private var eventSink: EventChannel.EventSink? = null
    private var downloadJob: Job? = null
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startDownload" -> handleStartDownload(call, result)
            "cancelDownload" -> handleCancelDownload(result)
            "checkFileExists" -> handleCheckFileExists(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleStartDownload(call: MethodCall, result: MethodChannel.Result) {
        if (downloadJob?.isActive == true) {
            result.error("ALREADY_DOWNLOADING", "다운로드가 이미 진행 중입니다.", null)
            return
        }

        val url = call.argument<String>("url")
        val format = call.argument<String>("format")

        if (url.isNullOrBlank()) {
            result.error("INVALID_URL", "URL이 비어 있습니다.", null)
            return
        }
        if (format == null || format !in listOf("mp4", "m4a")) {
            result.error("INVALID_FORMAT", "지원하지 않는 형식입니다: $format", null)
            return
        }

        val outputPath = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS
        ).absolutePath

        downloadJob = scope.launch {
            runDownload(url, format, outputPath)
        }

        result.success(true)
    }

    private fun handleCancelDownload(result: MethodChannel.Result) {
        if (downloadJob?.isActive != true) {
            result.success(false)
            return
        }

        val py = Python.getInstance()
        val module = py.getModule("downloader")
        module.callAttr("cancel_download")
        downloadJob?.cancel()

        sendEvent(mapOf(
            "status" to "cancelled",
            "percentage" to 0.0,
            "errorMessage" to null,
            "savedPath" to null,
        ))
        result.success(true)
    }

    private fun handleCheckFileExists(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName") ?: run {
            result.success(false)
            return
        }
        val downloadsDir = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS
        )
        val file = File(downloadsDir, fileName)
        result.success(file.exists())
    }

    private suspend fun runDownload(url: String, format: String, outputPath: String) {
        try {
            val py = Python.getInstance()
            val module = py.getModule("downloader")
            module.callAttr("reset_cancel")

            withContext(Dispatchers.Main) {
                sendEvent(mapOf(
                    "status" to "downloading",
                    "percentage" to 0.0,
                    "errorMessage" to null,
                    "savedPath" to null,
                ))
            }

            val progressCallback = com.chaquo.python.PyObject.fromJava(
                ProgressCallback { percentage ->
                    scope.launch(Dispatchers.Main) {
                        sendEvent(mapOf(
                            "status" to "downloading",
                            "percentage" to percentage,
                            "errorMessage" to null,
                            "savedPath" to null,
                        ))
                    }
                }
            )

            val savedPath = module.callAttr(
                "download",
                url,
                format,
                outputPath,
                progressCallback,
            ).toString()

            withContext(Dispatchers.Main) {
                sendEvent(mapOf(
                    "status" to "completed",
                    "percentage" to 100.0,
                    "errorMessage" to null,
                    "savedPath" to savedPath,
                ))
            }
        } catch (e: CancellationException) {
            // 취소는 handleCancelDownload에서 이미 처리됨
        } catch (e: Exception) {
            android.util.Log.e("DownloaderChannel", "다운로드 오류: ${e.javaClass.simpleName}: ${e.message}", e)
            withContext(Dispatchers.Main) {
                sendEvent(mapOf(
                    "status" to "error",
                    "percentage" to 0.0,
                    "errorMessage" to "다운로드 중 오류가 발생했습니다.",
                    "savedPath" to null,
                ))
            }
        }
    }

    private fun sendEvent(data: Map<String, Any?>) {
        eventSink?.success(data)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun dispose() {
        scope.cancel()
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }
}
