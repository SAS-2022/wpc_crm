package com.wisora.wpc

import android.app.ActivityManager
import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.app.usage.UsageStatsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * "wpc/device": what can stop background tracking on this phone (2026-10-19,
 * after a phone paused the app for hours with every normal setting fine).
 * - info: manufacturer, background restriction ("Restricted" battery usage)
 *   and the app standby bucket (45 = restricted, the deepest sleep);
 *   on Xiaomi also Autostart (true / false, null = this MIUI can't tell).
 * - openBackgroundSettings: the maker's auto-start / sleeping-apps page when
 *   known, else the app's settings page.
 * - openBatterySettings: the app's own battery page (Xiaomi: "Battery saver"
 *   with "No restrictions", found on a Redmi with HyperOS 2, 2026-10-21),
 *   else the app's settings page.
 */
// FlutterFragmentActivity: the fingerprint prompt (local_auth) needs it.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createOvertimeChannel()
        createCommentChannel()
        createPokeChannel()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wpc/device").setMethodCallHandler { call, result ->
            when (call.method) {
                "info" -> result.success(info())
                "openBackgroundSettings" -> result.success(openBackgroundSettings())
                "openBatterySettings" -> result.success(openBatterySettings())
                "scheduleWatchdog" -> {
                    TrackingWatchdogWorker.schedule(applicationContext)
                    result.success(true)
                }
                // A poke while the app is open (FCM shows nothing then): ring + vibrate here.
                "pokeRing" -> result.success(pokeRing())
                // The app was opened: stop the poke alarm (poke.dart).
                "pokeStop" -> {
                    PokeAlarmService.stopFromApp(this)
                    result.success(true)
                }
                "cancelWatchdog" -> {
                    TrackingWatchdogWorker.cancel(applicationContext)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Overtime alerts (2026-10-25, "Start overtime?" / driving overtime
     * started): their own sound (res/raw/overtime_alert), high importance
     * (pops up), shown in full on the lock screen. The server sends these
     * pushes with channel "overtime" (functions/index.js OVERTIME_PUSH).
     */
    private fun createOvertimeChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel("overtime") != null) return
        val arabic = Locale.getDefault().language == "ar"
        val channel = NotificationChannel(
            "overtime",
            if (arabic) "العمل الإضافي" else "Overtime",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = if (arabic) "سؤال بدء العمل الإضافي وبدء العمل الإضافي أثناء القيادة" else "Start overtime? and driving overtime started"
            setSound(
                Uri.parse("android.resource://$packageName/raw/overtime_alert"),
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            enableVibration(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    /**
     * Visit comments and replies (2026-11-05): their own sound
     * (res/raw/comment_alert). The server sends them with channel "comments"
     * (functions/index.js COMMENT_PUSH).
     */
    private fun createCommentChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel("comments") != null) return
        val arabic = Locale.getDefault().language == "ar"
        val channel = NotificationChannel(
            "comments",
            if (arabic) "التعليقات على الزيارات" else "Visit comments",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = if (arabic) "تعليق أو رد على زيارة" else "A comment or reply on a visit"
            setSound(
                Uri.parse("android.resource://$packageName/raw/comment_alert"),
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            enableVibration(true)
        }
        manager.createNotificationChannel(channel)
    }

    /**
     * Poke (2026-12-20): channel "poke_alarm" only vibrates and shows the
     * text; the sound is played by the app itself on the ALARM stream
     * (PokeAlarm.kt), because Android plays channel sounds as notifications.
     * The first test channel "poke" (sound on the channel) is removed.
     */
    private fun createPokeChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel("poke") != null) manager.deleteNotificationChannel("poke")
        if (manager.getNotificationChannel("poke_ringing") != null) manager.deleteNotificationChannel("poke_ringing")
        if (manager.getNotificationChannel("poke_alarm") != null) return
        val arabic = Locale.getDefault().language == "ar"
        val channel = NotificationChannel(
            "poke_alarm",
            if (arabic) "تنبيه المدير" else "Poke from your manager",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = if (arabic) "تنبيه عالٍ من مديرك عند التأخر" else "A loud reminder from your manager when you are late"
            setSound(null, null)
            enableVibration(true)
            vibrationPattern = PokeAlarm.VIBRATION
            setBypassDnd(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    private fun pokeRing(): Boolean {
        PokeAlarm.play(this)
        return true
    }

    private fun info(): Map<String, Any?> {
        var restricted: Boolean? = null
        var bucket: Int? = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            restricted = am.isBackgroundRestricted
            val usage = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            bucket = usage.appStandbyBucket
        }
        return mapOf(
            "manufacturer" to Build.MANUFACTURER.lowercase(),
            // Phone status (2026-11-02): "23021RAAEG" and the name the owner
            // sees in Settings ("Redmi Note 12"), when the maker sets one.
            "model" to Build.MODEL,
            "deviceName" to try {
                android.provider.Settings.Global.getString(contentResolver, "device_name")
            } catch (e: Exception) {
                null
            },
            "os" to "Android ${Build.VERSION.RELEASE}",
            "backgroundRestricted" to restricted,
            "standbyBucket" to bucket,
            "autostart" to xiaomiAutostart(),
        )
    }

    /**
     * MIUI keeps Autostart as its own app-op (10008), readable through the
     * hidden AppOpsManager.checkOpNoThrow (2026-10-21). Allowed = on,
     * ignored = off; anything else (other makers, a MIUI that changed it) = null.
     */
    private fun xiaomiAutostart(): Boolean? {
        val maker = Build.MANUFACTURER.lowercase()
        if (!(maker.contains("xiaomi") || maker.contains("redmi") || maker.contains("poco"))) return null
        return try {
            val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val check = AppOpsManager::class.java.getMethod(
                "checkOpNoThrow", Int::class.javaPrimitiveType, Int::class.javaPrimitiveType, String::class.java,
            )
            when (check.invoke(ops, 10008, applicationInfo.uid, packageName) as Int) {
                AppOpsManager.MODE_ALLOWED -> true
                AppOpsManager.MODE_IGNORED -> false
                else -> null
            }
        } catch (_: Exception) {
            null
        }
    }

    /** The app's battery page; true when the maker's own page opened. */
    private fun openBatterySettings(): Boolean {
        val maker = Build.MANUFACTURER.lowercase()
        if (maker.contains("xiaomi") || maker.contains("redmi") || maker.contains("poco")) {
            try {
                startActivity(
                    Intent()
                        .setComponent(ComponentName("com.miui.securitycenter", "com.miui.powercenter.legacypowerrank.PowerDetailActivity"))
                        .putExtra("package_name", packageName)
                        .putExtra("package_label", applicationInfo.loadLabel(packageManager).toString())
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                return true
            } catch (_: Exception) {
                // Older MIUI: the app settings page has Battery saver too.
            }
        }
        startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        return false
    }

    /**
     * Known auto-start / background pages per maker; true when one opened.
     * 2026-11-04 (user: the button opened the wrong place on some phones):
     * more pages per maker, newest first; Motorola and Tecno / Infinix / itel
     * added. On Oppo / Realme / OnePlus with Android 12+ and on Motorola the
     * switches live on the app's own page (Battery usage), so that opens.
     * The app also shows numbered steps (phone_setup_guide.dart).
     */
    private fun openBackgroundSettings(): Boolean {
        val maker = Build.MANUFACTURER.lowercase()
        val xiaomi = maker.contains("xiaomi") || maker.contains("redmi") || maker.contains("poco")
        val oplus = maker.contains("oppo") || maker.contains("realme") || maker.contains("oneplus")
        val appPageFirst = maker.contains("motorola") || (oplus && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S)
        val candidates: List<ComponentName> = when {
            appPageFirst -> emptyList()
            xiaomi -> listOf(
                ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            )
            maker.contains("samsung") -> listOf(
                ComponentName("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity"),
                ComponentName("com.samsung.android.sm", "com.samsung.android.sm.battery.ui.BatteryActivity"),
            )
            maker.contains("honor") -> listOf(
                ComponentName("com.hihonor.systemmanager", "com.hihonor.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
                ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            )
            maker.contains("huawei") -> listOf(
                ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
                ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.optimize.process.ProtectActivity"),
            )
            oplus -> listOf(
                ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
                ComponentName("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"),
                ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity"),
                ComponentName("com.oplus.safecenter", "com.oplus.safecenter.permission.startup.StartupAppListActivity"),
                ComponentName("com.oneplus.security", "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity"),
            )
            maker.contains("vivo") -> listOf(
                // Android 12+: "Background power consumption management".
                ComponentName("com.vivo.abe", "com.vivo.applicationbehaviorengine.ui.ExcessivePowerManagerActivity"),
                ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
                ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"),
                ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"),
            )
            maker.contains("tecno") || maker.contains("infinix") || maker.contains("itel") -> listOf(
                ComponentName("com.transsion.phonemaster", "com.cyin.himgr.autostart.AutoStartActivity"),
            )
            else -> emptyList()
        }
        for (c in candidates) {
            try {
                val intent = Intent().setComponent(c).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                // Only pages this phone really has (no "app not found" screen).
                if (intent.resolveActivity(packageManager) == null) continue
                startActivity(intent)
                return true
            } catch (_: Exception) {
                // Not exported on this version: try the next one.
            }
        }
        startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        return false
    }

}
