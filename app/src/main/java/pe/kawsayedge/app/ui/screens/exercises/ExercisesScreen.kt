package pe.kawsayedge.app.ui.screens.exercises

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.foundation.shape.RoundedCornerShape
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.ui.components.AnswerOption
import pe.kawsayedge.app.ui.components.FeedbackPanel
import pe.kawsayedge.app.ui.components.QuestionHeader
import pe.kawsayedge.app.ui.components.SegmentedProgress
import pe.kawsayedge.app.ui.components.optionStateFor
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.i18n.LocalStrings
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.components.MascotFraming
import pe.kawsayedge.app.ui.viewmodel.KawsayUiState

@Composable
fun ExercisesScreen(
    state: KawsayUiState,
    onSelectSubject: (String) -> Unit,
    onSelectGrade: (Int) -> Unit,
    onSelectDifficulty: (Int?) -> Unit,
    onGenerateExercises: () -> Unit,
    onAnswerQuiz: (Int) -> Unit,
    onNextQuiz: () -> Unit
) {
    val strings = LocalStrings.current
    val haptics = LocalHapticFeedback.current
    val subjects = StudyRoute.AREA_ORDER
    val difficulties: List<Int?> = listOf(null, 1, 2, 3)

    LaunchedEffect(
        state.selectedSubject,
        state.selectedQuizGrade,
        state.selectedQuizDifficulty,
        state.selectedSchool?.codigoModular
    ) {
        if (state.quizzes.isEmpty() && !state.isGeneratingQuizzes) onGenerateExercises()
    }

    val currentQuiz = state.quizzes.getOrNull(state.currentQuizIndex)
    val isHardCurrent = currentQuiz != null && currentQuiz.difficulty >= StudyRoute.HARD
    LaunchedEffect(state.currentQuizIndex, isHardCurrent) {
        if (isHardCurrent && state.selectedQuizOption == null) {
            haptics.performHapticFeedback(HapticFeedbackType.LongPress)
        }
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        // Cabecera gamificada con estrellas y Kawsay
        item {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = LocalStrings.current.challengesTitle,
                        style = MaterialTheme.typography.headlineMedium,
                        color = MaterialTheme.colorScheme.primary
                    )
                    Text(
                        text = state.selectedSchool?.nombreIE ?: "Práctica rural",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                Surface(
                    shape = CircleShape,
                    color = MaterialTheme.colorScheme.secondaryContainer
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 7.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Star,
                            contentDescription = null,
                            tint = Color(0xFFD97706)
                        )
                        Text(
                            text = "${state.quizScore} pts",
                            style = MaterialTheme.typography.titleMedium,
                            color = Color(0xFF78350F),
                            fontWeight = FontWeight.ExtraBold
                        )
                    }
                }
            }
        }

        // Selector rápido de materia, grado (1°-6°) y dificultad (Todas / Fácil / Media / Difícil)
        item {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(subjects) { subj ->
                        FilterChip(
                            selected = state.selectedSubject == subj,
                            onClick = { onSelectSubject(subj) },
                            modifier = Modifier.heightIn(min = 44.dp),
                            label = { Text(subj) }
                        )
                    }
                }
                LazyRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    items((1..6).toList()) { g ->
                        FilterChip(
                            selected = state.selectedQuizGrade == g,
                            onClick = { onSelectGrade(g) },
                            modifier = Modifier.heightIn(min = 42.dp),
                            label = { Text("${g}° grado") }
                        )
                    }
                }
                LazyRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    items(difficulties) { diff ->
                        val label = when (diff) {
                            1 -> "★ ${strings.difficulty(1)}"
                            2 -> "★★ ${strings.difficulty(2)}"
                            3 -> "★★★ ${strings.difficulty(3)}"
                            else -> strings.allDifficulties
                        }
                        FilterChip(
                            selected = state.selectedQuizDifficulty == diff,
                            onClick = { onSelectDifficulty(diff) },
                            modifier = Modifier.heightIn(min = 42.dp),
                            label = { Text(label) }
                        )
                    }
                }
            }
        }

        // Kawsay preparando preguntas nuevas
        if (state.isGeneratingQuizzes) {
            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = MaterialTheme.shapes.large,
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.secondaryContainer)
                ) {
                    Row(
                        modifier = Modifier.padding(16.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        KawsayLlamaMascot(mood = KawsayMood.THINKING, size = 72.dp)
                        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text(
                                text = "Kawsay está preparando tus retos de ${state.selectedSubject}...",
                                style = MaterialTheme.typography.titleMedium,
                                color = MaterialTheme.colorScheme.onSecondaryContainer
                            )
                            LinearProgressIndicator(modifier = Modifier.fillMaxWidth().clip(CircleShape))
                        }
                    }
                }
            }
        }

        // Progreso + Pregunta actual (mismos componentes que la Ruta)
        if (currentQuiz != null && !state.isGeneratingQuizzes) {
            val revealed = state.selectedQuizOption != null
            item {
                AnimatedVisibility(
                    visible = isHardCurrent && !revealed,
                    enter = fadeIn(),
                    exit = fadeOut()
                ) {
                    Surface(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(bottom = 10.dp),
                        shape = RoundedCornerShape(18.dp),
                        color = Color(0xFFFFEDD5),
                        border = BorderStroke(1.5.dp, Color(0xFFEA580C))
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            KawsayLlamaMascot(
                                mood = KawsayMood.CELEBRATING,
                                size = 44.dp,
                                framing = MascotFraming.BUST,
                                animate = false
                            )
                            Text(
                                text = strings.hardChallengeBanner,
                                style = MaterialTheme.typography.labelLarge,
                                fontWeight = FontWeight.ExtraBold,
                                color = Color(0xFF9A3412)
                            )
                        }
                    }
                }
                val total = state.quizzes.size.coerceAtLeast(1)
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(24.dp),
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                    elevation = CardDefaults.cardElevation(defaultElevation = 3.dp)
                ) {
                    Column(
                        modifier = Modifier.padding(18.dp),
                        verticalArrangement = Arrangement.spacedBy(14.dp)
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = strings.question(state.currentQuizIndex + 1, total),
                                style = MaterialTheme.typography.labelLarge,
                                color = MaterialTheme.colorScheme.primary,
                                fontWeight = FontWeight.Bold
                            )
                            Text(
                                text = currentQuiz.gradeLevel,
                                style = MaterialTheme.typography.labelMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        SegmentedProgress(
                            results = List(total) { i ->
                                when {
                                    i < state.currentQuizIndex -> state.quizResults.getOrNull(i)
                                    i == state.currentQuizIndex && revealed ->
                                        state.selectedQuizOption == currentQuiz.correctIndex
                                    else -> null
                                }
                            },
                            current = state.currentQuizIndex
                        )
                        QuestionHeader(
                            area = state.selectedSubject,
                            question = currentQuiz.question,
                            difficulty = currentQuiz.difficulty
                        )
                        currentQuiz.options.forEachIndexed { idx, option ->
                            AnswerOption(
                                letter = 'A' + idx,
                                text = option,
                                state = optionStateFor(idx, state.selectedQuizOption, currentQuiz.correctIndex, revealed),
                                onClick = { onAnswerQuiz(idx) },
                                enabled = !revealed
                            )
                        }
                    }
                }
            }

            // Retroalimentación al estilo de las apps de idiomas
            if (revealed) {
                item {
                    val isCorrect = state.selectedQuizOption == currentQuiz.correctIndex
                    FeedbackPanel(
                        isCorrect = isCorrect,
                        explanation = currentQuiz.explanation,
                        correctAnswer = currentQuiz.options.getOrNull(currentQuiz.correctIndex),
                        buttonText = if (state.currentQuizIndex + 1 >= state.quizzes.size) LocalStrings.current.newChallenges
                        else LocalStrings.current.nextChallenge,
                        onContinue = onNextQuiz
                    )
                }
            }
        }
    }
}
