package pe.kawsayedge.app.ui.screens.tutor

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.automirrored.filled.VolumeUp
import androidx.compose.material.icons.filled.DeleteSweep
import androidx.compose.material3.IconButton
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilledIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.foundation.BorderStroke
import androidx.compose.material.icons.filled.Info
import androidx.compose.ui.graphics.Color
import pe.kawsayedge.app.ui.i18n.LocalStrings
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.components.MascotFraming
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.components.PromptStarterChips
import pe.kawsayedge.app.ui.viewmodel.KawsayUiState

@Composable
fun TutorScreen(
    state: KawsayUiState,
    onSelectSubject: (String) -> Unit,
    onSendQuestion: (String) -> Unit,
    onSpeakText: (String) -> Unit,
    onClearChat: () -> Unit = {},
    onOpenModelSetup: () -> Unit = {}
) {
    val strings = LocalStrings.current
    var input by remember { mutableStateOf("") }
    val listState = rememberLazyListState()
    val subjects = pe.kawsayedge.app.domain.route.StudyRoute.AREA_ORDER
    val starters = listOf(
        "Área de una chacra de 12m × 8m",
        "¿Cómo funcionan los paneles solares?",
        "Explícamelo con un ejemplo en Quechua"
    )

    LaunchedEffect(state.messages.size) {
        if (state.messages.isNotEmpty()) {
            listState.animateScrollToItem(state.messages.lastIndex)
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        // Cabecera compacta con Kawsay animada reaccionando en vivo
        Card(
            modifier = Modifier.fillMaxWidth(),
            shape = MaterialTheme.shapes.large,
            colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface)
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(10.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                KawsayLlamaMascot(
                    mood = state.mascotMood,
                    size = 76.dp
                )
                Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(
                        text = when (state.mascotMood) {
                            KawsayMood.THINKING -> strings.tutorThinking
                            KawsayMood.TALKING -> strings.tutorTalking
                            else -> "Tutor ${state.selectedSubject} • ${state.selectedSchool?.distrito ?: "Rural"}"
                        },
                        style = MaterialTheme.typography.titleMedium,
                        color = MaterialTheme.colorScheme.primary
                    )
                    Text(
                        text = "Pregúntame lo que quieras de ${state.selectedSubject}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                if (state.messages.isNotEmpty()) {
                    IconButton(onClick = onClearChat, enabled = !state.isStreaming) {
                        Icon(Icons.Default.DeleteSweep, contentDescription = "Nueva conversación")
                    }
                }
            }
        }

        // Aviso claro cuando el teléfono no tiene el modelo: así nadie confunde el modo básico con una respuesta real.
        if (!state.isModelReady) {
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.medium,
                colors = CardDefaults.cardColors(containerColor = Color(0xFFFFF7ED)),
                border = BorderStroke(1.5.dp, Color(0xFFFDBA74))
            ) {
                Row(
                    modifier = Modifier.padding(12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Icon(Icons.Default.Info, contentDescription = null, tint = Color(0xFFEA580C))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(strings.basicModeTitle, style = MaterialTheme.typography.titleSmall, color = Color(0xFF9A3412))
                        Text(strings.basicModeText, style = MaterialTheme.typography.bodySmall, color = Color(0xFF7C2D12))
                    }
                    TextButton(onClick = onOpenModelSetup) {
                        Text(strings.basicModeButton, color = Color(0xFFEA580C), fontWeight = FontWeight.ExtraBold)
                    }
                }
            }
        }

        // Chips horizontales de materias (sin cortar texto en pantallas angostas)
        LazyRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            items(subjects) { subj ->
                FilterChip(
                    selected = state.selectedSubject == subj,
                    onClick = { onSelectSubject(subj) },
                    modifier = Modifier.heightIn(min = 48.dp),
                    label = { Text(subj) }
                )
            }
        }

        // Feed de conversación
        LazyColumn(
            state = listState,
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth(),
            contentPadding = PaddingValues(vertical = 4.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            if (state.messages.isEmpty()) {
                item {
                    Card(
                        colors = CardDefaults.cardColors(
                            containerColor = MaterialTheme.colorScheme.secondaryContainer
                        ),
                        shape = MaterialTheme.shapes.medium
                    ) {
                        Column(modifier = Modifier.padding(14.dp)) {
                            Text(
                                text = "¡Allillanchu! Soy Kawsay 🦙",
                                style = MaterialTheme.typography.titleMedium,
                                color = MaterialTheme.colorScheme.onSecondaryContainer
                            )
                            Spacer(modifier = Modifier.padding(2.dp))
                            Text(
                                text = "Pregúntame sobre ${state.selectedSubject}. Adapto los ejemplos a ${state.selectedSchool?.nombreIE ?: "tu colegio"} (${state.selectedSchool?.lenguaOriginaria ?: "Quechua"}) sin necesidad de internet.",
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSecondaryContainer
                            )
                        }
                    }
                }
            }

            items(state.messages, key = { it.id }) { msg ->
                Box(
                    modifier = Modifier.fillMaxWidth(),
                    contentAlignment = if (msg.isUser) Alignment.CenterEnd else Alignment.CenterStart
                ) {
                  Row(
                    verticalAlignment = Alignment.Bottom,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                  ) {
                    if (!msg.isUser) {
                        val isActiveStreamingBubble = state.isStreaming && msg.id == state.messages.lastOrNull()?.id
                        KawsayLlamaMascot(
                            mood = if (isActiveStreamingBubble) KawsayMood.TALKING else KawsayMood.IDLE,
                            size = 38.dp,
                            framing = MascotFraming.BUST,
                            animate = isActiveStreamingBubble
                        )
                    }
                    Card(
                        modifier = Modifier.widthIn(max = if (msg.isUser) 310.dp else 280.dp),
                        shape = if (msg.isUser) {
                            RoundedCornerShape(20.dp, 20.dp, 4.dp, 20.dp)
                        } else {
                            RoundedCornerShape(20.dp, 20.dp, 20.dp, 4.dp)
                        },
                        colors = CardDefaults.cardColors(
                            containerColor = if (msg.isUser) MaterialTheme.colorScheme.primary
                            else MaterialTheme.colorScheme.surface
                        ),
                        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
                    ) {
                        Column(modifier = Modifier.padding(13.dp)) {
                            if (!msg.isUser) {
                                Surface(
                                    shape = RoundedCornerShape(999.dp),
                                    color = MaterialTheme.colorScheme.primaryContainer
                                ) {
                                    Text(
                                        text = "Kawsay 🦙",
                                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp),
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.primary,
                                        fontWeight = FontWeight.Bold
                                    )
                                }
                                Spacer(modifier = Modifier.padding(3.dp))
                            }
                            Text(
                                text = msg.text.ifBlank { "Kawsay está pensando..." },
                                color = if (msg.isUser) MaterialTheme.colorScheme.onPrimary
                                else MaterialTheme.colorScheme.onSurface,
                                style = MaterialTheme.typography.bodyMedium
                            )
                            if (!msg.isUser && msg.text.isNotBlank() && !state.isStreaming) {
                                TextButton(
                                    onClick = { onSpeakText(msg.text) },
                                    contentPadding = PaddingValues(horizontal = 4.dp, vertical = 0.dp)
                                ) {
                                    Icon(
                                        imageVector = Icons.AutoMirrored.Filled.VolumeUp,
                                        contentDescription = strings.listen,
                                        modifier = Modifier.padding(end = 4.dp)
                                    )
                                    Text(strings.listen)
                                }
                                if (state.isModelReady) {
                                    Text(
                                        text = strings.mayBeWrong,
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                            }
                        }
                    }
                  }
                }
            }
        }

        PromptStarterChips(
            prompts = starters,
            onSelectPrompt = { onSendQuestion(it) }
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedTextField(
                value = input,
                onValueChange = { input = it },
                modifier = Modifier.weight(1f),
                placeholder = { Text(strings.tutorPlaceholder) },
                singleLine = true,
                shape = RoundedCornerShape(18.dp)
            )
            FilledIconButton(
                onClick = {
                    val q = input
                    input = ""
                    onSendQuestion(q)
                },
                enabled = !state.isStreaming && input.isNotBlank(),
                modifier = Modifier.heightIn(min = 52.dp)
            ) {
                Icon(Icons.AutoMirrored.Filled.Send, contentDescription = "Enviar")
            }
        }
    }
}
