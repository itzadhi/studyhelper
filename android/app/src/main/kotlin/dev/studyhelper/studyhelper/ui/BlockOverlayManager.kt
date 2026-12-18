package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import dev.studyhelper.studyhelper.R
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.l10n.LocaleHelper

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
    private var persistOverlay: Boolean = false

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

    fun show(badgeLabel: String, subtitle: String, persistUntilDismiss: Boolean = false) {
        handler.post {
            persistOverlay = persistOverlay || persistUntilDismiss
            if (overlayView != null) {
                updateCountdown()
                return@post
            }
            if (!canDraw()) return@post
            persistOverlay = persistUntilDismiss

            val lctx = LocaleHelper.localizedContext(context)
            val bgHex = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) "#D6060608" else "#F5060608"
            val root = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setBackgroundColor(Color.parseColor(bgHex))
                setPadding(72, 84, 72, 84)
                isFocusableInTouchMode = true
                setOnKeyListener { _, keyCode, keyEvent ->
                    if (keyCode == KeyEvent.KEYCODE_BACK && keyEvent.action == KeyEvent.ACTION_UP) {
                        pauseBackgroundMedia()
                        onGoHome()
                        true
                    } else {
                        false
                    }
                }
            }

            val doodle = _BlockDoodleView(context).apply {
                layoutParams = LinearLayout.LayoutParams(220, 220).apply {
                    bottomMargin = 20
                }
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
                text = lctx.getString(R.string.block_take_a_breath)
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
                text = if (persistUntilDismiss) {
                    if (badgeLabel.contains("PROTECTION")) {
                        lctx.getString(R.string.block_badge_protected)
                    } else {
                        lctx.getString(R.string.block_badge_blocked)
                    }
                } else {
                    "00:00"
                }
                textSize = if (persistUntilDismiss) 36f else 52f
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
                text = lctx.getString(R.string.block_breathe_prompt)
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
                text = lctx.getString(R.string.block_return_home)
                textSize = 16f
                isAllCaps = false
                setTextColor(Color.parseColor("#1A1220"))
                background = btnBg
                setPadding(72, 32, 72, 32)
                setOnClickListener {
                    pauseBackgroundMedia()
                    onGoHome()
                    handler.postDelayed({ dismiss() }, 280L)
                }
            }

            root.addView(doodle)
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

            val flags = WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_DIM_BEHIND or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    WindowManager.LayoutParams.FLAG_BLUR_BEHIND
                } else {
                    0
                }

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                layoutType,
                flags,
                PixelFormat.TRANSLUCENT,
            ).apply {
                dimAmount = 0.78f
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    blurBehindRadius = 56
                }
            }

            try {
                pauseBackgroundMedia()
                windowManager.addView(root, params)
                root.requestFocus()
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

    /**
     * Pauses background media (YouTube, Shorts, Reels) using both KEYCODE_MEDIA_PAUSE
     * and AudioFocus so Android will not shrink the player into Picture-in-Picture.
     */
    fun pauseBackgroundMedia() {
        try {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            val now = SystemClock.uptimeMillis()
            am.dispatchMediaKeyEvent(KeyEvent(now, now, KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PAUSE, 0))
            am.dispatchMediaKeyEvent(KeyEvent(now, now, KeyEvent.ACTION_UP, KeyEvent.KEYCODE_MEDIA_PAUSE, 0))

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                            .build(),
                    )
                    .build()
                am.requestAudioFocus(req)
                handler.postDelayed({ am.abandonAudioFocusRequest(req) }, 600L)
            } else {
                @Suppress("DEPRECATION")
                am.requestAudioFocus(
                    null,
                    AudioManager.STREAM_MUSIC,
                    AudioManager.AUDIOFOCUS_GAIN,
                )
            }
        } catch (_: Exception) {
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
            persistOverlay = false
        }
    }

    private fun updateCountdown(): Boolean {
        val now = SystemClock.elapsedRealtime()
        val focusRemaining = dbHelper.getFocusState().remainingSeconds(now)
        val cooldownRemaining = dbHelper.getAntiDoomState().cooldownRemainingSeconds(now)
        val overnightRemaining = dbHelper.getOvernightState().remainingSecondsUntilWake()
        val remaining = maxOf(focusRemaining, cooldownRemaining, overnightRemaining)
        if (remaining <= 0L) return persistOverlay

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

    private class _BlockDoodleView(context: Context) : View(context) {
        private val bodyPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#231C33")
            style = Paint.Style.FILL
        }
        private val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#CBB6F8")
            style = Paint.Style.STROKE
            strokeWidth = 6f
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
        }
        private val eyePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#F3F3F7")
            style = Paint.Style.FILL
        }

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val cx = width / 2f
            val cy = height / 2f
            val r = minOf(width, height) * 0.34f
            canvas.drawCircle(cx, cy, r, bodyPaint)
            canvas.drawCircle(cx, cy, r, strokePaint)
            // Calm closed eyes & smile
            canvas.drawArc(cx - r * 0.45f, cy - r * 0.12f, cx - r * 0.12f, cy + r * 0.12f, 15f, 150f, false, strokePaint)
            canvas.drawArc(cx + r * 0.12f, cy - r * 0.12f, cx + r * 0.45f, cy + r * 0.12f, 15f, 150f, false, strokePaint)
            canvas.drawArc(cx - r * 0.22f, cy + r * 0.18f, cx + r * 0.22f, cy + r * 0.42f, 15f, 150f, false, strokePaint)
            // Sparkles around doodle
            canvas.drawCircle(cx - r * 1.15f, cy - r * 0.85f, 5f, eyePaint)
            canvas.drawCircle(cx + r * 1.15f, cy - r * 0.65f, 4f, eyePaint)
        }
    }
}
