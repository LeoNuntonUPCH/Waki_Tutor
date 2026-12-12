package pe.kawsayedge.app.ui.screens.route

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.MutableTransitionState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import pe.kawsayedge.app.domain.route.NodeType
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.ui.components.AnswerOption
import pe.kawsayedge.app.ui.components.AreaStyle
import pe.kawsayedge.app.ui.components.FeedbackPanel
import pe.kawsayedge.app.ui.components.KawsayButton
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.components.MascotFraming
import pe.kawsayedge.app.ui.i18n.LocalStrings
import pe.kawsayedge.app.ui.components.QuestionHeader
import pe.kawsayedge.app.ui.components.SegmentedProgress
import pe.kawsayedge.app.ui.components.optionStateFor
import pe.kawsayedge.app.ui.viewmodel.LessonState

/** Lección de una parada de la Ruta: preguntas una por una, comprobar y continuar. */
@Composable
fun LessonScreen(
    lesson: LessonState,
    onSelect: (Int) -> Unit,
    onCheck: () -> Unit,
    onNext: () -> Unit,
    onRetry: () -> Unit,
    onClose: () -> Unit
) {
    BackHandler(onBack = onClose)
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
    ) {
        if (lesson.finished) {
            LessonResult(lesson, onContinue = onClose, onRetry = onRetry)
        } else {
            QuestionStep(lesson, onSelect, onCheck, onNext, onClose)
        }

        // Antes de la primera pregunta difícil (o al iniciar un Nuevo Reto), Kawsay avisa y da ánimo.
        var hardNoticeSeen by remember(lesson.questions) { mutableStateOf(false) }
        val isBonus = lesson.node.type == NodeType.BONUS_CHALLENGE
        val firstHard = remember(lesson.questions) { StudyRoute.firstHardIndex(lesson.questions) }
        val triggerIndex = if (isBonus) 0 else firstHard
        val showNotice = !lesson.finished && !hardNoticeSeen && triggerIndex >= 0 &&
            lesson.current == triggerIndex && !lesson.revealed
        androidx.compose.animation.AnimatedVisibility(
            visible = showNotice,
            enter = fadeIn(tween(200)),
            exit = fadeOut(tween(250))
        ) {
            val hardCount = remember(lesson.questions) { lesson.questions.count { it.difficulty >= StudyRoute.HARD } }
            val badge = if (isBonus) {
                "⚡ ${lesson.node.title} · ${lesson.questions.size} preguntas"
            } else {
                "${lesson.node.grade}° · ${lesson.node.title} · $hardCount ★★★"
            }
            HardQuestionsNotice(
                badgeText = badge,
                isBonus = isBonus,
                onGo = { hardNoticeSeen = true }
            )
        }
    }
}

/** Pantalla completa que anuncia las preguntas difíciles o un Nuevo Reto: entra con rebote y vibración. */
@Composable
private fun HardQuestionsNotice(badgeText: String, isBonus: Boolean, onGo: () -> Unit) {
    val strings = LocalStrings.current
    val haptics = LocalHapticFeedback.current
    val pop = remember { Animatable(0.3f) }
    val shake = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
        pop.animateTo(1f, spring(dampingRatio = 0.38f, stiffness = Spring.StiffnessMediumLow))
        repeat(3) {
            shake.animateTo(5f, tween(55))
            shake.animateTo(-5f, tween(55))
        }
        shake.animateTo(0f, tween(55))
    }
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(
                Brush.verticalGradient(
                    if (isBonus) listOf(Color(0xFF7C3AED), Color(0xFFEA580C), Color(0xFFDC2626))
                    else listOf(Color(0xFFF97316), Color(0xFFDC2626))
                )
            )
            // Tapa la pregunta de atrás: los toques no pasan hasta pulsar «¡Vamos!».
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {},
        contentAlignment = Alignment.Center
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(28.dp)
                .graphicsLayer {
                    scaleX = pop.value
                    scaleY = pop.value
                    rotationZ = shake.value
                },
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            androidx.compose.material3.Surface(
                shape = RoundedCornerShape(50),
                color = Color.White.copy(alpha = 0.22f)
            ) {
                Text(
                    text = badgeText,
                    style = MaterialTheme.typography.labelLarge,
                    fontWeight = FontWeight.ExtraBold,
                    color = Color.White,
                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 6.dp)
                )
            }
            KawsayLlamaMascot(mood = KawsayMood.CELEBRATING, size = 180.dp, framing = MascotFraming.FREE)
            Text(
                if (isBonus) strings.newChallengeNoticeTitle else strings.hardComingTitle,
                style = MaterialTheme.typography.headlineLarge,
                fontWeight = FontWeight.ExtraBold,
                color = Color.White,
                textAlign = TextAlign.Center
            )
            Text(
                if (isBonus) strings.newChallengeNoticeText else strings.hardComingText,
                style = MaterialTheme.typography.titleLarge,
                color = Color.White.copy(alpha = 0.95f),
                textAlign = TextAlign.Center
            )
            Spacer(Modifier.height(8.dp))
            Button(
                onClick = onGo,
                shape = RoundedCornerShape(18.dp),
                colors = ButtonDefaults.buttonColors(containerColor = Color.White, contentColor = Color(0xFFDC2626)),
                elevation = ButtonDefaults.buttonElevation(defaultElevation = 4.dp),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(60.dp)
            ) {
                Text(strings.hardComingButton, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.ExtraBold)
            }
        }
    }
}

@Composable
private fun QuestionStep(
    lesson: LessonState,
    onSelect: (Int) -> Unit,
    onCheck: () -> Unit,
    onNext: () -> Unit,
    onClose: () -> Unit
) {
    val q = lesson.question ?: return
    val strings = LocalStrings.current
    Column(modifier = Modifier.fillMaxSize()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 8.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            IconButton(onClick = onClose) { Icon(Icons.Default.Close, contentDescription = "Salir de la lección") }
            SegmentedProgress(
                results = lesson.results,
                current = lesson.current,
                modifier = Modifier
                    .weight(1f)
                    .padding(end = 12.dp)
            )
        }

        AnimatedContent(
            targetState = lesson.current,
            transitionSpec = {
                (slideInHorizontally { it / 2 } + fadeIn()) togetherWith slideOutHorizontally { -it / 2 }
            },
            label = "pregunta",
            modifier = Modifier.weight(1f)
        ) { index ->
            val question = lesson.questions[index]
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 20.dp, vertical = 8.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    KawsayLlamaMascot(
                        mood = if (lesson.revealed && lesson.results[index] == true) KawsayMood.CELEBRATING else KawsayMood.THINKING,
                        size = 72.dp,
                        framing = MascotFraming.FREE
                    )
                    Spacer(Modifier.size(12.dp))
                    Text(
                        when (lesson.node.type) {
                            NodeType.FINAL -> "${strings.finalChallenge} · ${strings.question(index + 1, lesson.questions.size)}"
                            NodeType.BONUS_CHALLENGE -> "⚡ ${strings.newChallengeTitle} · ${strings.question(index + 1, lesson.questions.size)}"
                            NodeType.LESSON -> strings.question(index + 1, lesson.questions.size)
                        },
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                QuestionHeader(area = question.area, question = question.question, difficulty = question.difficulty)
                Spacer(Modifier.height(4.dp))
                question.options.forEachIndexed { i, option ->
                    AnswerOption(
                        letter = 'A' + i,
                        text = option,
                        state = optionStateFor(i, lesson.selected, question.correctIndex, lesson.revealed),
                        onClick = { onSelect(i) },
                        enabled = !lesson.revealed
                    )
                }
                Spacer(Modifier.height(8.dp))
            }
        }

        Box(modifier = Modifier.padding(16.dp)) {
            if (lesson.revealed) {
                val correct = lesson.results[lesson.current] == true
                val appear = remember(lesson.current) { MutableTransitionState(false).apply { targetState = true } }
                // Nombre completo: dentro de Box+Column el compilador no elige la versión con ColumnScope.
                androidx.compose.animation.AnimatedVisibility(visibleState = appear, enter = slideInVertically { it } + fadeIn()) {
                    FeedbackPanel(
                        isCorrect = correct,
                        explanation = q.explanation,
                        correctAnswer = q.options[q.correctIndex],
                        buttonText = if (lesson.current + 1 < lesson.questions.size) strings.continueText else strings.seeResult,
                        onContinue = onNext
                    )
                }
            } else {
                KawsayButton(
                    text = strings.check,
                    onClick = onCheck,
                    enabled = lesson.selected != null,
                    color = AreaStyle.color(q.area)
                )
            }
        }
    }
}

@Composable
private fun LessonResult(lesson: LessonState, onContinue: () -> Unit, onRetry: () -> Unit) {
    val strings = LocalStrings.current
    val starAnims = remember { List(3) { Animatable(0f) } }
    LaunchedEffect(Unit) {
        starAnims.forEachIndexed { i, a ->
            if (i < lesson.stars) {
                delay(250)
                a.animateTo(1f, spring(dampingRatio = 0.35f))
            }
        }
    }
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        KawsayLlamaMascot(
            mood = if (lesson.passed) KawsayMood.CELEBRATING else KawsayMood.IDLE,
            size = 190.dp,
            framing = MascotFraming.FREE
        )
        Spacer(Modifier.height(20.dp))
        Text(
            text = when {
                lesson.passed && lesson.node.type == NodeType.FINAL -> strings.gradePassed
                lesson.passed && lesson.node.type == NodeType.BONUS_CHALLENGE -> strings.newChallengePassed
                lesson.passed -> strings.stopPassed
                else -> strings.almost
            },
            style = MaterialTheme.typography.headlineMedium,
            color = if (lesson.passed) MaterialTheme.colorScheme.primary else Color(0xFFDC2626),
            textAlign = TextAlign.Center
        )
        Spacer(Modifier.height(12.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            starAnims.forEachIndexed { i, a ->
                Icon(
                    Icons.Default.Star, null,
                    tint = if (i < lesson.stars) Color(0xFFF59E0B) else Color(0xFFE2E8F0),
                    modifier = Modifier
                        .size(56.dp)
                        .scale(if (i < lesson.stars) a.value.coerceAtLeast(0.01f) else 1f)
                )
            }
        }
        Spacer(Modifier.height(12.dp))
        Text(
            strings.correctCount(lesson.correctCount, lesson.questions.size),
            style = MaterialTheme.typography.titleMedium
        )
        if (!lesson.passed) {
            Text(
                strings.needCorrect(lesson.required),
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }
        Spacer(Modifier.height(28.dp))
        if (lesson.passed) {
            KawsayButton(text = strings.keepGoing, onClick = onContinue)
        } else {
            KawsayButton(text = strings.tryAgain, onClick = onRetry, color = Color(0xFFEA580C))
            Spacer(Modifier.height(10.dp))
            OutlinedButton(onClick = onContinue, modifier = Modifier.fillMaxWidth().height(52.dp)) {
                Text(strings.backToRoute)
            }
        }
    }
}
