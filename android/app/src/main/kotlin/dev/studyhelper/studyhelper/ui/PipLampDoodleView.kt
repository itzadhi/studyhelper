package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.View

/**
 * Custom Canvas-drawn Pip desk-lamp doodle companion for Midnight Sketchpad
 * native block screens. Pure vector geometry with crisp ink strokes & sparks.
 */
internal class PipLampDoodleView(context: Context) : View(context) {

    private val cardPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#1D2026")
        style = Paint.Style.FILL
    }
    private val inkBorderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#525A6D")
        style = Paint.Style.STROKE
        strokeWidth = 4.5f
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }
    private val shadeFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#8AA6FF")
        style = Paint.Style.FILL
    }
    private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#2BE0A854")
        style = Paint.Style.FILL
    }
    private val chalkStrokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#F5F2EB")
        style = Paint.Style.STROKE
        strokeWidth = 5.5f
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }
    private val sparkPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#5EEAD4")
        style = Paint.Style.FILL
    }
    private val warmBulbPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#FDE047")
        style = Paint.Style.FILL
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        val cx = w / 2f
        val cy = h / 2f
        val r = minOf(w, h) * 0.44f

        // Midnight Sketchpad rounded badge background with 2px-style ink border
        val badgeRect = RectF(cx - r, cy - r, cx + r, cy + r)
        canvas.drawRoundRect(badgeRect, r * 0.56f, r * 0.56f, cardPaint)
        canvas.drawRoundRect(badgeRect, r * 0.56f, r * 0.56f, inkBorderPaint)

        // Soft warm lamp beam cone
        val beam = Path().apply {
            moveTo(cx + r * 0.04f, cy - r * 0.08f)
            lineTo(cx + r * 0.52f, cy + r * 0.46f)
            lineTo(cx - r * 0.08f, cy + r * 0.46f)
            close()
        }
        canvas.drawPath(beam, glowPaint)

        // Desk-lamp base (sketchbook stand)
        val baseRect = RectF(cx - r * 0.46f, cy + r * 0.36f, cx + r * 0.08f, cy + r * 0.52f)
        canvas.drawRoundRect(baseRect, 12f, 12f, shadeFillPaint)
        canvas.drawRoundRect(baseRect, 12f, 12f, chalkStrokePaint)

        // Bent gooseneck arm
        val arm = Path().apply {
            moveTo(cx - r * 0.24f, cy + r * 0.36f)
            quadTo(cx - r * 0.48f, cy - r * 0.16f, cx - r * 0.04f, cy - r * 0.38f)
        }
        canvas.drawPath(arm, chalkStrokePaint)

        // Lamp shade (trapezoid tilted slightly right)
        val shade = Path().apply {
            moveTo(cx - r * 0.12f, cy - r * 0.48f)
            lineTo(cx + r * 0.16f, cy - r * 0.48f)
            lineTo(cx + r * 0.36f, cy - r * 0.12f)
            lineTo(cx - r * 0.18f, cy - r * 0.12f)
            close()
        }
        canvas.drawPath(shade, shadeFillPaint)
        canvas.drawPath(shade, chalkStrokePaint)

        // Warm bulb peep
        canvas.drawCircle(cx + r * 0.09f, cy - r * 0.08f, r * 0.09f, warmBulbPaint)

        // Two calm doodle sparks
        drawFourPointSpark(canvas, cx + r * 0.52f, cy - r * 0.44f, r * 0.14f)
        canvas.drawCircle(cx - r * 0.58f, cy - r * 0.32f, r * 0.055f, sparkPaint)
    }

    private fun drawFourPointSpark(canvas: Canvas, sx: Float, sy: Float, size: Float) {
        val path = Path().apply {
            moveTo(sx, sy - size)
            quadTo(sx, sy, sx + size, sy)
            quadTo(sx, sy, sx, sy + size)
            quadTo(sx, sy, sx - size, sy)
            quadTo(sx, sy, sx, sy - size)
            close()
        }
        canvas.drawPath(path, sparkPaint)
    }
}
