package com.wisora.wpc

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.pm.ServiceInfo
import android.os.IBinder
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/**
 * Poke (2026-12-20): a manager's loud nudge to someone late. Android plays a
 * notification channel's sound as a NOTIFICATION even when the channel asks
 * for the alarm usage (seen on Android 17: SystemUI played it with
 * USAGE_NOTIFICATION, so silent mode would mute it). So the app plays the
 * alarm itself, on the ALARM stream (rings on silent / vibrate), and the
 * "poke_alarm" channel only vibrates and shows the text.
 */
object PokeAlarm {
    /** Off / on in ms: four long buzzes. */
    val VIBRATION = longArrayOf(0, 800, 300, 800, 300, 800, 300, 1200)

    private var player: MediaPlayer? = null

    /** Longest ringing: until the app is opened, Stop is tapped or this passes. */
    const val MAX_RING_MS = 60_000L

    private val handler = Handler(Looper.getMainLooper())
    private var onDone: (() -> Unit)? = null

    /**
     * Rings res/raw/poke_alert over and over on the alarm volume and vibrates,
     * until [stop] or [MAX_RING_MS]; [done] once it ends (either way).
     */
    fun play(context: Context, done: () -> Unit = {}) {
        val app = context.applicationContext
        // A new poke while ringing: start over without ending the service.
        onDone = null
        stop(app)
        onDone = done
        try {
            val mp = MediaPlayer()
            player = mp
            mp.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            mp.setDataSource(app, Uri.parse("android.resource://${app.packageName}/raw/poke_alert"))
            mp.isLooping = true
            mp.setOnErrorListener { _, _, _ ->
                stop(app)
                true
            }
            mp.prepare()
            mp.start()
        } catch (e: Exception) {
            stop(app)
            return
        }
        vibrate(app)
        handler.postDelayed({ stop(app) }, MAX_RING_MS)
    }

    val ringing: Boolean get() = player != null

    /** Stops the ringing (Stop button, app opened, "I'm on my way", or the time limit). */
    fun stop(context: Context) {
        handler.removeCallbacksAndMessages(null)
        try {
            player?.stop()
        } catch (_: Exception) {
        }
        try {
            player?.release()
        } catch (_: Exception) {
        }
        player = null
        // Android cancels a vibration only through the same Vibrator(Manager)
        // that started it (the call carries that instance's token): a vibrator
        // from another context was ignored and the buzz went on until the
        // screen locked (2026-12-21). So cancel the one that started it.
        try {
            buzzing?.cancel()
        } catch (_: Exception) {
        }
        buzzing = null
        try {
            vibrator(context.applicationContext).cancel()
        } catch (_: Exception) {
        }
        val done = onDone
        onDone = null
        done?.invoke()
    }

    private fun vibrator(context: Context): Vibrator =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager).defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

    /** The vibrator that started the current buzz (see [stop]). */
    private var buzzing: Vibrator? = null

    private fun vibrate(context: Context) {
        try {
            val vibrator = vibrator(context)
            buzzing = vibrator
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(VibrationEffect.createWaveform(VIBRATION, 1))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(VIBRATION, 1)
            }
        } catch (_: Exception) {
        }
    }
}

/**
 * Gets every FCM message (same broadcast firebase_messaging listens to, also
 * when the app is closed) and rings for pokes (data type = "poke"). The poke
 * push comes to Android as DATA only (title / body in data), so this app
 * posts the one notice itself, with a Stop button. Android 17 mutes sound
 * from an app in the background ("AudioHardening") unless a foreground
 * service other than shortService runs, so the ringing runs in a
 * mediaPlayback foreground service; a high-priority FCM message may start
 * one from the background.
 */
class PokeAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.getStringExtra("type") != "poke") return
        val service = Intent(context, PokeAlarmService::class.java)
            .putExtra("title", intent.getStringExtra("title"))
            .putExtra("body", intent.getStringExtra("body"))
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(service)
            } else {
                context.startService(service)
            }
        } catch (e: Exception) {
            // Not allowed to start it: show the notice and try to ring anyway.
            PokeAlarmService.post(context, service.getStringExtra("title"), service.getStringExtra("body"), ringing = false)
            PokeAlarm.play(context)
        }
    }
}

/**
 * The poke notice ("<manager> poked you" + Stop) while the alarm rings (until
 * the app is opened, Stop is tapped or a minute passes); afterwards the
 * notice stays, without Stop, until opened or swiped. Opening the app stops
 * the ringing and removes the notice (the app shows a pop-up instead).
 */
class PokeAlarmService : Service() {
    private var title: String? = null
    private var body: String? = null
    private var started = false
    private var dismiss = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            dismiss = intent.getBooleanExtra("dismiss", false)
            PokeAlarm.stop(this) // calls done()
            if (!started) stopSelf()
            return START_NOT_STICKY
        }
        dismiss = false
        title = intent?.getStringExtra("title")
        body = intent?.getStringExtra("body")
        val notice = build(this, title, body, ringing = true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTICE_ID, notice, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else {
            startForeground(NOTICE_ID, notice)
        }
        started = true
        running = true
        PokeAlarm.play(this) { done() }
        return START_NOT_STICKY
    }

    private fun done() {
        running = false
        if (dismissNext) dismiss = true
        if (dismiss) {
            // The app was opened: it shows the poke itself, so the notice goes.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(NOTICE_ID)
        } else {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_DETACH)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(false)
            }
            // Same notice, now without Stop and without a new buzz.
            post(this, title, body, ringing = false)
        }
        stopSelf()
    }

    companion object {
        /** The poke channel (MainActivity.createPokeChannel): vibrates, no sound. */
        const val CHANNEL = "poke_alarm"
        const val NOTICE_ID = 4701
        const val ACTION_STOP = "com.wisora.wpc.POKE_STOP"

        /** True while the alarm service rings. */
        @Volatile var running = false

        /** The app was opened: stop ringing and take the notice away (MainActivity "pokeStop"). */
        fun stopFromApp(context: Context) {
            dismissNext = true
            PokeAlarm.stop(context) // the service's done() takes the notice away
            dismissNext = false
            if (!running) {
                // Rang without the service (fallback): remove a notice still showing "Stop".
                (context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(NOTICE_ID)
            }
        }

        /** Set by [stopFromApp] while it stops the ringing. */
        @Volatile private var dismissNext = false

        fun post(context: Context, title: String?, body: String?, ringing: Boolean) {
            try {
                val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                manager.notify(NOTICE_ID, build(context, title, body, ringing))
            } catch (_: Exception) {
            }
        }

        fun build(context: Context, title: String?, body: String?, ringing: Boolean): Notification {
            val arabic = java.util.Locale.getDefault().language == "ar"
            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context).setPriority(Notification.PRIORITY_MAX)
            }
            val open = context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
                PendingIntent.getActivity(context, 2, it, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            }
            builder
                .setSmallIcon(R.drawable.ic_notification)
                .setColor(0xFF00A651.toInt())
                .setContentTitle(title ?: if (arabic) "مديرك ينبهك" else "Your manager poked you")
                .setContentText(body ?: "")
                .setStyle(Notification.BigTextStyle().bigText(body ?: ""))
                .setCategory(Notification.CATEGORY_ALARM)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setContentIntent(open)
                .setOnlyAlertOnce(true)
            if (ringing) {
                val stop = PendingIntent.getService(
                    context, 1,
                    Intent(context, PokeAlarmService::class.java).setAction(ACTION_STOP),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                )
                builder.setOngoing(true)
                    .setDeleteIntent(stop)
                    .addAction(Notification.Action.Builder(null, if (arabic) "إيقاف الرنين" else "Stop ringing", stop).build())
            } else {
                builder.setOngoing(false).setAutoCancel(true)
            }
            return builder.build()
        }
    }
}
