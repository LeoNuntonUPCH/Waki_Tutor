package pe.kawsayedge.app.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.MenuBook
import androidx.compose.material.icons.filled.Calculate
import androidx.compose.material.icons.filled.Cancel
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Groups
import androidx.compose.material.icons.filled.Science
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import pe.kawsayedge.app.ui.i18n.LocalStrings

/** Color e ícono de cada área curricular: se usan en la Ruta, en Retos y en el Tutor. */
object AreaStyle {
    fun color(area: String): Color = when (area) {
        "Matemática" -> Color(0xFF2563EB)
        "Comunicación" -> Color(0xFFEA580C)
        "Ciencia" -> Color(0xFF059669)
        "Personal Social" -> Color(0xFF7C3AED)
        else -> Color(0xFFD97706)
    }

    fun icon(area: String): ImageVector = when (area) {
        "Matemática" -> Icons.Default.Calculate
        "Comunicación" -> Icons.AutoMirrored.Filled.MenuBook
        "Ciencia" -> Icons.Default.Science
        "Personal Social" -> Icons.Default.Groups
        else -> Icons.Default.EmojiEvents
    }
}

private val CorrectGreen = Color(0xFF16A34A)
private val CorrectBg = Color(0xFFDCFCE7)
private val WrongRed = Color(0xFFDC2626)
private val WrongBg = Color(0xFFFEE2E2)

enum class OptionState { IDLE, SELECTED, CORRECT, WRONG, DIMMED }

@Composable
fun AreaChip(area: String, modifier: Modifier = Modifier) {
    val color = AreaStyle.color(area)
    Surface(modifier = modifier, shape = CircleShape, color = color.copy(alpha = 0.12f)) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Icon(AreaStyle.icon(area), contentDescription = null, tint = color, modifier = Modifier.size(16.dp))
            Text(area, style = MaterialTheme.typography.labelMedium, color = color, fontWeight = FontWeight.Bold)
        }
    }
}

/** Etiqueta de dificultad: Fácil / Media / Difícil con 1 a 3 estrellitas. */
@Composable
fun DifficultyChip(level: Int, modifier: Modifier = Modifier) {
    val d = level.coerceIn(1, 3)
    val color = when (d) {
        1 -> Color(0xFF16A34A)
        2 -> Color(0xFFD97706)
        else -> Color(0xFFDC2626)
    }
    Surface(modifier = modifier, shape = CircleShape, color = color.copy(alpha = 0.12f)) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(2.dp)
        ) {
            repeat(d) {
                Icon(Icons.Default.Star, contentDescription = null, tint = color, modifier = Modifier.size(14.dp))
            }
            Spacer(Modifier.width(4.dp))
            Text(LocalStrings.current.difficulty(d), style = MaterialTheme.typography.labelMedium, color = color, fontWeight = FontWeight.Bold)
        }
    }
}

/** Enunciado de la pregunta con su área y, si se conoce, su dificultad. Letra grande para leer con calma. */
@Composable
fun QuestionHeader(area: String, question: String, modifier: Modifier = Modifier, difficulty: Int? = null) {
    Column(modifier = modifier, verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
            AreaChip(area)
            if (difficulty != null) DifficultyChip(difficulty)
        }
        Text(
            text = question,
            style = MaterialTheme.typography.headlineSmall,
            color = MaterialTheme.colorScheme.onBackground
        )
    }
}

/** Opción de respuesta grande, con letra y colores claros de acierto/error. */
@Composable
fun AnswerOption(
    letter: Char,
    text: String,
    state: OptionState,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true
) {
    val primary = MaterialTheme.colorScheme.primary
    val border by animateColorAsState(
        when (state) {
            OptionState.IDLE, OptionState.DIMMED -> MaterialTheme.colorScheme.outline
            OptionState.SELECTED -> primary
            OptionState.CORRECT -> CorrectGreen
            OptionState.WRONG -> WrongRed
        }, label = "border"
    )
    val background by animateColorAsState(
        when (state) {
            OptionState.SELECTED -> MaterialTheme.colorScheme.primaryContainer
            OptionState.CORRECT -> CorrectBg
            OptionState.WRONG -> WrongBg
            else -> MaterialTheme.colorScheme.surface
        }, label = "bg"
    )
    val pop by animateFloatAsState(
        if (state == OptionState.CORRECT) 1.03f else 1f,
        animationSpec = spring(dampingRatio = 0.4f), label = "pop"
    )
    val badgeColor = when (state) {
        OptionState.CORRECT -> CorrectGreen
        OptionState.WRONG -> WrongRed
        OptionState.SELECTED -> primary
        else -> MaterialTheme.colorScheme.surfaceVariant
    }
    Surface(
        onClick = onClick,
        enabled = enabled,
        shape = RoundedCornerShape(18.dp),
        color = background,
        border = BorderStroke(if (state == OptionState.IDLE || state == OptionState.DIMMED) 1.5.dp else 2.5.dp, border),
        shadowElevation = if (state == OptionState.IDLE) 1.dp else 0.dp,
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = 64.dp)
            .scale(pop)
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(34.dp)
                    .clip(CircleShape)
                    .background(badgeColor),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = letter.toString(),
                    style = MaterialTheme.typography.titleMedium,
                    color = if (state == OptionState.IDLE || state == OptionState.DIMMED)
                        MaterialTheme.colorScheme.onSurfaceVariant else Color.White
                )
            }
            Text(
                text = text,
                style = MaterialTheme.typography.titleMedium,
                color = if (state == OptionState.DIMMED) MaterialTheme.colorScheme.onSurfaceVariant
                else MaterialTheme.colorScheme.onSurface,
                fontWeight = if (state == OptionState.SELECTED || state == OptionState.CORRECT || state == OptionState.WRONG) FontWeight.ExtraBold else FontWeight.Bold,
                modifier = Modifier.weight(1f)
            )
            when (state) {
                OptionState.CORRECT -> Icon(Icons.Default.CheckCircle, "Correcta", tint = CorrectGreen)
                OptionState.WRONG -> Icon(Icons.Default.Cancel, "Incorrecta", tint = WrongRed)
                else -> {}
            }
        }
    }
}

/** Estado visual de cada opción según lo elegido y si ya se reveló la respuesta. */
fun optionStateFor(index: Int, selected: Int?, correctIndex: Int, revealed: Boolean): OptionState = when {
    !revealed && selected == index -> OptionState.SELECTED
    !revealed -> OptionState.IDLE
    index == correctIndex -> OptionState.CORRECT
    index == selected -> OptionState.WRONG
    else -> OptionState.DIMMED
}

/** Panel de retroalimentación al estilo de las apps de idiomas: verde si acertó, rojo si no. */
@Composable
fun FeedbackPanel(
    isCorrect: Boolean,
    explanation: String,
    correctAnswer: String?,
    buttonText: String,
    onContinue: () -> Unit,
    modifier: Modifier = Modifier
) {
    val accent = if (isCorrect) CorrectGreen else WrongRed
    val strings = LocalStrings.current
    val title = remember(isCorrect, explanation, strings) {
        if (isCorrect) strings.correctTitles.random() else strings.wrongTitle
    }
    Surface(
        modifier = modifier.fillMaxWidth(),
        color = if (isCorrect) CorrectBg else WrongBg,
        shape = RoundedCornerShape(topStart = 24.dp, topEnd = 24.dp, bottomStart = 24.dp, bottomEnd = 24.dp)
    ) {
        Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                KawsayLlamaMascot(
                    mood = if (isCorrect) KawsayMood.CELEBRATING else KawsayMood.IDLE,
                    size = 56.dp,
                    framing = MascotFraming.BUST
                )
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = title,
                        style = MaterialTheme.typography.titleLarge,
                        color = accent
                    )
                    if (!isCorrect && correctAnswer != null) {
                        Text(
                            text = "${strings.correctAnswerIs} $correctAnswer",
                            style = MaterialTheme.typography.bodyMedium,
                            color = accent,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }
            Text(explanation, style = MaterialTheme.typography.bodyLarge, color = Color(0xFF1F2937))
            KawsayButton(text = buttonText, onClick = onContinue, color = accent)
        }
    }
}

/** Botón principal grande y redondeado. */
@Composable
fun KawsayButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    color: Color = MaterialTheme.colorScheme.primary,
    icon: ImageVector? = null
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        shape = RoundedCornerShape(18.dp),
        colors = ButtonDefaults.buttonColors(containerColor = color, contentColor = Color.White),
        elevation = ButtonDefaults.buttonElevation(defaultElevation = 3.dp, pressedElevation = 0.dp),
        modifier = modifier
            .fillMaxWidth()
            .height(56.dp)
    ) {
        if (icon != null) {
            Icon(icon, contentDescription = null)
            Spacer(modifier = Modifier.width(8.dp))
        }
        Text(text, style = MaterialTheme.typography.titleMedium)
    }
}

/** Barra de progreso por segmentos (una por pregunta). */
@Composable
fun SegmentedProgress(results: List<Boolean?>, current: Int, modifier: Modifier = Modifier) {
    Row(modifier = modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        results.forEachIndexed { i, r ->
            val color by animateColorAsState(
                when {
                    r == true -> CorrectGreen
                    r == false -> WrongRed
                    i == current -> MaterialTheme.colorScheme.primary.copy(alpha = 0.45f)
                    else -> MaterialTheme.colorScheme.surfaceVariant
                }, label = "seg"
            )
            Box(
                modifier = Modifier
                    .weight(1f)
                    .height(10.dp)
                    .clip(CircleShape)
                    .background(color)
            )
        }
    }
}
