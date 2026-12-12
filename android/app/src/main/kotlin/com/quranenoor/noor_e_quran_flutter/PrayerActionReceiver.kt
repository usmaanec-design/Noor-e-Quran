package com.quranenoor.noor_e_quran_flutter

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class PrayerActionReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_PRAYER_YES = "com.quranenoor.ACTION_PRAYER_YES"
        const val ACTION_PRAYER_NO = "com.quranenoor.ACTION_PRAYER_NO"
        const val ACTION_STOP_AUDIO_SWIPE = "com.quranenoor.ACTION_STOP_AUDIO_SWIPE"
        const val EXTRA_PRAYER_KEY = "extra_prayer_key"
        const val EXTRA_NOTIF_ID = "extra_notif_id"
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return

        if (action == ACTION_STOP_AUDIO_SWIPE) {
            MainActivity.stopAudioFromBroadcast()
            NotificationAlarmReceiver.stopBackgroundAdhan(context)
            return
        }

        if (action == ACTION_PRAYER_YES || action == ACTION_PRAYER_NO) {
            val prayerKey = intent.getStringExtra(EXTRA_PRAYER_KEY) ?: "Fajr"
            val notifId = intent.getIntExtra(EXTRA_NOTIF_ID, 78602)
            val prayed = action == ACTION_PRAYER_YES

            // Persist directly into FlutterSharedPreferences so app history updates even without opening app!
            try {
                val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val key = "flutter.noor_flutter_prayer_history_v1"
                val raw = prefs.getString(key, "{}") ?: "{}"
                val root = JSONObject(raw)
                val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
                val dayObj = if (root.has(today)) root.getJSONObject(today) else JSONObject()
                dayObj.put(prayerKey, prayed)
                root.put(today, dayObj)
                prefs.edit().putString(key, root.toString()).apply()
            } catch (_: Exception) {}

            // Dismiss the notification cleanly
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            nm?.cancel(notifId)
        }
    }
}
