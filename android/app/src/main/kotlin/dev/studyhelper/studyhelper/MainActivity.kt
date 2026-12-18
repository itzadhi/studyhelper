package dev.studyhelper.studyhelper

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.os.Bundle
import androidx.core.view.WindowCompat
import dev.studyhelper.studyhelper.bridge.AppThemeMode
import dev.studyhelper.studyhelper.bridge.StudyHelperHostApi
import dev.studyhelper.studyhelper.bridge.StudyHelperHostApiImpl
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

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
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = Color.TRANSPARENT
        WindowCompat.getInsetsController(window, window.decorView).apply {
            isAppearanceLightStatusBars = !isDark
            isAppearanceLightNavigationBars = !isDark
        }

        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        StudyHelperHostApi.setUp(
            flutterEngine.dartExecutor.binaryMessenger,
            StudyHelperHostApiImpl(this),
        )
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
    }
}
