package com.potatossever.ikmuplus

import android.app.Activity
import android.app.DownloadManager
import android.content.BroadcastReceiver
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import android.webkit.CookieManager
import android.webkit.URLUtil
import android.webkit.WebView
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.webviewflutter.WebViewFlutterPlugin
import java.io.File
import java.io.FileOutputStream
import java.net.URLDecoder
import java.util.concurrent.ConcurrentHashMap

class WebViewDownloadBridge(
    private val activity: Activity,
    private val flutterEngine: FlutterEngine,
) {
    companion object {
        private const val TAG = "WebViewDownloadBridge"
        const val CHANNEL = "com.potatossever.ikmuplus/webview_download"
        private val RFC5987_FILENAME_REGEX = Regex(
            """filename\*\s*=\s*(?:UTF-8|utf-8)''([^;\r\n]+)""",
            RegexOption.IGNORE_CASE,
        )
        private val FILENAME_REGEX = Regex(
            """filename\s*=\s*(?:"([^"]*)"|([^;\r\n]+))""",
            RegexOption.IGNORE_CASE,
        )
    }

    private val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
    private val pendingDownloads = ConcurrentHashMap<Long, String>()
    private var receiverRegistered = false

    private val downloadCompleteReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action != DownloadManager.ACTION_DOWNLOAD_COMPLETE) return
            val downloadId = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1L)
            if (downloadId <= 0L) return
            val fileName = pendingDownloads.remove(downloadId) ?: return

            var succeeded = false
            try {
                val dm = activity.getSystemService(Context.DOWNLOAD_SERVICE) as? DownloadManager
                val query = DownloadManager.Query().setFilterById(downloadId)
                dm?.query(query)?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val statusIdx = cursor.getColumnIndex(DownloadManager.COLUMN_STATUS)
                        if (statusIdx >= 0) {
                            succeeded = cursor.getInt(statusIdx) == DownloadManager.STATUS_SUCCESSFUL
                        }
                    }
                }
            } catch (e: Throwable) {
                Log.w(TAG, "Failed to query download status for id=$downloadId: ${e.message}")
            }

            emitDownloadEvent(
                mapOf(
                    "status" to if (succeeded) "completed" else "failed",
                    "fileName" to fileName,
                    "downloadId" to downloadId,
                ),
            )
        }
    }

    init {
        registerReceiverIfNeeded()
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "attachDownloadListener" -> {
                    val webViewId = call.argument<Number>("webViewId")?.toLong()
                    if (webViewId == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(attachDownloadListener(webViewId))
                }
                "detachDownloadListener" -> {
                    val webViewId = call.argument<Number>("webViewId")?.toLong()
                    if (webViewId != null) {
                        detachDownloadListener(webViewId)
                    }
                    result.success(true)
                }
                "saveDownloadedFile" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val rawFileName = call.argument<String>("fileName") ?: "download"
                    val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("INVALID_BYTES", "Downloaded bytes are empty", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val savedName = saveDownloadedFile(bytes, rawFileName, mimeType)
                        result.success(savedName)
                    } catch (e: Exception) {
                        result.error("SAVE_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun registerReceiverIfNeeded() {
        if (receiverRegistered) return
        try {
            ContextCompat.registerReceiver(
                activity.applicationContext,
                downloadCompleteReceiver,
                IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE),
                ContextCompat.RECEIVER_EXPORTED,
            )
            receiverRegistered = true
        } catch (e: Throwable) {
            Log.w(TAG, "Failed to register download complete receiver: ${e.message}")
        }
    }

    private fun findWebView(webViewId: Long): WebView? {
        val plugin = flutterEngine.plugins.get(WebViewFlutterPlugin::class.java) as? WebViewFlutterPlugin
        return plugin?.instanceManager?.getInstance<WebView>(webViewId)
    }

    private fun attachDownloadListener(webViewId: Long): Boolean {
        val webView = findWebView(webViewId) ?: return false
        activity.runOnUiThread {
            webView.setDownloadListener { url, userAgent, contentDisposition, mimetype, _ ->
                val referer = webView.url
                handleDownloadStart(url, userAgent, contentDisposition, mimetype, referer)
            }
        }
        return true
    }

    private fun detachDownloadListener(webViewId: Long) {
        val webView = findWebView(webViewId) ?: return
        activity.runOnUiThread {
            webView.setDownloadListener(null)
        }
    }

    private fun handleDownloadStart(
        url: String?,
        userAgent: String?,
        contentDisposition: String?,
        mimetype: String?,
        referer: String?,
    ) {
        val safeUrl = url?.trim().orEmpty()
        val fileName = resolveDownloadFileName(safeUrl, contentDisposition, mimetype)

        if (safeUrl.isEmpty()) {
            emitDownloadEvent(
                mapOf(
                    "status" to "failed",
                    "fileName" to fileName,
                    "error" to "Empty URL",
                ),
            )
            return
        }

        val lowerUrl = safeUrl.lowercase()
        if (lowerUrl.startsWith("blob:") || lowerUrl.startsWith("data:")) {
            emitDownloadEvent(
                mapOf(
                    "status" to "blob_or_data",
                    "url" to safeUrl,
                    "fileName" to fileName,
                    "mimeType" to (mimetype?.takeIf { it.isNotBlank() } ?: "application/octet-stream"),
                ),
            )
            return
        }

        if (!lowerUrl.startsWith("http://") && !lowerUrl.startsWith("https://")) {
            emitDownloadEvent(
                mapOf(
                    "status" to "failed",
                    "fileName" to fileName,
                    "error" to "Unsupported URL scheme",
                ),
            )
            return
        }

        val normalizedUrl = if (lowerUrl.startsWith("http://")) {
            "https://" + safeUrl.substring(7)
        } else {
            safeUrl
        }

        try {
            val request = DownloadManager.Request(Uri.parse(normalizedUrl))
            val cookieManager = CookieManager.getInstance()
            val cookie = cookieManager.getCookie(safeUrl)
                ?.takeIf { it.isNotBlank() }
                ?: cookieManager.getCookie(normalizedUrl)?.takeIf { it.isNotBlank() }
            if (!cookie.isNullOrBlank()) {
                request.addRequestHeader("Cookie", cookie)
            }
            if (!userAgent.isNullOrBlank()) {
                request.addRequestHeader("User-Agent", userAgent)
            }
            if (!referer.isNullOrBlank()) {
                request.addRequestHeader("Referer", referer)
            }
            request.setTitle(fileName)
            request.setDescription(fileName)
            request.setNotificationVisibility(
                DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED,
            )
            if (!mimetype.isNullOrBlank()) {
                request.setMimeType(mimetype)
            }
            try {
                request.setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName)
            } catch (_: SecurityException) {
                request.setDestinationInExternalFilesDir(
                    activity.applicationContext,
                    Environment.DIRECTORY_DOWNLOADS,
                    fileName,
                )
            }

            val dm = activity.getSystemService(Context.DOWNLOAD_SERVICE) as? DownloadManager
                ?: throw IllegalStateException("DownloadManager unavailable")
            val downloadId = dm.enqueue(request)
            pendingDownloads[downloadId] = fileName
            emitDownloadEvent(
                mapOf(
                    "status" to "started",
                    "fileName" to fileName,
                    "downloadId" to downloadId,
                ),
            )
        } catch (e: Throwable) {
            Log.w(TAG, "Download enqueue failed for $fileName: ${e.message}")
            emitDownloadEvent(
                mapOf(
                    "status" to "failed",
                    "fileName" to fileName,
                    "error" to (e.message ?: "Download failed"),
                ),
            )
        }
    }

    private fun resolveDownloadFileName(
        url: String,
        contentDisposition: String?,
        mimeType: String?,
    ): String {
        val disposition = contentDisposition.orEmpty()
        val rfc5987Match = RFC5987_FILENAME_REGEX.find(disposition)
        if (rfc5987Match != null) {
            val encoded = rfc5987Match.groupValues[1].trim().trim('"')
            val decoded = try {
                URLDecoder.decode(encoded, "UTF-8")
            } catch (_: Exception) {
                encoded
            }
            val sanitized = sanitizeFileName(decoded)
            if (sanitized.isNotEmpty()) return sanitized
        }

        val regularMatch = FILENAME_REGEX.find(disposition)
        if (regularMatch != null) {
            val raw = regularMatch.groupValues[1].ifEmpty { regularMatch.groupValues[2] }.trim()
            val decoded = if (raw.contains('%')) {
                try {
                    URLDecoder.decode(raw, "UTF-8")
                } catch (_: Exception) {
                    raw
                }
            } else {
                raw
            }
            val sanitized = sanitizeFileName(decoded)
            if (sanitized.isNotEmpty()) return sanitized
        }

        val guessed = try {
            URLUtil.guessFileName(url, contentDisposition, mimeType)
        } catch (_: Exception) {
            ""
        }
        val sanitizedGuessed = sanitizeFileName(guessed)
        return sanitizedGuessed.ifEmpty { "download_${System.currentTimeMillis()}" }
    }

    private fun sanitizeFileName(raw: String): String {
        return raw
            .replace('/', '_')
            .replace('\\', '_')
            .replace(Regex("""[\u0000-\u001F\u007F]"""), "")
            .trim()
    }

    private fun saveDownloadedFile(
        bytes: ByteArray,
        rawFileName: String,
        mimeType: String,
    ): String {
        val fileName = sanitizeFileName(rawFileName).ifEmpty {
            "download_${System.currentTimeMillis()}"
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = activity.applicationContext.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType.ifBlank { "application/octet-stream" })
                put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("MediaStore Downloads insert returned null")
            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
                stream.flush()
            } ?: throw IllegalStateException("Unable to open MediaStore Downloads output stream")
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return fileName
        } else {
            val dir = activity.applicationContext.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
                ?: activity.applicationContext.filesDir
            if (!dir.exists()) dir.mkdirs()
            val outFile = File(dir, fileName)
            FileOutputStream(outFile).use { it.write(bytes) }
            return fileName
        }
    }

    private fun emitDownloadEvent(payload: Map<String, Any>) {
        activity.runOnUiThread {
            try {
                channel.invokeMethod("onDownloadEvent", payload)
            } catch (e: Throwable) {
                Log.w(TAG, "Failed to emit download event: ${e.message}")
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pendingDownloads.clear()
        if (receiverRegistered) {
            try {
                activity.applicationContext.unregisterReceiver(downloadCompleteReceiver)
            } catch (_: Throwable) {
            }
            receiverRegistered = false
        }
    }
}
