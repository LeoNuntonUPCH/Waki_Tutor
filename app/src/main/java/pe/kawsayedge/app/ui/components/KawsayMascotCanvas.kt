package pe.kawsayedge.app.ui.components

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.keyframes
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.DrawStyle
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.withTransform
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

enum class KawsayMood { IDLE, THINKING, TALKING, CELEBRATING }

/**
 * FULL: llama entera en su paisaje andino. BUST: solo la cabeza, ideal para avatares pequeños.
 * FREE: llama entera sin fondo ni recorte (con sombra en el piso), para ponerla sobre cualquier pantalla.
 */
enum class MascotFraming { FULL, BUST, FREE }

private val Outline = Color(0xFF4A2E1B)
private val Wool = Color(0xFFFFF7E8)
private val WoolShade = Color(0xFFF3E3C7)
private val Hoof = Color(0xFF5B3A1E)
private val EarPink = Color(0xFFFDA4AF)
private val ChulloRed = Color(0xFFDC2626)
private val ChulloDark = Color(0xFFB91C1C)
private val Amber = Color(0xFFF59E0B)
private val Emerald = Color(0xFF10B981)
private val Purple = Color(0xFF7C3AED)
private val Eye = Color(0xFF1E1108)

/**
 * Mascota Llama Kawsay dibujada en Canvas (sin imágenes, 100% offline).
 * Todo se dibuja en una cuadrícula de 100×100 unidades. Primero se pinta el contorno de todas
 * las partes y luego el relleno encima: así cabeza, cuello y cuerpo forman una sola silueta.
 */
@Composable
fun KawsayLlamaMascot(
    mood: KawsayMood = KawsayMood.IDLE,
    size: Dp = 116.dp,
    onClick: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
    framing: MascotFraming = MascotFraming.FULL,
    animate: Boolean = true
) {
    val bob: Float
    val ear: Float
    val blink: Float
    val talk: Float
    val spin: Float

    if (animate) {
        val t = rememberInfiniteTransition(label = "kawsay")
        bob = t.animateFloat(
            initialValue = 0f,
            targetValue = 1f,
            animationSpec = infiniteRepeatable(
                tween(if (mood == KawsayMood.CELEBRATING) 420 else 1400, easing = FastOutSlowInEasing),
                RepeatMode.Reverse
            ),
            label = "bob"
        ).value
        ear = t.animateFloat(
            initialValue = -1f,
            targetValue = 1f,
            animationSpec = infiniteRepeatable(tween(1700, easing = FastOutSlowInEasing), RepeatMode.Reverse),
            label = "ear"
        ).value
        blink = t.animateFloat(
            initialValue = 1f,
            targetValue = 1f,
            animationSpec = infiniteRepeatable(
                keyframes {
                    durationMillis = 3600
                    1f at 0
                    1f at 3300
                    0.1f at 3420
                    1f at 3560
                }
            ),
            label = "blink"
        ).value
        talk = if (mood == KawsayMood.TALKING) {
            t.animateFloat(
                initialValue = 0.25f,
                targetValue = 1f,
                animationSpec = infiniteRepeatable(tween(190), RepeatMode.Reverse),
                label = "talk"
            ).value
        } else {
            0.25f
        }
        spin = if (mood == KawsayMood.CELEBRATING) {
            t.animateFloat(
                initialValue = 0f,
                targetValue = 1f,
                animationSpec = infiniteRepeatable(tween(1500, easing = LinearEasing), RepeatMode.Restart),
                label = "spin"
            ).value
        } else {
            0f
        }
    } else {
        bob = 0f
        ear = 0f
        blink = 1f
        talk = 0.25f
        spin = 0f
    }

    val boxMod = modifier
        .size(size)
        .let {
            when (framing) {
                MascotFraming.BUST -> it.clip(CircleShape)
                MascotFraming.FULL -> it.clip(RoundedCornerShape(size * 0.22f))
                MascotFraming.FREE -> it
            }
        }
        .let { if (onClick != null) it.clickable { onClick() } else it }

    Box(modifier = boxMod) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val u = this.size.width / 100f
            withTransform({ scale(u, u, pivot = Offset.Zero) }) {
                when (framing) {
                    MascotFraming.FULL -> drawLandscape()
                    MascotFraming.BUST -> drawBustBackground()
                    MascotFraming.FREE -> drawOval(Color(0xFF1E293B).copy(alpha = 0.16f), Offset(30f, 88f), Size(48f, 7f))
                }

                val jump = when (mood) {
                    KawsayMood.CELEBRATING -> -7f * bob
                    KawsayMood.TALKING -> -1.6f * bob
                    else -> -1.2f * bob
                }
                val headTilt = when (mood) {
                    KawsayMood.THINKING -> 6f
                    KawsayMood.TALKING -> 3f * (bob - 0.5f)
                    KawsayMood.CELEBRATING -> -4f * (bob - 0.5f)
                    else -> 0f
                }
                withTransform({
                    if (framing != MascotFraming.BUST) {
                        translate(5f, 7f + jump)
                        scale(0.9f, 0.9f, pivot = Offset.Zero)
                    } else {
                        translate(-26f, 2f + jump * 0.4f)
                        scale(1.9f, 1.9f, pivot = Offset.Zero)
                    }
                }) {
                    drawLlama(mood, headTilt, ear * 6f, blink, talk, framing)
                }

                if (mood == KawsayMood.THINKING) drawThoughtBubble(spin)
                if (mood == KawsayMood.CELEBRATING) drawConfetti(spin)
            }
        }
    }
}

private fun DrawScope.drawLandscape() {
    drawRect(
        brush = Brush.verticalGradient(
            0f to Color(0xFF7DD3FC), 0.6f to Color(0xFFE0F2FE), 1f to Color(0xFFFEF3C7),
            startY = 0f, endY = 100f
        ),
        size = Size(100f, 100f)
    )
    drawCircle(Color(0xFFFCD34D), radius = 9f, center = Offset(80f, 20f))
    drawPath(pathOf(0f to 70f, 22f to 42f, 34f to 55f, 52f to 34f, 72f to 58f, 86f to 46f, 100f to 60f, 100f to 100f, 0f to 100f), Color(0xFF6EE7B7))
    drawPath(pathOf(52f to 34f, 46f to 41f, 50f to 40f, 53f to 43f, 57f to 39f), Color.White)
    drawPath(pathOf(22f to 42f, 18f to 47f, 22f to 46f, 25f to 48f), Color.White)
    drawPath(Path().apply {
        moveTo(0f, 84f); quadraticTo(50f, 74f, 100f, 84f); lineTo(100f, 100f); lineTo(0f, 100f); close()
    }, Color(0xFF34D399))
    drawOval(Color(0xFF065F46).copy(alpha = 0.22f), Offset(33f, 87f), Size(42f, 6f))
}

private fun DrawScope.drawBustBackground() {
    drawRect(
        brush = Brush.verticalGradient(0f to Color(0xFF2D6A4F), 1f to Color(0xFF1B4332), startY = 0f, endY = 100f),
        size = Size(100f, 100f)
    )
    drawCircle(Color(0xFFF59E0B).copy(alpha = 0.9f), radius = 12f, center = Offset(82f, 18f))
}

private fun DrawScope.drawLlama(
    mood: KawsayMood,
    headTilt: Float,
    earWiggle: Float,
    blink: Float,
    talk: Float,
    framing: MascotFraming
) {
    val pivot = Offset(40f, 44f)
    // 1) Contorno de toda la silueta
    for (pass in 0..1) {
        val outline = pass == 0
        if (framing != MascotFraming.BUST) {
            legs(outline)
            blob(outline, Wool) { c, st -> drawOval(c, Offset(33f, 54f), Size(46f, 26f), style = st) }
            blob(outline, Wool) { c, st -> drawCircle(c, 5f, Offset(79f, 61f), style = st) }
        }
        blob(outline, Wool) { c, st -> drawRoundRect(c, Offset(33f, 36f), Size(14f, 36f), CornerRadius(7f), style = st) }
        rotate(headTilt, pivot) {
            rotate(-earWiggle - 6f, Offset(33f, 21f)) { blob(outline, Wool) { c, st -> drawPath(earPath(false), c, style = st) } }
            rotate(earWiggle + 6f, Offset(47f, 21f)) { blob(outline, Wool) { c, st -> drawPath(earPath(true), c, style = st) } }
            blob(outline, Wool) { c, st -> drawOval(c, Offset(27f, 16f), Size(26f, 24f), style = st) }
            blob(outline, Color(0xFFFFFDF8)) { c, st -> drawOval(c, Offset(31.5f, 30.5f), Size(17f, 13f), style = st) }
        }
    }

    // 2) Detalles sobre la silueta
    if (framing != MascotFraming.BUST) {
        listOf(36f, 47f, 60f, 69f).forEach { x ->
            drawRoundRect(Hoof, Offset(x, 86f), Size(7f, 4f), CornerRadius(2f))
        }
        // Aguayo andino en el lomo
        drawRoundRect(ChulloRed, Offset(52f, 54f), Size(22f, 16f), CornerRadius(4f))
        drawRect(Amber, Offset(52f, 58f), Size(22f, 2.4f))
        drawRect(Emerald, Offset(52f, 63f), Size(22f, 2.4f))
        drawRect(Purple, Offset(52f, 67.4f), Size(22f, 1.6f))
    }
    // Chalina
    drawPath(Path().apply {
        moveTo(31.5f, 49f); quadraticTo(40f, 53f, 48.5f, 49f); lineTo(48.5f, 54f)
        quadraticTo(40f, 58f, 31.5f, 54f); close()
    }, Amber)
    drawPath(pathOf(44f to 53f, 47f to 63f, 50f to 62f, 47.5f to 52f), Amber)

    rotate(headTilt, pivot) {
        rotate(-earWiggle - 6f, Offset(33f, 21f)) { drawPath(innerEarPath(false), EarPink) }
        rotate(earWiggle + 6f, Offset(47f, 21f)) { drawPath(innerEarPath(true), EarPink) }
        drawChullo()
        drawFace(mood, blink, talk)
    }
}

/** Dibuja la forma en color de contorno (pasada 0) o en su color de relleno (pasada 1). */
private val OutlineStroke = Stroke(width = 3.2f, join = StrokeJoin.Round)

private inline fun DrawScope.blob(outline: Boolean, fill: Color, draw: DrawScope.(Color, DrawStyle) -> Unit) {
    if (outline) {
        draw(Outline, Fill)
        draw(Outline, OutlineStroke)
    } else {
        draw(fill, Fill)
    }
}

private fun DrawScope.legs(outline: Boolean) {
    val legs = listOf(
        Triple(36f, 70f, 20f), Triple(47f, 72f, 18f), Triple(60f, 72f, 18f), Triple(69f, 70f, 20f)
    )
    legs.forEachIndexed { i, (x, y, h) ->
        val color = if (outline) Outline else if (i == 0 || i == 3) WoolShade else Wool
        val grow = if (outline) 1.6f else 0f
        drawRoundRect(color, Offset(x - grow, y - grow), Size(7f + grow * 2, h + grow * 2), CornerRadius(3.5f + grow))
    }
}

private fun earPath(right: Boolean): Path = mirrored(right) {
    moveTo(31f, 22f); cubicTo(27f, 14f, 27f, 7f, 30f, 3f); cubicTo(35f, 7f, 37f, 14f, 36f, 21f); close()
}

private fun innerEarPath(right: Boolean): Path = mirrored(right) {
    moveTo(32f, 19f); cubicTo(30f, 13f, 30f, 9f, 31f, 7f); cubicTo(34f, 10f, 35f, 14f, 34.5f, 19f); close()
}

/** Construye un camino; si [right] es true lo refleja respecto al centro de la cabeza (x = 40). */
private inline fun mirrored(right: Boolean, build: PathBuilder.() -> Unit): Path {
    val path = Path()
    PathBuilder(path, right).build()
    return path
}

private class PathBuilder(private val p: Path, private val mirror: Boolean) {
    private fun x(v: Float) = if (mirror) 80f - v else v
    fun moveTo(a: Float, b: Float) = p.moveTo(x(a), b)
    fun lineTo(a: Float, b: Float) = p.lineTo(x(a), b)
    fun cubicTo(a: Float, b: Float, c: Float, d: Float, e: Float, f: Float) = p.cubicTo(x(a), b, x(c), d, x(e), f)
    fun quadraticTo(a: Float, b: Float, c: Float, d: Float) = p.quadraticTo(x(a), b, x(c), d)
    fun close() = p.close()
}

private fun pathOf(vararg pts: Pair<Float, Float>): Path = Path().apply {
    pts.forEachIndexed { i, (x, y) -> if (i == 0) moveTo(x, y) else lineTo(x, y) }
    close()
}

private fun DrawScope.drawChullo() {
    // Orejeras
    drawPath(mirrored(false) { moveTo(27.5f, 25f); lineTo(26f, 32f); quadraticTo(27.5f, 33f, 29.5f, 32f); lineTo(30f, 25f); close() }, ChulloRed)
    drawPath(mirrored(true) { moveTo(27.5f, 25f); lineTo(26f, 32f); quadraticTo(27.5f, 33f, 29.5f, 32f); lineTo(30f, 25f); close() }, ChulloRed)
    // Copa
    drawPath(Path().apply { moveTo(27.5f, 24f); cubicTo(27.5f, 10f, 52.5f, 10f, 52.5f, 24f); close() }, ChulloRed)
    drawRoundRect(Amber, Offset(27f, 21.5f), Size(26f, 4f), CornerRadius(1.5f))
    val zig = Path().apply {
        moveTo(29f, 23.5f)
        var x = 29f
        var up = true
        while (x < 51f) {
            x += 2f
            lineTo(x, if (up) 22.1f else 23.5f)
            up = !up
        }
    }
    drawPath(zig, ChulloDark, style = Stroke(width = 0.8f, join = StrokeJoin.Round))
    drawCircle(Outline, 4f, Offset(40f, 10.5f))
    drawCircle(Amber, 3.4f, Offset(40f, 10.5f))
}

private fun DrawScope.drawFace(mood: KawsayMood, blink: Float, talk: Float) {
    // Ojos
    if (mood == KawsayMood.CELEBRATING) {
        listOf(34.5f, 45.5f).forEach { cx ->
            drawPath(Path().apply { moveTo(cx - 2.4f, 30.5f); quadraticTo(cx, 26.5f, cx + 2.4f, 30.5f) },
                Eye, style = Stroke(1.3f, cap = StrokeCap.Round))
        }
    } else {
        listOf(34.5f, 45.5f).forEach { cx ->
            val ry = 2.6f * blink
            drawOval(Eye, Offset(cx - 2.2f, 29.5f - ry), Size(4.4f, ry * 2))
            if (blink > 0.5f) drawCircle(Color.White, 0.8f, Offset(cx + 0.7f, 28.6f))
        }
    }
    // Mejillas
    drawOval(Color(0xFFFB7185).copy(alpha = 0.55f), Offset(28.1f, 32.5f), Size(4.8f, 3f))
    drawOval(Color(0xFFFB7185).copy(alpha = 0.55f), Offset(47.1f, 32.5f), Size(4.8f, 3f))
    // Hocico (contorno suave), nariz y boca
    drawOval(Color(0xFFE7CFA8), Offset(31.5f, 30.5f), Size(17f, 13f), style = Stroke(0.8f))
    drawOval(Outline, Offset(36.6f, 34.6f), Size(2f, 1.6f))
    drawOval(Outline, Offset(41.4f, 34.6f), Size(2f, 1.6f))
    when (mood) {
        KawsayMood.TALKING -> {
            val h = 3.4f * talk
            drawOval(Color(0xFF991B1B), Offset(38f, 38.4f), Size(4f, h.coerceAtLeast(0.8f)))
        }
        KawsayMood.CELEBRATING -> {
            drawPath(Path().apply { moveTo(36.5f, 38.5f); quadraticTo(40f, 43.5f, 43.5f, 38.5f); close() }, Color(0xFF991B1B))
        }
        else -> drawPath(
            Path().apply { moveTo(37f, 39f); quadraticTo(40f, 41.5f, 43f, 39f) },
            Outline, style = Stroke(1.1f, cap = StrokeCap.Round)
        )
    }
}

private fun DrawScope.drawThoughtBubble(phase: Float) {
    drawCircle(Color.White, 2f, Offset(60f, 22f))
    drawCircle(Color.White, 3f, Offset(66f, 16f))
    drawRoundRect(Color.White, Offset(68f, 3f), Size(26f, 12f), CornerRadius(6f))
    for (i in 0..2) {
        val active = (phase * 3).toInt() == i
        drawCircle(
            if (active) Color(0xFF1B4332) else Color(0xFF94A3B8),
            if (active) 1.8f else 1.4f,
            Offset(74f + i * 7f, 9f)
        )
    }
}

private fun DrawScope.drawConfetti(phase: Float) {
    val colors = listOf(Amber, Emerald, ChulloRed, Purple, Color(0xFF0EA5E9))
    for (i in 0 until 10) {
        val angle = (i / 10f) * 2f * PI.toFloat() + phase * 2f * PI.toFloat() * 0.25f
        val r = 34f + 8f * sin(phase * 2f * PI.toFloat() + i)
        val c = Offset(50f + r * cos(angle), 46f + r * sin(angle) * 0.8f)
        drawRoundRect(colors[i % colors.size], c, Size(2.6f, 1.4f), CornerRadius(0.6f))
    }
}
