package com.softvence.org_management_app

import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

// AudioServiceActivity keeps one Flutter engine for the UI and the background audio service.
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "upasona/alarm_tones").setMethodCallHandler { call, result ->
            when (call.method) {
                "register" -> {
                    val path = call.argument<String>("path")
                    val name = call.argument<String>("name")
                    if (path == null || name == null) {
                        result.error("args", "path and name are required", null)
                    } else {
                        try {
                            result.success(AlarmTones.register(applicationContext, path, name))
                        } catch (e: Exception) {
                            result.error("tone", e.message, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}

/**
 * Alarm tones the organisation uploaded. A notification channel can only ring a sound the
 * system itself can read, so the downloaded file is copied into the shared Notifications
 * folder (Notifications/Upasona) and its media URI is used for the channel. Android 10+.
 */
object AlarmTones {
    fun register(ctx: Context, path: String, displayName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        val file = File(path)
        if (!file.exists()) return null
        val resolver = ctx.contentResolver
        val collection = MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val folder = Environment.DIRECTORY_NOTIFICATIONS + "/Upasona/"
        // Our own copy from an earlier download, if it is still there and complete.
        resolver.query(
            collection,
            arrayOf(MediaStore.Audio.Media._ID, MediaStore.Audio.Media.SIZE),
            "${MediaStore.Audio.Media.DISPLAY_NAME}=? AND ${MediaStore.Audio.Media.RELATIVE_PATH}=?",
            arrayOf(displayName, folder),
            null,
        )?.use { c ->
            if (c.moveToFirst() && c.getLong(1) == file.length()) return ContentUris.withAppendedId(collection, c.getLong(0)).toString()
        }
        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME, displayName)
            put(MediaStore.Audio.Media.MIME_TYPE, mimeOf(displayName))
            put(MediaStore.Audio.Media.RELATIVE_PATH, folder)
            put(MediaStore.Audio.Media.IS_NOTIFICATION, 1)
            put(MediaStore.Audio.Media.IS_ALARM, 1)
            put(MediaStore.Audio.Media.IS_MUSIC, 0)
            put(MediaStore.Audio.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(collection, values) ?: return null
        resolver.openOutputStream(uri)?.use { out -> file.inputStream().use { it.copyTo(out) } }
        values.clear()
        values.put(MediaStore.Audio.Media.IS_PENDING, 0)
        resolver.update(uri, values, null, null)
        return uri.toString()
    }

    private fun mimeOf(name: String) = when (name.substringAfterLast('.', "").lowercase()) {
        "mp3" -> "audio/mpeg"
        "m4a", "aac" -> "audio/mp4"
        "wav" -> "audio/wav"
        "ogg" -> "audio/ogg"
        "caf" -> "audio/x-caf"
        "aif", "aiff" -> "audio/aiff"
        else -> "audio/mpeg"
    }
}
