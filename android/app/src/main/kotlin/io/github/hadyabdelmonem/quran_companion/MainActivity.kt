package io.github.hadyabdelmonem.quran_companion

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity: shared FlutterEngine for background audio
// (audio_service 0.18.19, Phase 3 / §7.2).
//
// Phase 9 channels:
//  - quran_companion/files: study-data export/import through the
//    Storage Access Framework (EX-01). The user picks the file;
//    no storage permission is requested or held.
//  - quran_companion/widget: home-screen widget data (WG-01,
//    §45). Local study numbers only, stored in SharedPreferences
//    for HomeWidgetProvider; no ayah text (CT-02 still blocked).
class MainActivity : AudioServiceActivity() {
    private var pendingResult: MethodChannel.Result? = null
    private var pendingContent: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "quran_companion/files")
            .setMethodCallHandler { call, result ->
                if (pendingResult != null) {
                    result.error("busy", "A file picker is already open", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "saveTextFile" -> {
                        pendingResult = result
                        pendingContent = call.argument<String>("content") ?: ""
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(
                                Intent.EXTRA_TITLE,
                                call.argument<String>("name")
                                    ?: "quran-companion-study.json",
                            )
                        }
                        startActivityForResult(intent, REQUEST_SAVE)
                    }
                    "openTextFile" -> {
                        pendingResult = result
                        pendingContent = null
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }
                        startActivityForResult(intent, REQUEST_OPEN)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(messenger, "quran_companion/widget")
            .setMethodCallHandler { call, result ->
                if (call.method != "updateWidget") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val prefs = getSharedPreferences(
                    HomeWidgetProvider.PREFS, Context.MODE_PRIVATE,
                )
                prefs.edit()
                    .putInt("wirdDone", call.argument<Int>("wirdDone") ?: 0)
                    .putInt("wirdTarget", call.argument<Int>("wirdTarget") ?: 1)
                    .putString("wirdUnit", call.argument<String>("wirdUnit") ?: "pages")
                    .putBoolean(
                        "wirdCompleted",
                        call.argument<Boolean>("wirdCompleted") ?: false,
                    )
                    .putInt("lastPage", call.argument<Int>("lastPage") ?: -1)
                    .putInt("streak", call.argument<Int>("streak") ?: 0)
                    .putBoolean("english", call.argument<Boolean>("english") ?: false)
                    .apply()
                val manager = AppWidgetManager.getInstance(this)
                val ids = manager.getAppWidgetIds(
                    ComponentName(this, HomeWidgetProvider::class.java),
                )
                if (ids.isNotEmpty()) {
                    val update = Intent(
                        this, HomeWidgetProvider::class.java,
                    ).apply {
                        action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                    }
                    sendBroadcast(update)
                }
                result.success(null)
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_SAVE && requestCode != REQUEST_OPEN) return
        val result = pendingResult ?: return
        val content = pendingContent
        pendingResult = null
        pendingContent = null
        val uri: Uri? = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(if (requestCode == REQUEST_SAVE) false else null)
            return
        }
        try {
            if (requestCode == REQUEST_SAVE) {
                contentResolver.openOutputStream(uri, "wt")?.use { out ->
                    out.write((content ?: "").toByteArray(Charsets.UTF_8))
                } ?: throw IllegalStateException("no output stream")
                result.success(true)
            } else {
                val text = contentResolver.openInputStream(uri)?.use { input ->
                    val bytes = input.readBytes()
                    if (bytes.size > MAX_IMPORT_BYTES) {
                        throw IllegalStateException("file too large")
                    }
                    String(bytes, Charsets.UTF_8)
                } ?: throw IllegalStateException("no input stream")
                result.success(text)
            }
        } catch (e: Exception) {
            result.error("io", e.message, null)
        }
    }

    companion object {
        private const val REQUEST_SAVE = 9101
        private const val REQUEST_OPEN = 9102
        private const val MAX_IMPORT_BYTES = 16 * 1024 * 1024
    }
}
