package dev.studyhelper.studyhelper.ui

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper

/**
 * Native Android block screen rendered immediately (<50ms) when a monitored app
 * hits its consecutive-use limit or is opened during an active cooldown.
 */
class BlockActivity : Activity() {

    private lateinit var dbHelper: EngineDatabaseHelper
    private lateinit var timerView: TextView
    private lateinit var subtitleView: TextView
    private val handler = Handler(Looper.getMainLooper())

    private val tickRunnable = object : Runnable {
        override fun run() {
            updateCountdown()
            handler.postDelayed(this, 1000L)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        dbHelper = EngineDatabaseHelper(this)

        val blockedName = intent.getStringExtra(EXTRA_APP_NAME) ?: "this app"
        val isFocus = intent.getBooleanExtra(EXTRA_IS_FOCUS, false)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#14100F"))
            setPadding(72, 96, 72, 96)
        }

        val badge = TextView(this).apply {
            text = if (isFocus) "FOCUS SESSION ACTIVE" else "COOLDOWN ACTIVE"
            textSize = 12f
            setTextColor(Color.parseColor("#B79BE0"))
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.12f
            gravity = Gravity.CENTER
        }

        val title = TextView(this).apply {
            text = "Take a Breath"
            textSize = 32f
            setTextColor(Color.parseColor("#F2EAE4"))
            typeface = Typeface.create("sans-serif-light", Typeface.NORMAL)
            gravity = Gravity.CENTER
            setPadding(0, 24, 0, 12)
        }

        subtitleView = TextView(this).apply {
            text = if (isFocus) {
                "$blockedName is paused while your focus session is active."
            } else {
                "You reached your consecutive-use limit on $blockedName."
            }
            textSize = 15f
            setTextColor(Color.parseColor("#A89D96"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 48)
        }

        timerView = TextView(this).apply {
            text = "05:00"
            textSize = 54f
            setTextColor(Color.parseColor("#F2EAE4"))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 16, 0, 16)
        }

        val breathPrompt = TextView(this).apply {
            text = "${QuotesRepository.randomQuote()}\n\nInhale 4s  •  Hold 4s  •  Exhale 6s"
            textSize = 14f
            setTextColor(Color.parseColor("#8FCBE6"))
            gravity = Gravity.CENTER
            setPadding(0, 24, 0, 64)
        }

        val homeBtnBg = GradientDrawable().apply {
            setColor(Color.parseColor("#B79BE0"))
            cornerRadius = 999f
        }

        val homeButton = Button(this).apply {
            text = "Return Home"
            textSize = 16f
            isAllCaps = false
            setTextColor(Color.parseColor("#1A1220"))
            background = homeBtnBg
            setPadding(64, 32, 64, 32)
            setOnClickListener { goHome() }
        }

        root.addView(badge)
        root.addView(title)
        root.addView(subtitleView)
        root.addView(timerView)
        root.addView(breathPrompt)
        root.addView(homeButton)
        setContentView(root)
    }

    override fun onResume() {
        super.onResume()
        handler.removeCallbacks(tickRunnable)
        handler.post(tickRunnable)
    }

    override fun onPause() {
        super.onPause()
        handler.removeCallbacks(tickRunnable)
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        goHome()
    }

    private fun updateCountdown() {
        val now = SystemClock.elapsedRealtime()
        val focusRemaining = dbHelper.getFocusState().remainingSeconds(now)
        val cooldownRemaining = dbHelper.getAntiDoomState().cooldownRemainingSeconds(now)
        val overnightRemaining = dbHelper.getOvernightState().remainingSecondsUntilWake()
        val remaining = maxOf(focusRemaining, cooldownRemaining, overnightRemaining)
        if (remaining <= 0L) {
            finish()
            return
        }
        val hours = remaining / 3600L
        val mins = (remaining % 3600L) / 60L
        val secs = remaining % 60L
        timerView.text = if (hours > 0L) {
            String.format("%d:%02d:%02d", hours, mins, secs)
        } else {
            String.format("%02d:%02d", mins, secs)
        }
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(home)
        finish()
    }

    companion object {
        const val EXTRA_APP_NAME = "extra_app_name"
        const val EXTRA_IS_FOCUS = "extra_is_focus"
    }
}
