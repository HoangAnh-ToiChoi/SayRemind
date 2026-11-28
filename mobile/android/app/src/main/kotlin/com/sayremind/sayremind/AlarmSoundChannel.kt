package com.sayremind.sayremind

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

private const val TAG = "AlarmSound"
private const val SOUND_UNUSABLE = "SOUND_UNUSABLE"
private const val PICKER_UNAVAILABLE = "PICKER_UNAVAILABLE"

// Chuông báo thức thường vài MB; chặn file quá lớn làm đầy bộ nhớ app
private const val MAX_SOUND_BYTES = 30L * 1024 * 1024

/**
 * Bộ chọn chuông của máy và bản sao âm đã chọn.
 *
 * Gói `alarm` không phát được `content://` (chỉ asset, đường dẫn file, hoặc chuông
 * mặc định), nên âm được chọn phải chép vào bộ nhớ riêng của app. Đọc file trong
 * bộ nhớ riêng không cần quyền bộ nhớ.
 */
class AlarmSoundChannel(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "sayremind/alarmSound"
        private const val PICK_REQUEST = 4207
    }

    private val context: Context = activity.applicationContext
    private val soundFolder = File(context.filesDir, "alarm_sounds")
    private val worker = Executors.newSingleThreadExecutor()
    private val mainThread = Handler(Looper.getMainLooper())
    private var pendingPick: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pick" -> openPicker(call.argument("currentUri"), result)
            "canPlayDefault" -> inBackground(result) {
                // Đúng địa chỉ gói alarm dùng khi không đưa file. Máy để "Không có"
                // thì mở lỗi, và gói sẽ im lặng
                canPlay { it.setDataSource(context, Settings.System.DEFAULT_ALARM_ALERT_URI) }
            }
            "canPlayFile" -> {
                val path = call.argument<String>("path")
                inBackground(result) { path != null && canPlayFile(File(path)) }
            }
            "deleteCopiesExcept" -> {
                val keep = call.argument<List<String>>("keep").orEmpty().toSet()
                // Trả null: codec của kênh không mã hóa được kotlin.Unit
                inBackground(result) { deleteCopiesExcept(keep).let { null } }
            }
            else -> result.notImplemented()
        }
    }

    private fun openPicker(currentUri: String?, result: MethodChannel.Result) {
        if (pendingPick != null) {
            result.error(PICKER_UNAVAILABLE, "Bộ chọn đang mở", null)
            return
        }
        val current = currentUri?.let(Uri::parse) ?: Settings.System.DEFAULT_ALARM_ALERT_URI
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
            .putExtra(
                RingtoneManager.EXTRA_RINGTONE_DEFAULT_URI,
                Settings.System.DEFAULT_ALARM_ALERT_URI,
            )
            .putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, current)
        pendingPick = result
        try {
            activity.startActivityForResult(intent, PICK_REQUEST)
        } catch (error: RuntimeException) {
            // Máy không có bộ chọn (ActivityNotFound) hoặc chặn mở nó (Security)
            pendingPick = null
            result.error(PICKER_UNAVAILABLE, "Không mở được bộ chọn chuông", null)
        }
    }

    /** Trả true khi kết quả là của bộ chọn chuông. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_REQUEST) return false
        val result = pendingPick ?: return true
        pendingPick = null
        if (resultCode != Activity.RESULT_OK) {
            result.success(null)
            return true
        }
        val picked = pickedUri(data)
        if (picked == null || picked == Settings.System.DEFAULT_ALARM_ALERT_URI) {
            result.success(mapOf("default" to true))
            return true
        }
        inBackground(result) { importSound(picked) }
        return true
    }

    @Suppress("DEPRECATION")
    private fun pickedUri(data: Intent?): Uri? =
        data?.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)

    /** Chép âm vào bộ nhớ riêng rồi phát thử; không dùng được thì ném lỗi. */
    private fun importSound(source: Uri): Map<String, String> {
        if (!soundFolder.isDirectory && !soundFolder.mkdirs()) {
            throw IOException("Không tạo được thư mục âm báo")
        }
        // Tên mới mỗi lần: bản cũ có thể còn được báo thức đang xếp hàng dùng
        val copy = File(soundFolder, "sound_${System.currentTimeMillis()}")
        var usable = false
        try {
            copyTo(source, copy)
            usable = canPlayFile(copy)
        } finally {
            if (!usable) copy.delete()
        }
        // File được bảo vệ bản quyền hoặc định dạng lạ chép được nhưng không phát được
        if (!usable) throw IOException("Âm đã chọn không phát được")
        return mapOf("title" to titleOf(source), "path" to copy.absolutePath, "uri" to source.toString())
    }

    private fun copyTo(source: Uri, target: File) {
        val input = context.contentResolver.openInputStream(source)
            ?: throw IOException("Không mở được âm đã chọn")
        input.use { stream ->
            target.outputStream().use { output ->
                val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
                var total = 0L
                while (true) {
                    val count = stream.read(buffer)
                    if (count < 0) break
                    total += count
                    if (total > MAX_SOUND_BYTES) throw IOException("Âm đã chọn quá lớn")
                    output.write(buffer, 0, count)
                }
            }
        }
    }

    private fun titleOf(source: Uri): String {
        val title = runCatching { RingtoneManager.getRingtone(context, source)?.getTitle(context) }
        return title.getOrNull()?.takeIf { it.isNotBlank() } ?: "Âm đã chọn"
    }

    private fun canPlayFile(file: File): Boolean =
        file.isFile && file.length() > 0 && canPlay { it.setDataSource(file.absolutePath) }

    private fun canPlay(open: (MediaPlayer) -> Unit): Boolean {
        val player = MediaPlayer()
        return try {
            open(player)
            player.prepare()
            true
        } catch (error: Exception) {
            Log.w(TAG, "Không phát được âm báo: ${error.javaClass.simpleName}")
            false
        } finally {
            player.release()
        }
    }

    private fun deleteCopiesExcept(keep: Set<String>) {
        for (file in soundFolder.listFiles().orEmpty()) {
            if (file.absolutePath !in keep && !file.delete()) {
                Log.w(TAG, "Không xóa được một bản sao âm báo")
            }
        }
    }

    // Chép và phát thử file có thể lâu: không chạy trên luồng giao diện. Mọi lỗi
    // (kể cả thiếu quyền đọc âm) đều quy về "âm không dùng được"
    private fun inBackground(result: MethodChannel.Result, task: () -> Any?) {
        worker.execute {
            val outcome = runCatching(task)
            mainThread.post {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = {
                        Log.w(TAG, "Lỗi âm báo: ${it.javaClass.simpleName}")
                        result.error(SOUND_UNUSABLE, "Không dùng được âm này", null)
                    },
                )
            }
        }
    }

    fun dispose() {
        worker.shutdown()
    }
}
