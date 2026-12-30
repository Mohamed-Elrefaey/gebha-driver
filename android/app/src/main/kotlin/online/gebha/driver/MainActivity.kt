package online.gebha.driver

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gebha/alert")
            .setMethodCallHandler { call, result ->
                if (call.method == "play") {
                    playAlert()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    /** Android shows and sounds nothing for a push while the app is open. */
    private fun playAlert() {
        val sound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        // Null when the phone has no notification sound. It obeys the silent mode.
        RingtoneManager.getRingtone(applicationContext, sound)?.play()
        @Suppress("DEPRECATION")
        val vibrator = getSystemService(VIBRATOR_SERVICE) as Vibrator
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(
                VibrationEffect.createOneShot(400, VibrationEffect.DEFAULT_AMPLITUDE),
            )
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(400)
        }
    }

    /**
     * The channel of all push messages: it plays the phone's sound and shows the
     * message on top. Android keeps what the user changes in it later. The server
     * sends the same id, in `functions/src/push.ts` of the gebha repo.
     */
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "gebha_alerts",
            "الطلبات والرسايل",
            NotificationManager.IMPORTANCE_HIGH,
        )
        channel.enableVibration(true)
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }
}
