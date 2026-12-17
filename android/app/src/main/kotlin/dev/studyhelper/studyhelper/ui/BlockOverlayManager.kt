package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper

/**
 * Instant WindowManager overlay (`TYPE_APPLICATION_OVERLAY`) that renders over
 * any foreground app without being blocked by Android 10+ background activity
 * launch restrictions.
 */
class BlockOverlayManager(
    private val context: Context,
    private val dbHelper: EngineDatabaseHelper,
    private val onGoHome: () -> Unit,
) {
    private val windowManager =
        context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val handler = Handler(Looper.getMainLooper())

    private var overlayView: View? = null
    private var timerView: TextView? = null
    private var quoteView: TextView? = null

    private val tickRunnable = object : Runnable {
        override fun run() {
            if (!updateCountdown()) {
                dismiss()
                return
            }
            handler.postDelayed(this, 1000L)
        }
    }

    fun canDraw(): Boolean = Settings.canDrawOverlays(context)

    fun isShowing(): Boolean = overlayView != null

    fun show(badgeLabel: String, subtitle: String) {
        handler.post {
            if (overlayView != null) {
                updateCountdown()
                return@post
            }
            if (!canDraw()) return@post

            val root = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setBackgroundColor(Color.parseColor("#14100F"))
                setPadding(72, 96, 72, 96)
            }

            val badge = TextView(context).apply {
                text = badgeLabel
                textSize = 12f
                setTextColor(Color.parseColor("#B79BE0"))
                typeface = Typeface.DEFAULT_BOLD
                letterSpacing = 0.12f
                gravity = Gravity.CENTER
            }

            val title = TextView(context).apply {
                text = "Take a Breath"
                textSize = 32f
                setTextColor(Color.parseColor("#F2EAE4"))
                typeface = Typeface.create("sans-serif-light", Typeface.NORMAL)
                gravity = Gravity.CENTER
                setPadding(0, 20, 0, 10)
            }

            val sub = TextView(context).apply {
                text = subtitle
                textSize = 15f
                setTextColor(Color.parseColor("#A89D96"))
                gravity = Gravity.CENTER
                setPadding(0, 0, 0, 36)
            }

            val timer = TextView(context).apply {
                text = "00:00"
                textSize = 52f
                setTextColor(Color.parseColor("#F2EAE4"))
                typeface = Typeface.DEFAULT_BOLD
                gravity = Gravity.CENTER
                setPadding(0, 12, 0, 28)
            }
            timerView = timer

            val quoteCardBg = GradientDrawable().apply {
                setColor(Color.parseColor("#1E1917"))
                cornerRadius = 42f
                setStroke(2, Color.parseColor("#332B28"))
            }
            val quote = TextView(context).apply {
                text = QuotesRepository.randomQuote()
                textSize = 15f
                setTextColor(Color.parseColor("#F2EAE4"))
                typeface = Typeface.create("sans-serif", Typeface.ITALIC)
                gravity = Gravity.CENTER
                background = quoteCardBg
                setPadding(44, 32, 44, 32)
            }
            quoteView = quote

            val breathPrompt = TextView(context).apply {
                text = "Inhale 4s  •  Hold 4s  •  Exhale 6s"
                textSize = 14f
                setTextColor(Color.parseColor("#8FCBE6"))
                gravity = Gravity.CENTER
                setPadding(0, 28, 0, 52)
            }

            val btnBg = GradientDrawable().apply {
                setColor(Color.parseColor("#B79BE0"))
                cornerRadius = 999f
            }
            val homeButton = Button(context).apply {
                text = "Return Home"
                textSize = 16f
                isAllCaps = false
                setTextColor(Color.parseColor("#1A1220"))
                background = btnBg
                setPadding(72, 32, 72, 32)
                setOnClickListener {
                    dismiss()
                    onGoHome()
                }
            }

            root.addView(badge)
            root.addView(title)
            root.addView(sub)
            root.addView(timer)
            root.addView(quote)
            root.addView(breathPrompt)
            root.addView(homeButton)

            val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            }

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                layoutType,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
                PixelFormat.TRANSLUCENT,
            )

            try {
                windowManager.addView(root, params)
                overlayView = root
                handler.removeCallbacks(tickRunnable)
                handler.post(tickRunnable)
                Log.i(TAG, "BlockOverlay displayed ($badgeLabel)")
            } catch (e: Exception) {
                Log.w(TAG, "Failed to show overlay: ${e.message}")
                overlayView = null
            }
        }
    }

    fun dismiss() {
        handler.post {
            handler.removeCallbacks(tickRunnable)
            overlayView?.let { view ->
                try {
                    windowManager.removeView(view)
                } catch (_: Exception) {
                }
            }
            overlayView = null
            timerView = null
            quoteView = null
        }
    }

    private fun updateCountdown(): Boolean {
        val now = SystemClock.elapsedRealtime()
        val focusRemaining = dbHelper.getFocusState().remainingSeconds(now)
        val cooldownRemaining = dbHelper.getAntiDoomState().cooldownRemainingSeconds(now)
        val overnightRemaining = dbHelper.getOvernightState().remainingSecondsUntilWake()
        val remaining = maxOf(focusRemaining, cooldownRemaining, overnightRemaining)
        if (remaining <= 0L) return false

        val hours = remaining / 3600L
        val mins = (remaining % 3600L) / 60L
        val secs = remaining % 60L
        timerView?.text = if (hours > 0L) {
            String.format("%d:%02d:%02d", hours, mins, secs)
        } else {
            String.format("%02d:%02d", mins, secs)
        }
        return true
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
    }
}
