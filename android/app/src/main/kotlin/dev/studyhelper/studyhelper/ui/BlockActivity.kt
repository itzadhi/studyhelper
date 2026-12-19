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
import dev.studyhelper.studyhelper.R
import dev.studyhelper.studyhelper.data.EngineStore
import dev.studyhelper.studyhelper.l10n.LocaleHelper

/**
 * Native Android block screen rendered immediately (<50ms) in the Midnight
 * Sketchpad doodle palette when overlay permission is unavailable.
 */
class BlockActivity : Activity() {

    private lateinit var store: EngineStore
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
        store = EngineStore.getInstance(this)
        val lctx = LocaleHelper.localizedContext(this)

        val blockedName = intent.getStringExtra(EXTRA_APP_NAME) ?: "this app"
        val isFocus = intent.getBooleanExtra(EXTRA_IS_FOCUS, false)
        val badgeText = intent.getStringExtra(EXTRA_BADGE_LABEL)
            ?: if (isFocus) lctx.getString(R.string.block_badge_focus) else lctx.getString(R.string.block_badge_cooldown)
        val subtitleText = intent.getStringExtra(EXTRA_SUBTITLE)
            ?: if (isFocus) {
                "$blockedName is paused while your focus session is active."
            } else {
                "$blockedName is taking a calm breather."
            }

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor(CANVAS_HEX))
            setPadding(72, 96, 72, 96)
        }

        val doodle = PipLampDoodleView(this).apply {
            layoutParams = LinearLayout.LayoutParams(224, 224).apply {
                bottomMargin = 24
            }
        }

        val badge = TextView(this).apply {
            text = badgeText
            textSize = 12f
            setTextColor(Color.parseColor(COBALT_HEX))
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.12f
            gravity = Gravity.CENTER
        }

        val title = TextView(this).apply {
            text = lctx.getString(R.string.block_take_a_breath)
            textSize = 30f
            setTextColor(Color.parseColor(CHALK_HEX))
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            gravity = Gravity.CENTER
            setPadding(0, 18, 0, 10)
        }

        subtitleView = TextView(this).apply {
            text = subtitleText
            textSize = 15f
            setTextColor(Color.parseColor(MUTED_HEX))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 32)
        }

        timerView = TextView(this).apply {
            text = "05:00"
            textSize = 52f
            setTextColor(Color.parseColor(CHALK_HEX))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 28)
        }

        val quoteCardBg = GradientDrawable().apply {
            setColor(Color.parseColor(CARD_HEX))
            cornerRadius = 48f
            setStroke(2, Color.parseColor(INK_BORDER_HEX))
        }
        val quoteView = TextView(this).apply {
            text = QuotesRepository.randomQuote()
            textSize = 15f
            setTextColor(Color.parseColor(CHALK_HEX))
            typeface = Typeface.create("sans-serif", Typeface.ITALIC)
            gravity = Gravity.CENTER
            background = quoteCardBg
            setPadding(48, 34, 48, 34)
        }

        val breathPrompt = TextView(this).apply {
            text = lctx.getString(R.string.block_breathe_prompt)
            textSize = 14f
            setTextColor(Color.parseColor(MINT_CHALK_HEX))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 28, 0, 48)
        }

        val homeBtnBg = GradientDrawable().apply {
            setColor(Color.parseColor(COBALT_HEX))
            cornerRadius = 999f
        }

        val homeButton = Button(this).apply {
            text = lctx.getString(R.string.block_return_home)
            textSize = 16f
            isAllCaps = false
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor(ON_ACCENT_HEX))
            background = homeBtnBg
            setPadding(76, 32, 76, 32)
            setOnClickListener { goHome() }
        }

        root.addView(doodle)
        root.addView(badge)
        root.addView(title)
        root.addView(subtitleView)
        root.addView(timerView)
        root.addView(quoteView)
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
        val focusRemaining = store.getFocusState().remainingSeconds(now)
        val cooldownRemaining = store.getAntiDoomState().cooldownRemainingSeconds(now)
        val overnightRemaining = store.getOvernightState().remainingSecondsUntilWake()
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
        const val EXTRA_BADGE_LABEL = "extra_badge_label"
        const val EXTRA_SUBTITLE = "extra_subtitle"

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
