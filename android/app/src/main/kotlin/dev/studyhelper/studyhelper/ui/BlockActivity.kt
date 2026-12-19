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
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import dev.studyhelper.studyhelper.R
import dev.studyhelper.studyhelper.bridge.FocusDifficulty
import dev.studyhelper.studyhelper.bridge.WaitingRoomConfig
import dev.studyhelper.studyhelper.data.EngineStore
import dev.studyhelper.studyhelper.l10n.LocaleHelper
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService

/**
 * Native Android Waiting Room rendered immediately (<50ms) in the Opal Obsidian
 * palette when overlay permission is unavailable.
 */
class BlockActivity : Activity() {

    private lateinit var store: EngineStore
    private lateinit var timerView: TextView
    private var breathingPhaseView: TextView? = null
    private var breathingCountdownView: TextView? = null
    private var challengeStatusView: TextView? = null
    private var breakButton: Button? = null
    private val choiceButtons = mutableListOf<Button>()

    private val handler = Handler(Looper.getMainLooper())
    private var waitingConfig = WaitingRoomConfig(
        mindfulBreathingEnabled = true,
        brainGameEnabled = false,
        pauseSeconds = 12L,
    )
    private var isHardFocus = false
    private var canOfferBreak = false
    private var showBreathing = false
    private var showBrainGame = false
    private var challengeSolved = true
    private var challenge: MathChallenge? = null
    private var pauseStartElapsedMs = 0L
    private var pauseDeadlineElapsedMs = 0L

    private val tickRunnable = object : Runnable {
        override fun run() {
            updateCountdown()
            handler.postDelayed(this, 1000L)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = EngineStore.getInstance(this)
        renderWaitingRoom(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        renderWaitingRoom(intent)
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

    private fun renderWaitingRoom(activeIntent: Intent) {
        val lctx = LocaleHelper.localizedContext(this)
        val blockedName = activeIntent.getStringExtra(EXTRA_APP_NAME) ?: "This app"
        val isFocusIntent = activeIntent.getBooleanExtra(EXTRA_IS_FOCUS, false)
        val focusState = store.getFocusState()
        val now = SystemClock.elapsedRealtime()
        val focusActive = focusState.isActive(now)
        val difficulty = store.getFocusDifficulty()
        waitingConfig = store.getWaitingRoomConfig()

        isHardFocus = focusActive && difficulty == FocusDifficulty.HARD
        canOfferBreak = focusActive && !isHardFocus && !focusState.locked
        showBreathing = !isHardFocus && waitingConfig.mindfulBreathingEnabled
        showBrainGame = !isHardFocus && waitingConfig.brainGameEnabled
        challengeSolved = !showBrainGame
        challenge = if (showBrainGame) WaitingRoomChallenge.generateMathChallenge() else null

        val initialPauseSeconds = when {
            isHardFocus -> 0
            focusActive && difficulty == FocusDifficulty.INCREASING -> store.nextIncreasingDelaySeconds()
            showBreathing || canOfferBreak -> waitingConfig.pauseSeconds.toInt().coerceAtLeast(0)
            else -> 0
        }
        pauseStartElapsedMs = now
        pauseDeadlineElapsedMs = now + initialPauseSeconds * 1000L

        val badgeText = activeIntent.getStringExtra(EXTRA_BADGE_LABEL)
            ?: if (isFocusIntent || focusActive) {
                lctx.getString(R.string.block_badge_focus)
            } else {
                lctx.getString(R.string.block_badge_cooldown)
            }
        val subtitleText = activeIntent.getStringExtra(EXTRA_SUBTITLE)
            ?: if (isFocusIntent || focusActive) {
                "Your focus session is protecting this time."
            } else {
                "Take a calm moment before stepping back in."
            }

        choiceButtons.clear()
        breathingPhaseView = null
        breathingCountdownView = null
        challengeStatusView = null
        breakButton = null

        val scroll = ScrollView(this).apply {
            isFillViewport = true
            setBackgroundColor(Color.parseColor(CANVAS_HEX))
        }
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor(CANVAS_HEX))
            setPadding(64, 72, 64, 72)
        }

        val doodle = PipLampDoodleView(this).apply {
            layoutParams = LinearLayout.LayoutParams(196, 196).apply {
                bottomMargin = 20
            }
        }
        val badge = TextView(this).apply {
            text = badgeText
            textSize = 11f
            setTextColor(Color.parseColor(VIOLET_HEX))
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.12f
            gravity = Gravity.CENTER
        }
        val title = TextView(this).apply {
            text = "$blockedName is paused by StudyHelper"
            textSize = 24f
            setTextColor(Color.parseColor(TEXT_HEX))
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            gravity = Gravity.CENTER
            setPadding(0, 14, 0, 8)
        }
        val subtitleView = TextView(this).apply {
            text = subtitleText
            textSize = 14f
            setTextColor(Color.parseColor(MUTED_HEX))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 20)
        }
        timerView = TextView(this).apply {
            text = "00:00"
            textSize = 48f
            setTextColor(Color.parseColor(TEXT_HEX))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 4, 0, 20)
        }

        root.addView(doodle)
        root.addView(badge)
        root.addView(title)
        root.addView(subtitleView)
        root.addView(timerView)

        if (isHardFocus) {
            root.addView(buildStatusCard("Hard Mode active — cannot be skipped", VIOLET_HEX))
        } else if (focusActive && focusState.locked) {
            root.addView(buildStatusCard("Locked focus session — cannot be skipped", VIOLET_HEX))
        } else {
            if (showBreathing) {
                root.addView(buildBreathingCard(initialPauseSeconds))
            }
            if (showBrainGame && challenge != null) {
                root.addView(buildBrainGameCard(challenge!!))
            }
        }

        root.addView(buildQuoteCard())

        val homeButton = Button(this).apply {
            text = lctx.getString(R.string.block_return_home)
            textSize = 15f
            isAllCaps = false
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor(ON_ACCENT_HEX))
            background = pillDrawable(VIOLET_HEX, null)
            setPadding(72, 28, 72, 28)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply {
                topMargin = 28
            }
            setOnClickListener { goHome() }
        }
        root.addView(homeButton)

        if (canOfferBreak) {
            val takeBreak = Button(this).apply {
                textSize = 14f
                isAllCaps = false
                typeface = Typeface.DEFAULT_BOLD
                setPadding(56, 24, 56, 24)
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                ).apply {
                    topMargin = 16
                }
                setOnClickListener { onTakeShortBreak() }
            }
            breakButton = takeBreak
            root.addView(takeBreak)
        }

        scroll.addView(root)
        setContentView(scroll)
        updateCountdown()
    }

    private fun buildStatusCard(message: String, accentHex: String): View {
        return TextView(this).apply {
            text = message
            textSize = 14f
            setTextColor(Color.parseColor(accentHex))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            background = cardDrawable(CARD_HEX, BORDER_HEX)
            setPadding(40, 28, 40, 28)
            layoutParams = cardLayoutParams()
        }
    }

    private fun buildBreathingCard(initialPauseSeconds: Int): View {
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            background = cardDrawable(CARD_HEX, BORDER_HEX)
            setPadding(40, 28, 40, 28)
            layoutParams = cardLayoutParams()
        }
        val label = TextView(this).apply {
            text = "4-4-4 GUIDED BREATHING"
            textSize = 11f
            setTextColor(Color.parseColor(EMERALD_HEX))
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.1f
            gravity = Gravity.CENTER
        }
        val phase = TextView(this).apply {
            text = WaitingRoomChallenge.breathingPhase(0)
            textSize = 22f
            setTextColor(Color.parseColor(TEXT_HEX))
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            gravity = Gravity.CENTER
            setPadding(0, 10, 0, 4)
        }
        val countdown = TextView(this).apply {
            text = if (initialPauseSeconds > 0) "Pause: ${initialPauseSeconds}s left" else "Breath complete"
            textSize = 13f
            setTextColor(Color.parseColor(MUTED_HEX))
            gravity = Gravity.CENTER
        }
        breathingPhaseView = phase
        breathingCountdownView = countdown
        card.addView(label)
        card.addView(phase)
        card.addView(countdown)
        return card
    }

    private fun buildBrainGameCard(math: MathChallenge): View {
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            background = cardDrawable(CARD_HEX, BORDER_HEX)
            setPadding(36, 26, 36, 26)
            layoutParams = cardLayoutParams()
        }
        val header = TextView(this).apply {
            text = "QUICK FOCUS CHECK"
            textSize = 11f
            setTextColor(Color.parseColor(VIOLET_HEX))
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = 0.1f
            gravity = Gravity.CENTER
        }
        val prompt = TextView(this).apply {
            text = math.prompt
            textSize = 24f
            setTextColor(Color.parseColor(TEXT_HEX))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 14)
        }
        val status = TextView(this).apply {
            text = "Pick the right answer to continue."
            textSize = 12f
            setTextColor(Color.parseColor(MUTED_HEX))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 14)
        }
        challengeStatusView = status

        card.addView(header)
        card.addView(prompt)
        card.addView(status)

        for (rowIdx in 0..1) {
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                ).apply {
                    if (rowIdx == 1) topMargin = 12
                }
            }
            for (colIdx in 0..1) {
                val value = math.choices[rowIdx * 2 + colIdx]
                val btn = Button(this).apply {
                    text = value.toString()
                    textSize = 16f
                    isAllCaps = false
                    typeface = Typeface.DEFAULT_BOLD
                    setTextColor(Color.parseColor(TEXT_HEX))
                    background = cardDrawable(CANVAS_HEX, BORDER_HEX, radius = 24f)
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                        if (colIdx == 1) marginStart = 12
                    }
                    setOnClickListener { handleChallengeAnswer(this, math, value) }
                }
                choiceButtons.add(btn)
                row.addView(btn)
            }
            card.addView(row)
        }
        return card
    }

    private fun handleChallengeAnswer(button: Button, math: MathChallenge, selected: Int) {
        if (challengeSolved) return
        if (math.isCorrect(selected)) {
            challengeSolved = true
            button.background = cardDrawable(CARD_HEX, EMERALD_HEX, radius = 24f)
            button.setTextColor(Color.parseColor(EMERALD_HEX))
            choiceButtons.forEach { it.isEnabled = false }
            challengeStatusView?.text = "Solved."
            challengeStatusView?.setTextColor(Color.parseColor(EMERALD_HEX))
            updateBreakButtonState(remainingPauseSeconds(SystemClock.elapsedRealtime()))
        } else {
            button.background = cardDrawable(CANVAS_HEX, BORDER_HEX, radius = 24f)
            button.setTextColor(Color.parseColor(MUTED_HEX))
            challengeStatusView?.text = "Not quite — try another answer."
            challengeStatusView?.setTextColor(Color.parseColor(VIOLET_HEX))
        }
    }

    private fun buildQuoteCard(): View {
        return TextView(this).apply {
            text = QuotesRepository.randomQuote()
            textSize = 13f
            setTextColor(Color.parseColor(MUTED_HEX))
            typeface = Typeface.create("sans-serif", Typeface.ITALIC)
            gravity = Gravity.CENTER
            background = cardDrawable(CARD_HEX, BORDER_HEX)
            setPadding(40, 24, 40, 24)
            layoutParams = cardLayoutParams()
        }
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

        val pauseLeft = remainingPauseSeconds(now)
        if (showBreathing) {
            val elapsedSec = ((now - pauseStartElapsedMs).coerceAtLeast(0L) / 1000L).toInt()
            breathingPhaseView?.text = WaitingRoomChallenge.breathingPhase(elapsedSec)
            breathingCountdownView?.text = if (pauseLeft > 0) {
                "Pause: ${pauseLeft}s left"
            } else {
                "Breath complete"
            }
        }
        updateBreakButtonState(pauseLeft)
    }

    private fun remainingPauseSeconds(nowElapsedMs: Long): Int {
        val diffMs = (pauseDeadlineElapsedMs - nowElapsedMs).coerceAtLeast(0L)
        return ((diffMs + 999L) / 1000L).toInt()
    }

    private fun updateBreakButtonState(pauseLeftSeconds: Int) {
        val btn = breakButton ?: return
        val unlocked = pauseLeftSeconds <= 0 && challengeSolved
        btn.isEnabled = unlocked
        if (unlocked) {
            btn.text = "Take a short break"
            btn.setTextColor(Color.parseColor(EMERALD_HEX))
            btn.background = pillDrawable(CARD_HEX, EMERALD_HEX)
        } else {
            btn.text = when {
                pauseLeftSeconds > 0 -> "Take a short break (${pauseLeftSeconds}s)"
                else -> "Solve the prompt to take a break"
            }
            btn.setTextColor(Color.parseColor(MUTED_HEX))
            btn.background = pillDrawable(CARD_HEX, BORDER_HEX)
        }
    }

    private fun onTakeShortBreak() {
        val currentFocus = store.getFocusState()
        if (currentFocus.locked || store.getFocusDifficulty() == FocusDifficulty.HARD) return
        if (remainingPauseSeconds(SystemClock.elapsedRealtime()) > 0 || !challengeSolved) return
        store.stopFocusSession()
        EngineForegroundService.sync(this)
        BlackholeVpnService.sync(this)
        finish()
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(home)
        finish()
    }

    private fun cardLayoutParams(): LinearLayout.LayoutParams {
        return LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply {
            bottomMargin = 16
        }
    }

    private fun cardDrawable(fillHex: String, strokeHex: String, radius: Float = 36f): GradientDrawable {
        return GradientDrawable().apply {
            setColor(Color.parseColor(fillHex))
            cornerRadius = radius
            setStroke(2, Color.parseColor(strokeHex))
        }
    }

    private fun pillDrawable(fillHex: String, strokeHex: String?): GradientDrawable {
        return GradientDrawable().apply {
            setColor(Color.parseColor(fillHex))
            cornerRadius = 999f
            if (strokeHex != null) {
                setStroke(2, Color.parseColor(strokeHex))
            }
        }
    }

    companion object {
        const val EXTRA_APP_NAME = "extra_app_name"
        const val EXTRA_IS_FOCUS = "extra_is_focus"
        const val EXTRA_BADGE_LABEL = "extra_badge_label"
        const val EXTRA_SUBTITLE = "extra_subtitle"

        private const val CANVAS_HEX = "#06070A"
        private const val CARD_HEX = "#12141A"
        private const val BORDER_HEX = "#252A36"
        private const val TEXT_HEX = "#F5F5F7"
        private const val MUTED_HEX = "#9CA3AF"
        private const val EMERALD_HEX = "#34D399"
        private const val VIOLET_HEX = "#A78BFA"
        private const val ON_ACCENT_HEX = "#06070A"
    }
}
