package dev.studyhelper.studyhelper.ui

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.View

/**
 * Custom Canvas-drawn Pip desk-lamp companion matching the Opal Obsidian
 * editorial ink SVG set (200x200 virtual grid, bold chalk-bone strokes,
 * deep obsidian solid fills, muted cobalt spot halo, and warm amber bulb).
 */
internal class PipLampDoodleView(context: Context) : View(context) {

    private val haloPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#4260A5FA") // ~26% luminous muted cobalt
        style = Paint.Style.FILL
    }
    private val obsidianFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#13151A")
        style = Paint.Style.FILL
    }
    private val chalkFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#EAE8E3")
        style = Paint.Style.FILL
    }
    private val chalkStrokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#EAE8E3")
        style = Paint.Style.STROKE
        strokeWidth = 3.4f
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }
    private val chalkThinStrokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#EAE8E3")
        style = Paint.Style.STROKE
        strokeWidth = 3.2f
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }
    private val amberFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#FBBF24")
        style = Paint.Style.FILL
    }
    private val cobaltFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#60A5FA")
        style = Paint.Style.FILL
    }
    private val cobaltStrokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#60A5FA")
        style = Paint.Style.STROKE
        strokeWidth = 3.2f
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }

    private val path = Path()
    private val rect = RectF()

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        val side = minOf(w, h)
        if (side <= 0f) return

        val scale = side / 200f
        val tx = (w - side) / 2f
        val ty = (h - side) / 2f

        canvas.save()
        canvas.translate(tx, ty)
        canvas.scale(scale, scale)

        // 1. Muted luminous cobalt organic spot halo (sits directly on #06070A Obsidian)
        path.reset()
        path.moveTo(104f, 32f)
        path.cubicTo(142f, 30f, 174f, 58f, 172f, 98f)
        path.cubicTo(170f, 138f, 144f, 166f, 98f, 166f)
        path.cubicTo(56f, 166f, 26f, 138f, 28f, 98f)
        path.cubicTo(30f, 60f, 62f, 34f, 104f, 32f)
        path.close()
        canvas.drawPath(path, haloPaint)

        // 2. Ground baseline & obsidian contact shadows
        canvas.drawLine(26f, 166f, 174f, 166f, chalkThinStrokePaint)
        rect.set(84f, 161f, 152f, 171f)
        canvas.drawOval(rect, obsidianFillPaint)
        rect.set(36f, 162f, 76f, 170f)
        canvas.drawOval(rect, obsidianFillPaint)

        // 3. Mini pocket sketchbook prop (rotated slightly left)
        canvas.save()
        canvas.rotate(-5f, 56f, 146f)
        rect.set(38f, 128f, 74f, 164f)
        canvas.drawRoundRect(rect, 6f, 6f, obsidianFillPaint)
        canvas.drawRoundRect(rect, 6f, 6f, chalkThinStrokePaint)
        // Chalk spine strip
        path.reset()
        path.moveTo(44f, 128f)
        path.lineTo(49f, 128f)
        path.lineTo(49f, 164f)
        path.lineTo(44f, 164f)
        path.cubicTo(40f, 164f, 38f, 161f, 38f, 158f)
        path.lineTo(38f, 134f)
        path.cubicTo(38f, 131f, 40f, 128f, 44f, 128f)
        path.close()
        canvas.drawPath(path, chalkFillPaint)
        // Ruled note lines
        canvas.drawLine(56f, 141f, 67f, 141f, chalkThinStrokePaint)
        canvas.drawLine(56f, 149f, 64f, 149f, chalkThinStrokePaint)
        // Amber bookmark tab
        path.reset()
        path.moveTo(62f, 128f)
        path.lineTo(62f, 138f)
        path.lineTo(66f, 134.5f)
        path.lineTo(70f, 138f)
        path.lineTo(70f, 128f)
        path.close()
        canvas.drawPath(path, amberFillPaint)
        canvas.restore()

        // 4. Waving arm & cobalt motion wave
        path.reset()
        path.moveTo(138f, 110f)
        path.cubicTo(154f, 106f, 162f, 94f, 162f, 78f)
        canvas.drawPath(path, chalkStrokePaint)
        canvas.drawCircle(162f, 76f, 6f, chalkFillPaint)
        path.reset()
        path.moveTo(172f, 68f)
        path.cubicTo(176f, 73f, 176f, 81f, 172f, 86f)
        canvas.drawPath(path, cobaltStrokePaint)

        // 5. Articulated lower & upper arm struts
        path.reset()
        path.moveTo(114f, 143f)
        path.lineTo(132f, 108f)
        path.lineTo(142f, 113f)
        path.lineTo(124f, 146f)
        path.close()
        canvas.drawPath(path, obsidianFillPaint)
        canvas.drawPath(path, chalkThinStrokePaint)

        path.reset()
        path.moveTo(131f, 112f)
        path.lineTo(111f, 77f)
        path.lineTo(120f, 71f)
        path.lineTo(141f, 106f)
        path.close()
        canvas.drawPath(path, obsidianFillPaint)
        canvas.drawPath(path, chalkThinStrokePaint)

        // 6. Weighted dome base
        path.reset()
        path.moveTo(88f, 164f)
        path.cubicTo(88f, 148f, 101f, 140f, 118f, 140f)
        path.cubicTo(135f, 140f, 148f, 148f, 148f, 164f)
        path.close()
        canvas.drawPath(path, obsidianFillPaint)
        canvas.drawPath(path, chalkStrokePaint)
        // Chalk lower rim massing
        path.reset()
        path.moveTo(88f, 164f)
        path.cubicTo(88f, 159f, 92f, 156f, 98f, 156f)
        path.lineTo(138f, 156f)
        path.cubicTo(144f, 156f, 148f, 159f, 148f, 164f)
        path.close()
        canvas.drawPath(path, chalkFillPaint)
        // Amber toggle switch
        rect.set(97f, 145f, 108f, 151f)
        canvas.drawRoundRect(rect, 3f, 3f, amberFillPaint)

        // 7. Elbow pivot hinge
        canvas.drawCircle(137f, 110f, 9f, chalkFillPaint)
        canvas.drawCircle(137f, 110f, 3.4f, obsidianFillPaint)

        // 8. Bell-dome head
        canvas.save()
        canvas.translate(96f, 72f)
        canvas.rotate(-20f)
        // Finial socket cap
        rect.set(-11f, -40f, 11f, -26f)
        canvas.drawRoundRect(rect, 6f, 6f, chalkFillPaint)
        // Dome body
        path.reset()
        path.moveTo(-15f, -27f)
        path.cubicTo(-27f, -24f, -33f, -10f, -37f, 16f)
        path.lineTo(37f, 16f)
        path.cubicTo(33f, -10f, 27f, -24f, 15f, -27f)
        path.close()
        canvas.drawPath(path, obsidianFillPaint)
        canvas.drawPath(path, chalkStrokePaint)
        // Recessed mouth cavity
        rect.set(-37f, 8f, 37f, 28f)
        canvas.drawOval(rect, obsidianFillPaint)
        canvas.drawOval(rect, chalkThinStrokePaint)
        // Warm glowing bulb peeking out
        canvas.drawCircle(0f, 21f, 9.5f, amberFillPaint)
        // Expressive dot eyes & smile
        canvas.drawCircle(-11f, -9f, 3.6f, chalkFillPaint)
        canvas.drawCircle(11f, -9f, 3.6f, chalkFillPaint)
        path.reset()
        path.moveTo(-6f, -1f)
        path.quadTo(0f, 4f, 6f, -1f)
        canvas.drawPath(path, chalkThinStrokePaint)
        // Dome sheen tick
        path.reset()
        path.moveTo(-21f, -14f)
        path.cubicTo(-24f, -8f, -26f, -3f, -27f, 2f)
        canvas.drawPath(path, chalkThinStrokePaint)
        canvas.restore()

        // 9. Study spark & accent dots
        drawFourPointSpark(canvas, 48f, 57f, 13f)
        canvas.drawCircle(152f, 44f, 4f, cobaltFillPaint)
        canvas.drawCircle(34f, 80f, 3.2f, chalkFillPaint)

        canvas.restore()
    }

    private fun drawFourPointSpark(canvas: Canvas, sx: Float, sy: Float, size: Float) {
        path.reset()
        path.moveTo(sx, sy - size)
        path.cubicTo(sx + size * 0.15f, sy - size * 0.3f, sx + size * 0.3f, sy - size * 0.15f, sx + size, sy)
        path.cubicTo(sx + size * 0.3f, sy + size * 0.15f, sx + size * 0.15f, sy + size * 0.3f, sx, sy + size)
        path.cubicTo(sx - size * 0.15f, sy + size * 0.3f, sx - size * 0.3f, sy + size * 0.15f, sx - size, sy)
        path.cubicTo(sx - size * 0.3f, sy - size * 0.15f, sx - size * 0.15f, sy - size * 0.3f, sx, sy - size)
        path.close()
        canvas.drawPath(path, amberFillPaint)
    }
}
