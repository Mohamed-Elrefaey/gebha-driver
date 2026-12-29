package online.gebha.driver

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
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
