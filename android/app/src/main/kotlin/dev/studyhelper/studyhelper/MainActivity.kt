package dev.studyhelper.studyhelper

import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import dev.studyhelper.studyhelper.bridge.AppThemeMode
import dev.studyhelper.studyhelper.bridge.StudyHelperHostApi
import dev.studyhelper.studyhelper.bridge.StudyHelperHostApiImpl
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.service.StudyHelperAccessibilityService
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val savedRaw = prefs.getInt(KEY_THEME_MODE, AppThemeMode.DARK.raw)
        val isDark = when (AppThemeMode.ofRaw(savedRaw)) {
            AppThemeMode.LIGHT -> false
            AppThemeMode.DARK -> true
            else -> (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                Configuration.UI_MODE_NIGHT_YES
        }

        // Prevent white flash on cold start and configure edge-to-edge system bars.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        val bgColor = if (isDark) Color.parseColor("#0A0A0D") else Color.parseColor("#EFEFF4")
        window.setBackgroundDrawable(ColorDrawable(bgColor))
        if (Build.VERSION.SDK_INT < 35) {
            @Suppress("DEPRECATION")
            window.statusBarColor = Color.TRANSPARENT
            @Suppress("DEPRECATION")
            window.navigationBarColor = Color.TRANSPARENT
        }
        WindowCompat.getInsetsController(window, window.decorView).apply {
            isAppearanceLightStatusBars = !isDark
            isAppearanceLightNavigationBars = !isDark
        }

        val invisible = prefs.getBoolean(KEY_INVISIBLE_WINDOW, false)
        applyInvisibleWindow(invisible)

        super.onCreate(savedInstanceState)
    }

    fun applyInvisibleWindow(enabled: Boolean) {
        if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        val am = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        am?.appTasks?.forEach { task ->
            runCatching { task.setExcludeFromRecents(enabled) }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        StudyHelperHostApi.setUp(
            flutterEngine.dartExecutor.binaryMessenger,
            StudyHelperHostApiImpl(this),
        )
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dev.studyhelper/usage_diagnostics",
        ).setMethodCallHandler { call, result ->
            if (call.method == "getDiagnostics") {
                val engine = StudyHelperAccessibilityService.activeUsageLimitEngine
                val entries = engine?.snapshotDiagnostics()?.map { e ->
                    mapOf(
                        "packageName" to e.packageName,
                        "usedMsToday" to e.usedMsToday,
                        "limitMs" to e.limitMs,
                        "dataSource" to e.dataSource,
                        "launchCount" to e.launchCount,
                        "launchLimit" to e.launchLimit,
                        "nextEnforcementMs" to e.nextEnforcementMs,
                        "lastDecision" to e.lastDecision,
                        "lastReason" to e.lastReason,
                    )
                } ?: emptyList()
                result.success(
                    mapOf(
                        "serviceRunning" to (engine != null),
                        "lastEvents" to (engine?.lastEventsSummary ?: "service_inactive"),
                        "entries" to entries,
                    ),
                )
            } else {
                result.notImplemented()
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == StudyHelperHostApiImpl.REQ_VPN_CONSENT && resultCode == Activity.RESULT_OK) {
            EngineForegroundService.sync(this)
            BlackholeVpnService.sync(this)
        }
    }

    companion object {
        const val PREFS_NAME = "studyhelper_prefs"
        const val KEY_THEME_MODE = "theme_mode"
        const val KEY_INVISIBLE_WINDOW = "invisible_window"
    }
}
