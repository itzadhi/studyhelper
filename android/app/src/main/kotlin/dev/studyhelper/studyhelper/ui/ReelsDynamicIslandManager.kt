package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Mac / iOS Dynamic Island-style translucent black glass pill overlay
 * showing real-time Reels/Shorts count (`Reels  3 / 10`) at the top center
 * without stealing touch events from the foreground app.
 */
class ReelsDynamicIslandManager(private val context: Context) {
    private val windowManager =
        context.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    private var rootView: LinearLayout? = null
    private var labelView: TextView? = null
    private var dotView: View? = null

    fun showOrUpdate(currentCount: Int, maxReels: Int) {
        if (!Settings.canDrawOverlays(context)) return

        if (rootView == null) {
            val pill = buildPillView()
            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.WRAP_CONTENT,
                WindowManager.LayoutParams.WRAP_CONTENT,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT,
            ).apply {
                gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
                y = dp(10)
            }
            runCatching {
                windowManager.addView(pill, params)
                rootView = pill
            }.onFailure {
                rootView = null
                return
            }
        }

        val nearLimit = currentCount >= (maxReels - 2).coerceAtLeast(1)
        (dotView?.background as? GradientDrawable)?.setColor(
            Color.parseColor(if (nearLimit) "#FFF5B8C8" else "#FFCDB4F5"),
        )
        labelView?.text = "Reels  $currentCount / $maxReels"
    }

    fun dismiss() {
        val view = rootView ?: return
        rootView = null
        labelView = null
        dotView = null
        runCatching { windowManager.removeViewImmediate(view) }
    }

    private fun buildPillView(): LinearLayout {
        val bg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = dp(999).toFloat()
            setColor(Color.parseColor("#CC0D0B0A"))
            setStroke(dp(1), Color.parseColor("#38FFFFFF"))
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

        return LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = bg
            setPadding(dp(14), dp(7), dp(14), dp(7))
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                elevation = dp(8).toFloat()
            }
            addView(dot)
            addView(text)
        }
    }

    private fun dp(value: Int): Int = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP,
        value.toFloat(),
        context.resources.displayMetrics,
    ).toInt()
}
