package pe.kawsayedge.app.ui.screens.summary

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.IconButton
import pe.kawsayedge.app.ui.i18n.LocalStrings
import androidx.compose.material.icons.automirrored.filled.VolumeUp
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.viewmodel.KawsayUiState

private data class SampleReading(val label: String, val title: String, val body: String)

private val SAMPLE_READINGS = listOf(
    SampleReading(
        label = "Semilla de Quinua (Cusco)",
        title = "El viaje de Kawsay y la semilla dorada",
        body = "En lo alto de Ausangate, la pequeña llama Kawsay encontró una semilla de quinua que brillaba con la luz del Inti. " +
            "Junto a los estudiantes de la comunidad midieron un surco de 4 metros de largo por 2 metros de ancho para sembrarla con agua limpia. " +
            "Al calcular los 8 metros cuadrados exactos del biohuerto escolar, comprendieron que el Ayni y las matemáticas fortalecen la cosecha."
    ),
    SampleReading(
        label = "Estrellas del Titicaca (Puno)",
        title = "Las estrellas sobre el Lago Titicaca",
        body = "A orillas del lago navegable más alto del mundo, Elena observaba cómo brillaban las estrellas sobre los totorales mientras repasaba fracciones. " +
            "Con ayuda de Kawsay dividió una balsa de totora en 6 partes iguales para calcular cuánto peso podía transportar con seguridad hasta la isla."
    )
)

@Composable
fun SummaryScreen(
    state: KawsayUiState,
    onSummarize: (String, String) -> Unit,
    onSpeakSummary: (String) -> Unit,
    onBack: () -> Unit = {}
) {
    var title by remember { mutableStateOf(SAMPLE_READINGS.first().title) }
    var text by remember { mutableStateOf(SAMPLE_READINGS.first().body) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onBack) {
                Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Volver")
            }
            Text(
                text = LocalStrings.current.readingsTitle,
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.primary
            )
        }
        Text(
            text = "Pega un texto del cole y Kawsay te cuenta las ideas principales y explica las palabras difíciles.",
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )

        // Lecturas de muestra listas con 1 toque
        LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            items(SAMPLE_READINGS) { sample ->
                AssistChip(
                    onClick = {
                        title = sample.title
                        text = sample.body
                    },
                    modifier = Modifier.heightIn(min = 48.dp),
                    label = { Text(sample.label) }
                )
            }
        }

        OutlinedTextField(
            value = title,
            onValueChange = { title = it },
            modifier = Modifier.fillMaxWidth(),
            label = { Text("Título de la lectura") },
            singleLine = true,
            shape = MaterialTheme.shapes.medium
        )

        OutlinedTextField(
            value = text,
            onValueChange = { text = it },
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 135.dp),
            label = { Text("Texto escolar para resumir") },
            shape = MaterialTheme.shapes.medium
        )

        Button(
            onClick = { onSummarize(title, text) },
            enabled = text.isNotBlank() && !state.isSummarizing,
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 50.dp)
        ) {
            Text(if (state.isSummarizing) "Kawsay está leyendo..." else "Resumir con Kawsay")
        }

        if (state.isSummarizing) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                KawsayLlamaMascot(mood = KawsayMood.THINKING, size = 64.dp)
                Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Leyendo con calma...", style = MaterialTheme.typography.titleMedium)
                    LinearProgressIndicator(modifier = Modifier.fillMaxWidth())
                }
            }
        }

        state.summary?.let { summary ->
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.large,
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
            ) {
                Column(
                    modifier = Modifier.padding(16.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = summary.title,
                            style = MaterialTheme.typography.titleMedium,
                            modifier = Modifier.weight(1f)
                        )
                        TextButton(
                            onClick = { onSpeakSummary("${summary.title}. ${summary.summaryBullets}") },
                            contentPadding = PaddingValues(horizontal = 6.dp)
                        ) {
                            Icon(Icons.AutoMirrored.Filled.VolumeUp, contentDescription = "Escuchar")
                            Spacer(modifier = Modifier.padding(2.dp))
                            Text("Oír")
                        }
                    }

                    Text(summary.summaryBullets, style = MaterialTheme.typography.bodyMedium)

                    Card(
                        colors = CardDefaults.cardColors(
                            containerColor = MaterialTheme.colorScheme.secondaryContainer
                        ),
                        shape = MaterialTheme.shapes.medium
                    ) {
                        Text(
                            text = "Palabras nuevas\n" + summary.glossary,
                            modifier = Modifier.padding(12.dp),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSecondaryContainer
                        )
                    }
                }
            }
        }
    }
}
