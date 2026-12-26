package com.quranenoor.noor_e_quran_flutter

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

object NotificationScheduler {
    const val PREFS_NAME = "noor_alarm_scheduler_prefs"
    const val KEY_ALARMS_JSON = "scheduled_alarms_json_v1"

    const val CHANNEL_AUDIO = "noor_audio_channel"
    const val CHANNEL_ADHAN = "normal_azan_channel"
    const val CHANNEL_FAJR_ADHAN = "fajr_azan_channel"
    const val CHANNEL_NORMAL_ADHAN = "normal_azan_channel"
    const val CHANNEL_GENERAL_CLICK = "noor_general_click_channel_v2"

    private const val MIN_ALARM_ID = 9000
    private const val MAX_ALARM_ID = 9060

    fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        val audioCh = NotificationChannel(
            CHANNEL_AUDIO,
            "تلاوت آڈیو (Quran Audio)",
            NotificationManager.IMPORTANCE_LOW
        )
        nm.createNotificationChannel(audioCh)

        val clickUri = Uri.parse(
            "${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/${R.raw.tasbeeh_click}"
        )
        val clickAudioAttr = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        // General notifications (Prayer check, Daily Ayah, Daily Hadith) with gentle Tasbeeh click sound
        val generalCh = NotificationChannel(
            CHANNEL_GENERAL_CLICK,
            "نماز کی یاد دہانی، روزانہ آیت و حدیث",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "نماز کے 30 منٹ بعد یاد دہانی، روزانہ قرآنی آیت اور حدیث کے نوٹیفکیشنز"
            enableVibration(true)
            setSound(clickUri, clickAudioAttr)
        }
        nm.createNotificationChannel(generalCh)

        val alarmAudioAttr = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        // Resolve optional res/raw/azan_fajr.mp3 and res/raw/azan_normal.mp3 safely
        val fajrRawId = context.resources.getIdentifier("azan_fajr", "raw", context.packageName)
        val normalRawId = context.resources.getIdentifier("azan_normal", "raw", context.packageName)

        val fajrSoundUri = if (fajrRawId != 0) {
            Uri.parse("${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/$fajrRawId")
        } else {
            clickUri
        }
        val normalSoundUri = if (normalRawId != 0) {
            Uri.parse("${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/$normalRawId")
        } else {
            clickUri
        }

        // Dedicated Fajr Azan Channel ("As-salatu Khayrun Minan-Nawm")
        val fajrCh = NotificationChannel(
            CHANNEL_FAJR_ADHAN,
            "فجر اذان (Fajr Azan — الصلوٰۃ خیر من النوم)",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "نمازِ فجر کی خصوصی اذان (الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ)"
            enableVibration(true)
            setSound(fajrSoundUri, alarmAudioAttr)
        }
        nm.createNotificationChannel(fajrCh)

        // Standard Azan Channel (Dhuhr, Asr, Maghrib, Isha)
        val normalCh = NotificationChannel(
            CHANNEL_NORMAL_ADHAN,
            "اذان الارم (Dhuhr, Asr, Maghrib, Isha)",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "ظہر، عصر، مغرب اور عشاء کے اوقات پر اذان اور اطلاع"
            enableVibration(true)
            setSound(normalSoundUri, alarmAudioAttr)
        }
        nm.createNotificationChannel(normalCh)
    }

    fun scheduleAll(context: Context, alarmsJson: String) {
        ensureChannels(context)
        cancelPendingAlarmsOnly(context)

        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putString(KEY_ALARMS_JSON, alarmsJson).apply()

        scheduleFromJson(context, alarmsJson)
    }

    fun rescheduleSavedAlarms(context: Context) {
        ensureChannels(context)
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_ALARMS_JSON, null) ?: return
        scheduleFromJson(context, raw)
    }

    fun cancelAll(context: Context) {
        cancelPendingAlarmsOnly(context)
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().remove(KEY_ALARMS_JSON).apply()
    }

    private fun cancelPendingAlarmsOnly(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (id in MIN_ALARM_ID..MAX_ALARM_ID) {
            val intent = Intent(context, NotificationAlarmReceiver::class.java).apply {
                action = NotificationAlarmReceiver.ACTION_FIRE_ALARM
            }
            val pi = PendingIntent.getBroadcast(
                context,
                id,
                intent,
                PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
            )
            if (pi != null) {
                am.cancel(pi)
                pi.cancel()
            }
        }
    }

    private fun scheduleFromJson(context: Context, alarmsJson: String) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        try {
            val arr = JSONArray(alarmsJson)
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                val id = obj.optInt("id", MIN_ALARM_ID + i)
                val triggerAtMs = obj.optLong("triggerAtMs", 0L)
                if (triggerAtMs <= now + 1000L) continue

                scheduleSingle(context, am, id, triggerAtMs, obj)
            }
        } catch (_: Exception) {}
    }

    private fun scheduleSingle(
        context: Context,
        am: AlarmManager,
        id: Int,
        triggerAtMs: Long,
        obj: JSONObject
    ) {
        val intent = Intent(context, NotificationAlarmReceiver::class.java).apply {
            action = NotificationAlarmReceiver.ACTION_FIRE_ALARM
            putExtra(NotificationAlarmReceiver.EXTRA_ALARM_ID, id)
            putExtra(NotificationAlarmReceiver.EXTRA_TYPE, obj.optString("type", "general"))
            putExtra(NotificationAlarmReceiver.EXTRA_TITLE, obj.optString("title", "نورِ قرآن"))
            putExtra(NotificationAlarmReceiver.EXTRA_BODY, obj.optString("body", ""))
            putExtra(NotificationAlarmReceiver.EXTRA_PRAYER_KEY, obj.optString("prayerKey", ""))
            putExtra(NotificationAlarmReceiver.EXTRA_PRAYER_NAME_UR, obj.optString("prayerNameUr", ""))
            putExtra(NotificationAlarmReceiver.EXTRA_IS_FAJR, obj.optBoolean("isFajr", false))
            putExtra(NotificationAlarmReceiver.EXTRA_CHANNEL_ID, obj.optString("channelId", CHANNEL_NORMAL_ADHAN))
            putExtra(NotificationAlarmReceiver.EXTRA_ADHAN_ASSET, obj.optString("adhanAsset", ""))
            putExtra(NotificationAlarmReceiver.EXTRA_ADHAN_URL, obj.optString("adhanUrl", ""))
            putExtra(NotificationAlarmReceiver.EXTRA_ADHAN_LENGTH, obj.optString("adhanLength", "full"))
        }

        val pi = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (am.canScheduleExactAlarms()) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
                } else {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
                }
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
            } else {
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
            }
        } catch (_: SecurityException) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
                } else {
                    am.set(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
                }
            } catch (_: Exception) {}
        } catch (_: Exception) {}
    }
}
