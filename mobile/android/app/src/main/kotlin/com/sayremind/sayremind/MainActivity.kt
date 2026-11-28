package com.sayremind.sayremind

import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var alarmSound: AlarmSoundChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Chỉ để đọc quyền toàn màn hình; xin quyền do plugin thông báo lo
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sayremind/permissions")
            .setMethodCallHandler { call, result ->
                if (call.method == "canUseFullScreenIntent") {
                    result.success(canUseFullScreenIntent())
                } else {
                    result.notImplemented()
                }
            }
        val sound = AlarmSoundChannel(this)
        alarmSound = sound
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AlarmSoundChannel.CHANNEL)
            .setMethodCallHandler(sound)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        alarmSound?.dispose()
        alarmSound = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    @Deprecated("FlutterActivity chưa dùng Activity Result API")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (alarmSound?.onActivityResult(requestCode, resultCode, data) == true) return
        // Kết quả của plugin (đăng nhập Google, xin quyền…) đi tiếp như cũ
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun canUseFullScreenIntent(): Boolean {
        // Trước Android 14 khai trong manifest là đủ
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return true
        return getSystemService(NotificationManager::class.java).canUseFullScreenIntent()
    }
}
