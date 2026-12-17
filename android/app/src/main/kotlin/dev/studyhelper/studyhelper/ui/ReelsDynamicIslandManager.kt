package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Mac / iOS Dynamic Island-style translucent black glass pill overlay
 * showing real-time Reels/Shorts count (`Reels  3 / 10`) and a live progress bar
 * at the top center without stealing touch events.
 */
class ReelsDynamicIslandManager(private val context: Context) {
    private val windowManager =
        context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val mainHandler = Handler(Looper.getMainLooper())

    private var rootView: LinearLayout? = null
    private var labelView: TextView? = null
    private var dotView: View? = null
    private var progressFill: View? = null

    fun showOrUpdate(currentCount: Int, maxReels: Int) {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            mainHandler.post { showOrUpdate(currentCount, maxReels) }
            return
        }

        if (rootView == null) {
            val pill = buildPillView()
            val typesToTry = mutableListOf<Int>()
            if (Settings.canDrawOverlays(context)) {
                typesToTry.add(WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY)
            }
            typesToTry.add(WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY)

            var added = false
            for (overlayType in typesToTry) {
                val params = WindowManager.LayoutParams(
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    overlayType,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                        WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                    PixelFormat.TRANSLUCENT,
                ).apply {
                    gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
                    y = dp(42)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        layoutInDisplayCutoutMode =
                            WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
                    }
                }
                val ok = runCatching {
                    windowManager.addView(pill, params)
                }.onFailure {
                    Log.w(TAG, "Failed adding Dynamic Island with type=$overlayType: ${it.message}")
                }.isSuccess
                if (ok) {
                    rootView = pill
                    added = true
                    Log.i(TAG, "Dynamic Island added (type=$overlayType, y=${params.y})")
                    break
                }
            }
            if (!added) {
                rootView = null
                return
            }
        }

        val safeMax = maxReels.coerceAtLeast(1)
        val ratio = (currentCount.toFloat() / safeMax.toFloat()).coerceIn(0f, 1f)
        val nearLimit = currentCount >= (safeMax - 1).coerceAtLeast(1)
        val accentHex = if (nearLimit) "#FFF5B8C8" else "#FFCDB4F5"

        (dotView?.background as? GradientDrawable)?.setColor(Color.parseColor(accentHex))
        (progressFill?.background as? GradientDrawable)?.setColor(Color.parseColor(accentHex))
        progressFill?.layoutParams = (progressFill?.layoutParams as? FrameLayout.LayoutParams)?.apply {
            width = (dp(TRACK_WIDTH_DP) * ratio).toInt().coerceAtLeast(dp(6))
        }
        progressFill?.requestLayout()
        labelView?.text = "Reels  $currentCount / $safeMax"
    }

    fun dismiss() {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            mainHandler.post { dismiss() }
            return
        }
        val view = rootView ?: return
        rootView = null
        labelView = null
        dotView = null
        progressFill = null
        runCatching { windowManager.removeViewImmediate(view) }
    }

    private fun buildPillView(): LinearLayout {
        val bg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = dp(999).toFloat()
            setColor(Color.parseColor("#E608080A"))
            setStroke(dp(1), Color.parseColor("#4DFFFFFF"))
        }

        val dot = View(context).apply {
            val size = dp(8)
            layoutParams = LinearLayout.LayoutParams(size, size).apply {
                marginEnd = dp(8)
            }
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#FFCDB4F5"))
            }
        }
        dotView = dot

        val text = TextView(context).apply {
            setTextColor(Color.parseColor("#FFF2EAE4"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f)
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            text = "Reels  0 / 10"
        }
        labelView = text

        val topRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            addView(dot)
            addView(text)
        }

        val track = FrameLayout(context).apply {
            layoutParams = LinearLayout.LayoutParams(dp(TRACK_WIDTH_DP), dp(3)).apply {
                topMargin = dp(5)
            }
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(99).toFloat()
                setColor(Color.parseColor("#2EFFFFFF"))
            }
        }
        val fill = View(context).apply {
            layoutParams = FrameLayout.LayoutParams(dp(6), FrameLayout.LayoutParams.MATCH_PARENT)
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(99).toFloat()
                setColor(Color.parseColor("#FFCDB4F5"))
            }
        }
        progressFill = fill
        track.addView(fill)

        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            background = bg
            setPadding(dp(18), dp(8), dp(18), dp(8))
            elevation = dp(12).toFloat()
            addView(topRow)
            addView(track)
        }
    }

    private fun dp(value: Int): Int = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP,
        value.toFloat(),
        context.resources.displayMetrics,
    ).toInt()

    companion object {
        private const val TAG = "StudyHelperIsland"
        private const val TRACK_WIDTH_DP = 112
    }
}
