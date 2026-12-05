package com.upscpods.app.data

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.text.TextUtils

/**
 * The picture on the morning Chai push (owner, 5 Dec 2026: "Chai notifications should have graphics to seek
 * attention"). Drawn on the phone, so it works offline and costs no data: a warm amber card with a kulhad and its
 * steam, "Today's Chai", the number of cards and the first card's headline. A TRAGIC card's headline is never put on
 * it (the picture then says only how many cards there are), and nothing on it moves or makes a sound.
 */
object ChaiArt {
    private const val W = 1024
    private const val H = 512

    /** The big picture (2:1, as Android shows it) and a square kulhad for the collapsed push. */
    fun picture(headline: String?, cards: Int, hindi: Boolean): Bitmap {
        val b = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888)
        val c = Canvas(b)
        val bg = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(0f, 0f, W.toFloat(), H.toFloat(), 0xFFFFB876.toInt(), 0xFF8D4F01.toInt(), Shader.TileMode.CLAMP)
        }
        c.drawRect(0f, 0f, W.toFloat(), H.toFloat(), bg)
        // A soft band of light behind the cup.
        c.drawCircle(W * 0.80f, H * 0.62f, H * 0.52f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0x26FFFFFF })
        kulhad(c, W * 0.80f, H * 0.66f, H * 0.62f)

        val ink = 0xFF2A1600.toInt()
        val small = TextPaint(Paint.ANTI_ALIAS_FLAG).apply { color = ink; textSize = 34f; typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD) }
        val big = TextPaint(Paint.ANTI_ALIAS_FLAG).apply { color = ink; textSize = 58f; typeface = Typeface.create(Typeface.SERIF, Typeface.BOLD) }
        val left = 56f
        val textW = (W * 0.60f).toInt()
        c.drawText(if (hindi) "आज की चाय" else "TODAY'S CHAI", left, 92f, small)
        val main = headline?.takeIf { it.isNotBlank() }
            ?: if (hindi) "आज के $cards कार्ड तैयार हैं।" else "$cards cards are ready."
        val lay = StaticLayout.Builder.obtain(main, 0, main.length, big, textW)
            .setAlignment(Layout.Alignment.ALIGN_NORMAL).setLineSpacing(0f, 1.08f)
            .setMaxLines(4).setEllipsize(TextUtils.TruncateAt.END).build()
        c.save(); c.translate(left, 130f); lay.draw(c); c.restore()
        if (headline != null && cards > 0) {
            val foot = TextPaint(small).apply { textSize = 30f; typeface = Typeface.DEFAULT; color = 0xCC2A1600.toInt() }
            c.drawText(if (hindi) "$cards कार्ड · लगभग 7 मिनट" else "$cards cards · about 7 minutes", left, H - 52f, foot)
        }
        return b
    }

    fun icon(): Bitmap {
        val s = 192
        val b = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
        val c = Canvas(b)
        c.drawCircle(s / 2f, s / 2f, s / 2f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFFFFDCC0.toInt() })
        kulhad(c, s / 2f, s * 0.60f, s * 0.70f)
        return b
    }

    /** A clay kulhad, wider at the rim, with chai inside and three wisps of steam. [cx], [cy]: its centre; [h]: height. */
    private fun kulhad(c: Canvas, cx: Float, cy: Float, h: Float) {
        val top = cy - h * 0.30f; val bottom = cy + h * 0.30f
        val rim = h * 0.34f; val base = h * 0.22f
        val body = Path().apply {
            moveTo(cx - rim, top); lineTo(cx + rim, top)
            lineTo(cx + base, bottom); quadTo(cx, bottom + h * 0.05f, cx - base, bottom); close()
        }
        c.drawPath(body, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(cx - rim, 0f, cx + rim, 0f, 0xFFC4622D.toInt(), 0xFF7A3414.toInt(), Shader.TileMode.CLAMP)
        })
        // The chai at the rim, and a light edge.
        c.drawOval(RectF(cx - rim, top - h * 0.05f, cx + rim, top + h * 0.05f), Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF6B3A1E.toInt() })
        c.drawOval(RectF(cx - rim * 0.86f, top - h * 0.03f, cx + rim * 0.86f, top + h * 0.03f), Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFFD9A06A.toInt() })
        // Steam.
        val steam = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = h * 0.025f; strokeCap = Paint.Cap.ROUND; color = 0xB3FFFFFF.toInt() }
        for (i in -1..1) {
            val x = cx + i * rim * 0.45f
            c.drawPath(Path().apply {
                moveTo(x, top - h * 0.08f)
                cubicTo(x - h * 0.06f, top - h * 0.18f, x + h * 0.06f, top - h * 0.26f, x, top - h * 0.36f)
            }, steam)
        }
    }
}
