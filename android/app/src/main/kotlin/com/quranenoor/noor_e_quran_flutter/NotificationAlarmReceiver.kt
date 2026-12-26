package com.quranenoor.noor_e_quran_flutter

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat

class NotificationAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_FIRE_ALARM = "com.quranenoor.ACTION_FIRE_ALARM"
        const val ACTION_STOP_ADHAN = "com.quranenoor.ACTION_STOP_ADHAN"

        const val EXTRA_ALARM_ID = "alarm_id"
        const val EXTRA_TYPE = "alarm_type"
        const val EXTRA_TITLE = "alarm_title"
        const val EXTRA_BODY = "alarm_body"
        const val EXTRA_PRAYER_KEY = "prayer_key"
        const val EXTRA_PRAYER_NAME_UR = "prayer_name_ur"
        const val EXTRA_IS_FAJR = "is_fajr"
        const val EXTRA_CHANNEL_ID = "channel_id"
        const val EXTRA_ADHAN_ASSET = "adhan_asset"
        const val EXTRA_ADHAN_URL = "adhan_url"
        const val EXTRA_ADHAN_LENGTH = "adhan_length"

        private var adhanPlayer: MediaPlayer? = null
        private val mainHandler = Handler(Looper.getMainLooper())
        private var stopRunnable: Runnable? = null

        fun stopBackgroundAdhan(context: Context? = null, notifId: Int = -1) {
            stopRunnable?.let { mainHandler.removeCallbacks(it) }
            stopRunnable = null
            try {
                adhanPlayer?.let { mp ->
                    if (mp.isPlaying) mp.stop()
                    mp.reset()
                    mp.release()
                }
            } catch (_: Exception) {}
            adhanPlayer = null

            if (context != null && notifId > 0) {
                try {
                    val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    nm.cancel(notifId)
                } catch (_: Exception) {}
            }
        }

        fun playAdhanNow(
            context: Context,
            adhanUrl: String,
            adhanLength: String,
            isFajr: Boolean = false,
            adhanAsset: String = ""
        ) {
            stopBackgroundAdhan()

            val audioAttrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()

            fun attachCompletionAndStart(mp: MediaPlayer) {
                mp.setVolume(1.0f, 1.0f)
                mp.setOnCompletionListener { stopBackgroundAdhan() }
                mp.start()
                if (adhanLength == "half") {
                    val r = Runnable { stopBackgroundAdhan() }
                    stopRunnable = r
                    mainHandler.postDelayed(r, 28_000L)
                }
                adhanPlayer = mp
            }

            // 1) Try local bundled Flutter asset: assets/audio/azan_fajr.mp3 or azan_normal.mp3
            val assetPath = if (adhanAsset.isNotBlank()) {
                adhanAsset
            } else if (isFajr) {
                "assets/audio/azan_fajr.mp3"
            } else {
                "assets/audio/azan_normal.mp3"
            }
            try {
                val afd = context.assets.openFd("flutter_assets/$assetPath")
                val mp = MediaPlayer().apply {
                    setAudioAttributes(audioAttrs)
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    afd.close()
                    prepare()
                }
                attachCompletionAndStart(mp)
                return
            } catch (_: Exception) {}

            // 2) Try Android res/raw/azan_fajr or res/raw/azan_normal
            try {
                val rawName = if (isFajr) "azan_fajr" else "azan_normal"
                val rawId = context.resources.getIdentifier(rawName, "raw", context.packageName)
                if (rawId != 0) {
                    val afd = context.resources.openRawResourceFd(rawId)
                    val mp = MediaPlayer().apply {
                        setAudioAttributes(audioAttrs)
                        setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                        afd.close()
                        prepare()
                    }
                    attachCompletionAndStart(mp)
                    return
                }
            } catch (_: Exception) {}

            // 3) Fallback to online stream URL (Fajr Special URL for Fajr, selected voice for others)
            if (adhanUrl.isBlank()) return
            try {
                val mp = MediaPlayer().apply {
                    setAudioAttributes(audioAttrs)
                    setDataSource(adhanUrl)
                    setOnPreparedListener { player ->
                        try {
                            attachCompletionAndStart(player)
                        } catch (_: Exception) {
                            stopBackgroundAdhan()
                        }
                    }
                    setOnCompletionListener {
                        stopBackgroundAdhan()
                    }
                    setOnErrorListener { _, _, _ ->
                        stopBackgroundAdhan()
                        playFallbackClick(context)
                        true
                    }
                    prepareAsync()
                }
                adhanPlayer = mp
            } catch (_: Exception) {
                stopBackgroundAdhan()
                playFallbackClick(context)
            }
        }

        private fun playFallbackClick(context: Context) {
            try {
                val mp = MediaPlayer.create(context, R.raw.tasbeeh_click)
                mp?.setOnCompletionListener { it.release() }
                mp?.start()
            } catch (_: Exception) {}
        }

        fun showAdhanNotification(
            context: Context,
            notifId: Int,
            prayerNameUr: String,
            adhanUrl: String,
            adhanLength: String,
            isFajr: Boolean = false,
            adhanAsset: String = ""
        ) {
            NotificationScheduler.ensureChannels(context)
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                notifId,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val stopIntent = Intent(context, NotificationAlarmReceiver::class.java).apply {
                action = ACTION_STOP_ADHAN
                putExtra(EXTRA_ALARM_ID, notifId)
            }
            val stopPending = PendingIntent.getBroadcast(
                context,
                notifId + 500,
                stopIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val lengthLabel = if (adhanLength == "half") "آدھی اذان" else "مکمل اذان"
            val fajrPrefix = if (isFajr) "الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ • " else ""
            val subtitle = if (adhanUrl.isBlank() && adhanAsset.isBlank()) {
                "${fajrPrefix}نمازِ $prayerNameUr کا وقت ہو گیا ہے"
            } else {
                "${fajrPrefix}نمازِ $prayerNameUr کا وقت ہو گیا ہے • $lengthLabel (بند کرنے کے لیے سلائیڈ یا بٹن دبائیں)"
            }

            val channelId = if (isFajr) {
                NotificationScheduler.CHANNEL_FAJR_ADHAN
            } else {
                NotificationScheduler.CHANNEL_NORMAL_ADHAN
            }

            val builder = NotificationCompat.Builder(context, channelId)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("🕌 اذانِ $prayerNameUr — نورِ قرآن")
                .setContentText(subtitle)
                .setStyle(NotificationCompat.BigTextStyle().bigText(subtitle))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_ALARM)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setContentIntent(openPending)
                .setDeleteIntent(stopPending)

            if (adhanUrl.isNotBlank() || adhanAsset.isNotBlank()) {
                builder.addAction(0, "🔇 اذان بند کریں", stopPending)
                playAdhanNow(context, adhanUrl, adhanLength, isFajr, adhanAsset)
            }

            nm.notify(notifId, builder.build())
        }

        fun showPrayerCheckNotification(
            context: Context,
            notifId: Int,
            prayerKey: String,
            prayerNameUr: String
        ) {
            NotificationScheduler.ensureChannels(context)
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                notifId,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val yesIntent = Intent(context, PrayerActionReceiver::class.java).apply {
                action = PrayerActionReceiver.ACTION_PRAYER_YES
                putExtra(PrayerActionReceiver.EXTRA_PRAYER_KEY, prayerKey)
                putExtra(PrayerActionReceiver.EXTRA_NOTIF_ID, notifId)
            }
            val noIntent = Intent(context, PrayerActionReceiver::class.java).apply {
                action = PrayerActionReceiver.ACTION_PRAYER_NO
                putExtra(PrayerActionReceiver.EXTRA_PRAYER_KEY, prayerKey)
                putExtra(PrayerActionReceiver.EXTRA_NOTIF_ID, notifId)
            }

            val yesPending = PendingIntent.getBroadcast(
                context,
                notifId * 2,
                yesIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val noPending = PendingIntent.getBroadcast(
                context,
                notifId * 2 + 1,
                noIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val notif = NotificationCompat.Builder(context, NotificationScheduler.CHANNEL_GENERAL_CLICK)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("🕌 کیا آپ نے نمازِ $prayerNameUr پڑھ لی؟")
                .setContentText("یہیں سے ہاں یا نہیں منتخب کریں — آپ کی ماہانہ و سالانہ نماز ہسٹری محفوظ ہو جائے گی۔")
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setContentIntent(openPending)
                .addAction(0, "✅ ہاں، پڑھ لی", yesPending)
                .addAction(0, "❌ نہیں", noPending)
                .build()

            nm.notify(notifId, notif)
        }

        fun showGeneralNotification(
            context: Context,
            notifId: Int,
            title: String,
            body: String
        ) {
            NotificationScheduler.ensureChannels(context)
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                notifId,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val notif = NotificationCompat.Builder(context, NotificationScheduler.CHANNEL_GENERAL_CLICK)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setContentIntent(openPending)
                .build()

            nm.notify(notifId, notif)
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return

        if (action == ACTION_STOP_ADHAN) {
            val notifId = intent.getIntExtra(EXTRA_ALARM_ID, -1)
            stopBackgroundAdhan(context, notifId)
            return
        }

        if (action == ACTION_FIRE_ALARM) {
            // Brief wake lock so alarm fires reliably even while screen is asleep
            val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
            val wl = pm?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "noor_e_quran:alarm_wl")
            try {
                wl?.acquire(15_000L)
            } catch (_: Exception) {}

            try {
                val id = intent.getIntExtra(EXTRA_ALARM_ID, 9001)
                val type = intent.getStringExtra(EXTRA_TYPE) ?: "general"
                val title = intent.getStringExtra(EXTRA_TITLE) ?: "نورِ قرآن"
                val body = intent.getStringExtra(EXTRA_BODY) ?: ""
                val prayerKey = intent.getStringExtra(EXTRA_PRAYER_KEY) ?: "Dhuhr"
                val prayerNameUr = intent.getStringExtra(EXTRA_PRAYER_NAME_UR) ?: "نماز"
                val isFajr = intent.getBooleanExtra(EXTRA_IS_FAJR, prayerKey.equals("Fajr", ignoreCase = true))
                val adhanAsset = intent.getStringExtra(EXTRA_ADHAN_ASSET) ?: ""
                val adhanUrl = intent.getStringExtra(EXTRA_ADHAN_URL) ?: ""
                val adhanLength = intent.getStringExtra(EXTRA_ADHAN_LENGTH) ?: "full"

                when (type) {
                    "adhan" -> showAdhanNotification(
                        context,
                        id,
                        prayerNameUr,
                        adhanUrl,
                        adhanLength,
                        isFajr,
                        adhanAsset
                    )
                    "prayer_check" -> showPrayerCheckNotification(context, id, prayerKey, prayerNameUr)
                    else -> showGeneralNotification(context, id, title, body)
                }
            } finally {
                try {
                    if (wl?.isHeld == true) wl.release()
                } catch (_: Exception) {}
            }
        }
    }
}
