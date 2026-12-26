package com.quranenoor.noor_e_quran_flutter

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.PlaybackParams
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private var activeInstance: MainActivity? = null

        fun stopAudioFromBroadcast() {
            activeInstance?.runOnUiThread {
                activeInstance?.releasePlayer()
                activeInstance?.methodChannel?.invokeMethod("onCompleted", null)
            }
        }
    }

    private val CHANNEL = "com.quranenoor/audio"
    private val AUDIO_CHANNEL_ID = "noor_audio_channel"
    private val PRAYER_CHANNEL_ID = "noor_prayer_check_channel"
    private val AUDIO_NOTIF_ID = 78601

    private var mediaPlayer: MediaPlayer? = null
    private var methodChannel: MethodChannel? = null
    private var currentSpeed: Float = 1.0f
    private var currentVolume: Float = 1.0f
    private var isPrepared: Boolean = false
    private val mainHandler = Handler(Looper.getMainLooper())

    private val progressRunnable = object : Runnable {
        override fun run() {
            val mp = mediaPlayer
            if (mp != null && isPrepared) {
                try {
                    if (mp.isPlaying) {
                        val pos = mp.currentPosition
                        val dur = mp.duration.coerceAtLeast(0)
                        methodChannel?.invokeMethod(
                            "onProgress",
                            mapOf("positionMs" to pos, "durationMs" to dur)
                        )
                        mainHandler.postDelayed(this, 250)
                        return
                    }
                } catch (_: Exception) {}
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        requestNotificationPermissionIfNeeded()
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    1001
                )
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        activeInstance = this
        ensureNotificationChannels()

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    val url = call.argument<String>("url")
                    val title = call.argument<String>("title") ?: "نورِ قرآن"
                    val subtitle = call.argument<String>("subtitle") ?: ""
                    val isAdhan = call.argument<Boolean>("isAdhan") ?: false
                    if (url.isNullOrBlank()) {
                        result.error("INVALID_URL", "Audio URL is required", null)
                    } else {
                        playUrl(url, title, subtitle, isAdhan, result)
                    }
                }
                "pause" -> {
                    try {
                        mediaPlayer?.takeIf { isPrepared && it.isPlaying }?.pause()
                        mainHandler.removeCallbacks(progressRunnable)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("PAUSE_ERR", e.message, null)
                    }
                }
                "resume" -> {
                    try {
                        mediaPlayer?.takeIf { isPrepared && !it.isPlaying }?.start()
                        mainHandler.removeCallbacks(progressRunnable)
                        mainHandler.post(progressRunnable)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("RESUME_ERR", e.message, null)
                    }
                }
                "stop" -> {
                    releasePlayer()
                    result.success(null)
                }
                "seek" -> {
                    val posMs = call.argument<Int>("positionMs") ?: 0
                    try {
                        mediaPlayer?.takeIf { isPrepared }?.seekTo(posMs)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("SEEK_ERR", e.message, null)
                    }
                }
                "setSpeed" -> {
                    val speed = (call.argument<Double>("speed") ?: 1.0).toFloat().coerceIn(0.5f, 2.0f)
                    currentSpeed = speed
                    applyPlaybackParams()
                    result.success(null)
                }
                "setVolume" -> {
                    val vol = (call.argument<Double>("volume") ?: 1.0).toFloat().coerceIn(0.0f, 1.0f)
                    currentVolume = vol
                    try {
                        mediaPlayer?.setVolume(currentVolume, currentVolume)
                    } catch (_: Exception) {}
                    result.success(null)
                }
                "setKeepScreenOn" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    runOnUiThread {
                        if (enabled) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                    }
                    result.success(null)
                }
                "showPrayerCheckNotification" -> {
                    val prayerKey = call.argument<String>("prayerKey") ?: "Dhuhr"
                    val prayerNameUr = call.argument<String>("prayerNameUr") ?: "ظہر"
                    val notifId = 78610 + prayerKey.hashCode().and(0xFF)
                    NotificationAlarmReceiver.showPrayerCheckNotification(this, notifId, prayerKey, prayerNameUr)
                    result.success(null)
                }
                "scheduleAlarms" -> {
                    val alarmsJson = call.argument<String>("alarmsJson") ?: "[]"
                    NotificationScheduler.scheduleAll(this, alarmsJson)
                    result.success(true)
                }
                "cancelAllAlarms" -> {
                    NotificationScheduler.cancelAll(this)
                    NotificationAlarmReceiver.stopBackgroundAdhan(this)
                    result.success(true)
                }
                "showTestNotification" -> {
                    val title = call.argument<String>("title") ?: "نورِ قرآن — نوٹیفکیشن ٹیسٹ"
                    val body = call.argument<String>("body") ?: "الحمد للہ! آپ کے تمام نوٹیفکیشنز اور ہلکی تسبیح کلک آواز بالکل درست کام کر رہی ہے۔"
                    NotificationAlarmReceiver.showGeneralNotification(this, 78690, title, body)
                    result.success(true)
                }
                "showTestAdhanNotification" -> {
                    val prayerNameUr = call.argument<String>("prayerNameUr") ?: "ظہر"
                    val isFajr = call.argument<Boolean>("isFajr") ?: false
                    val adhanAsset = call.argument<String>("adhanAsset") ?: ""
                    val adhanUrl = call.argument<String>("adhanUrl") ?: ""
                    val adhanLength = call.argument<String>("adhanLength") ?: "half"
                    NotificationAlarmReceiver.showAdhanNotification(
                        this,
                        if (isFajr) 78692 else 78691,
                        prayerNameUr,
                        adhanUrl,
                        adhanLength,
                        isFajr,
                        adhanAsset
                    )
                    result.success(true)
                }
                "stopBackgroundAdhan" -> {
                    NotificationAlarmReceiver.stopBackgroundAdhan(this, 78691)
                    result.success(true)
                }
                "areNotificationsEnabled" -> {
                    val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
                    result.success(enabled)
                }
                "requestNotificationPermission" -> {
                    requestNotificationPermissionIfNeeded()
                    val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
                    result.success(enabled)
                }
                "openNotificationSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                    } catch (_: Exception) {}
                    result.success(true)
                }
                "playTasbeehClick" -> {
                    try {
                        val mp = MediaPlayer.create(this, R.raw.tasbeeh_click)
                        mp?.setVolume(0.75f, 0.75f)
                        mp?.setOnCompletionListener { it.release() }
                        mp?.start()
                    } catch (_: Exception) {}
                    result.success(null)
                }
                "openExternalUrl" -> {
                    val url = call.argument<String>("url") ?: ""
                    if (url.isNotBlank()) {
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, android.net.Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        } catch (_: Exception) {}
                    }
                    result.success(true)
                }
                "shareCardToWhatsApp" -> {
                    val text = call.argument<String>("text") ?: ""
                    try {
                        val sendIntent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                            setPackage("com.whatsapp")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        try {
                            startActivity(sendIntent)
                        } catch (_: Exception) {
                            val fallback = Intent.createChooser(
                                Intent(Intent.ACTION_SEND).apply {
                                    type = "text/plain"
                                    putExtra(Intent.EXTRA_TEXT, text)
                                },
                                "Share via"
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(fallback)
                        }
                    } catch (_: Exception) {}
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun ensureNotificationChannels() {
        NotificationScheduler.ensureChannels(this)
    }

    private fun showAudioNotification(title: String, subtitle: String, isAdhan: Boolean) {
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val deleteIntent = Intent(this, PrayerActionReceiver::class.java).apply {
                action = PrayerActionReceiver.ACTION_STOP_AUDIO_SWIPE
            }
            val deletePending = PendingIntent.getBroadcast(
                this,
                AUDIO_NOTIF_ID,
                deleteIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val builder = NotificationCompat.Builder(this, AUDIO_CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(if (isAdhan) "$subtitle • بند کرنے کے لیے سلائیڈ کریں" else subtitle)
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setOngoing(false) // Swipe/slide dismisses & stops Azan/Tilawat immediately
                .setDeleteIntent(deletePending)

            nm.notify(AUDIO_NOTIF_ID, builder.build())
        } catch (_: Exception) {}
    }

    private fun showPrayerCheckNotification(prayerKey: String, prayerNameUr: String) {
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val notifId = 78610 + prayerKey.hashCode().and(0xFF)

            val yesIntent = Intent(this, PrayerActionReceiver::class.java).apply {
                action = PrayerActionReceiver.ACTION_PRAYER_YES
                putExtra(PrayerActionReceiver.EXTRA_PRAYER_KEY, prayerKey)
                putExtra(PrayerActionReceiver.EXTRA_NOTIF_ID, notifId)
            }
            val noIntent = Intent(this, PrayerActionReceiver::class.java).apply {
                action = PrayerActionReceiver.ACTION_PRAYER_NO
                putExtra(PrayerActionReceiver.EXTRA_PRAYER_KEY, prayerKey)
                putExtra(PrayerActionReceiver.EXTRA_NOTIF_ID, notifId)
            }

            val yesPending = PendingIntent.getBroadcast(
                this, notifId * 2, yesIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val noPending = PendingIntent.getBroadcast(
                this, notifId * 2 + 1, noIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val notif = NotificationCompat.Builder(this, PRAYER_CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("🕌 کیا آپ نے نمازِ $prayerNameUr پڑھ لی؟")
                .setContentText("یہیں سے ہاں یا نہیں منتخب کریں — آپ کی ماہانہ و سالانہ نماز ہسٹری محفوظ ہو جائے گی۔")
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .addAction(0, "✅ ہاں، پڑھ لی", yesPending)
                .addAction(0, "❌ نہیں", noPending)
                .build()

            nm.notify(notifId, notif)
        } catch (_: Exception) {}
    }

    private fun playUrl(
        url: String,
        title: String,
        subtitle: String,
        isAdhan: Boolean,
        result: MethodChannel.Result
    ) {
        releasePlayer()
        try {
            val mp = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .build()
                )
                setDataSource(url)
                setOnPreparedListener { player ->
                    isPrepared = true
                    try {
                        player.setVolume(currentVolume, currentVolume)
                        applyPlaybackParams()
                        player.start()
                        showAudioNotification(title, subtitle, isAdhan)
                        mainHandler.post {
                            methodChannel?.invokeMethod(
                                "onPrepared",
                                mapOf("durationMs" to player.duration.coerceAtLeast(0))
                            )
                            mainHandler.removeCallbacks(progressRunnable)
                            mainHandler.post(progressRunnable)
                        }
                    } catch (e: Exception) {
                        mainHandler.post {
                            methodChannel?.invokeMethod("onError", mapOf("message" to e.message))
                        }
                    }
                }
                setOnCompletionListener {
                    mainHandler.removeCallbacks(progressRunnable)
                    cancelAudioNotification()
                    mainHandler.post {
                        methodChannel?.invokeMethod("onCompleted", null)
                    }
                }
                setOnErrorListener { _, what, extra ->
                    mainHandler.removeCallbacks(progressRunnable)
                    cancelAudioNotification()
                    mainHandler.post {
                        methodChannel?.invokeMethod(
                            "onError",
                            mapOf("message" to "MediaPlayer error ($what/$extra)")
                        )
                    }
                    true
                }
                prepareAsync()
            }
            mediaPlayer = mp
            result.success(null)
        } catch (e: Exception) {
            releasePlayer()
            result.error("PLAY_ERR", e.message, null)
        }
    }

    private fun cancelAudioNotification() {
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.cancel(AUDIO_NOTIF_ID)
        } catch (_: Exception) {}
    }

    private fun applyPlaybackParams() {
        val mp = mediaPlayer ?: return
        if (isPrepared && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val params = mp.playbackParams ?: PlaybackParams()
                params.speed = currentSpeed
                mp.playbackParams = params
            } catch (_: Exception) {}
        }
    }

    private fun releasePlayer() {
        mainHandler.removeCallbacks(progressRunnable)
        cancelAudioNotification()
        isPrepared = false
        try {
            mediaPlayer?.let {
                if (it.isPlaying) it.stop()
                it.reset()
                it.release()
            }
        } catch (_: Exception) {}
        mediaPlayer = null
    }

    override fun onDestroy() {
        if (activeInstance == this) activeInstance = null
        releasePlayer()
        super.onDestroy()
    }
}
