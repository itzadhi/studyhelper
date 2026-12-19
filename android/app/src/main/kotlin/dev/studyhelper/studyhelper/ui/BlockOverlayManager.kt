package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Color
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
import dev.studyhelper.studyhelper.data.EngineStore
import dev.studyhelper.studyhelper.l10n.LocaleHelper

/**
 * Instant WindowManager overlay (`TYPE_APPLICATION_OVERLAY`) styled in the
 * Midnight Sketchpad doodle palette (`#14161A` canvas, `#1D2026` quote card
 * with `#525A6D` 2px ink border, `#8AA6FF` pill button, `#F5F2EB` Warm Chalk
 * text, `#5EEAD4` Mint Chalk breathing prompt, and Pip desk-lamp doodle).
 */
class BlockOverlayManager(
    private val context: Context,
    private val store: EngineStore,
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
            val root = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setBackgroundColor(Color.parseColor(CANVAS_HEX))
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

            val doodle = PipLampDoodleView(context).apply {
                layoutParams = LinearLayout.LayoutParams(224, 224).apply {
                    bottomMargin = 24
                }
            }

            val badge = TextView(context).apply {
                text = badgeLabel
                textSize = 12f
                setTextColor(Color.parseColor(COBALT_HEX))
                typeface = Typeface.DEFAULT_BOLD
                letterSpacing = 0.12f
                gravity = Gravity.CENTER
            }

            val title = TextView(context).apply {
                text = lctx.getString(R.string.block_take_a_breath)
                textSize = 30f
                setTextColor(Color.parseColor(CHALK_HEX))
                typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
                gravity = Gravity.CENTER
                setPadding(0, 18, 0, 10)
            }

            val sub = TextView(context).apply {
                text = subtitle
                textSize = 15f
                setTextColor(Color.parseColor(MUTED_HEX))
                gravity = Gravity.CENTER
                setPadding(0, 0, 0, 32)
            }

            val timer = TextView(context).apply {
                text = if (persistUntilDismiss) {
                    if (badgeLabel.contains("PROTECTION", ignoreCase = true) ||
                        badgeLabel == lctx.getString(R.string.guard_protection_badge)
                    ) {
                        lctx.getString(R.string.block_badge_protected)
                    } else {
                        lctx.getString(R.string.block_badge_blocked)
                    }
                } else {
                    "00:00"
                }
                textSize = if (persistUntilDismiss) 34f else 52f
                setTextColor(Color.parseColor(CHALK_HEX))
                typeface = Typeface.DEFAULT_BOLD
                gravity = Gravity.CENTER
                setPadding(0, 8, 0, 28)
            }
            timerView = timer

            val quoteCardBg = GradientDrawable().apply {
                setColor(Color.parseColor(CARD_HEX))
                cornerRadius = 48f
                setStroke(2, Color.parseColor(INK_BORDER_HEX))
            }
            val quote = TextView(context).apply {
                text = QuotesRepository.randomQuote()
                textSize = 15f
                setTextColor(Color.parseColor(CHALK_HEX))
                typeface = Typeface.create("sans-serif", Typeface.ITALIC)
                gravity = Gravity.CENTER
                background = quoteCardBg
                setPadding(48, 34, 48, 34)
            }
            quoteView = quote

            val breathPrompt = TextView(context).apply {
                text = lctx.getString(R.string.block_breathe_prompt)
                textSize = 14f
                setTextColor(Color.parseColor(MINT_CHALK_HEX))
                typeface = Typeface.DEFAULT_BOLD
                gravity = Gravity.CENTER
                setPadding(0, 28, 0, 48)
            }

            val btnBg = GradientDrawable().apply {
                setColor(Color.parseColor(COBALT_HEX))
                cornerRadius = 999f
            }
            val homeButton = Button(context).apply {
                text = lctx.getString(R.string.block_return_home)
                textSize = 16f
                isAllCaps = false
                typeface = Typeface.DEFAULT_BOLD
                setTextColor(Color.parseColor(ON_ACCENT_HEX))
                background = btnBg
                setPadding(76, 32, 76, 32)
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
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                layoutType,
                flags,
                PixelFormat.OPAQUE,
            )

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
        val focusRemaining = store.getFocusState().remainingSeconds(now)
        val cooldownRemaining = store.getAntiDoomState().cooldownRemainingSeconds(now)
        val overnightRemaining = store.getOvernightState().remainingSecondsUntilWake()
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
        private const val CANVAS_HEX = "#14161A"
        private const val CARD_HEX = "#1D2026"
        private const val INK_BORDER_HEX = "#525A6D"
        private const val CHALK_HEX = "#F5F2EB"
        private const val MUTED_HEX = "#B3B0A6"
        private const val COBALT_HEX = "#8AA6FF"
        private const val MINT_CHALK_HEX = "#5EEAD4"
        private const val ON_ACCENT_HEX = "#111318"
    }
}
