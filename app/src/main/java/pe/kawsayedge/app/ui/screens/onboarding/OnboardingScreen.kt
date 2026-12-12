package pe.kawsayedge.app.ui.screens.onboarding

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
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
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.automirrored.filled.MenuBook
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Map
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.UploadFile
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import pe.kawsayedge.app.data.learning.GradeProgress
import pe.kawsayedge.app.data.learning.StudentProgressSummary
import pe.kawsayedge.app.domain.model.RuralContext
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.ui.components.ContextualBannerCard
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.i18n.LocalStrings
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.viewmodel.KawsayUiState

@Composable
fun OnboardingScreen(
    state: KawsayUiState,
    onSearchFts: (String) -> Unit,
    onSelectDepartment: (String) -> Unit,
    onSelectSchool: (RuralContext) -> Unit,
    onImportModelUri: (android.net.Uri) -> Unit,
    onContinueToTutor: () -> Unit,
    onOpenExercises: () -> Unit,
    routeProgress: GradeProgress = GradeProgress(),
    allGradesProgress: Map<Int, GradeProgress> = emptyMap(),
    studentSummary: StudentProgressSummary = StudentProgressSummary(),
    routeGrade: Int = 1,
    onSaveStudentName: (String) -> Unit = {},
    onSelectRouteGrade: (Int) -> Unit = {},
    onOpenRoute: () -> Unit = {},
    onOpenReadings: () -> Unit = {}
) {
    val strings = LocalStrings.current
    var showStudentDialog by rememberSaveable { mutableStateOf(false) }
    var draftName by rememberSaveable(studentSummary.studentName) { mutableStateOf(studentSummary.studentName) }
    val filePicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri != null) onImportModelUri(uri)
    }

    if (showStudentDialog) {
        AlertDialog(
            onDismissRequest = { showStudentDialog = false },
            title = { Text(strings.studentProgressTitle) },
            text = {
                OutlinedTextField(
                    value = draftName,
                    onValueChange = { draftName = it },
                    label = { Text(strings.studentNamePlaceholder) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
            },
            confirmButton = {
                Button(onClick = {
                    onSaveStudentName(draftName)
                    showStudentDialog = false
                }) {
                    Text(strings.saveText)
                }
            },
            dismissButton = {
                TextButton(onClick = { showStudentDialog = false }) {
                    Text(strings.cancelText)
                }
            }
        )
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // 1. Hero Card con Llama Kawsay animada + CTA inmediato
        item {
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.large,
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(
                            Brush.horizontalGradient(
                                listOf(MaterialTheme.colorScheme.primaryContainer, MaterialTheme.colorScheme.surface)
                            )
                        )
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    KawsayLlamaMascot(
                        mood = KawsayMood.IDLE,
                        size = 104.dp,
                        onClick = onContinueToTutor
                    )
                    Column(modifier = Modifier.weight(1f)) {
                        Surface(
                            shape = CircleShape,
                            color = MaterialTheme.colorScheme.secondaryContainer
                        ) {
                            Text(
                                text = "ODS 4 • Sin internet",
                                modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSecondaryContainer,
                                fontWeight = FontWeight.ExtraBold
                            )
                        }
                        Spacer(modifier = Modifier.height(6.dp))
                        Text(
                            text = strings.heroGreeting,
                            style = MaterialTheme.typography.headlineMedium,
                            color = MaterialTheme.colorScheme.primary
                        )
                        Text(
                            text = strings.heroText,
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }

        // 2. Progreso en la Ruta de estudio (estilo app de idiomas)
        item {
            RouteProgressCard(progress = routeProgress, grade = routeGrade, onOpenRoute = onOpenRoute)
        }

        // 2b. Registro y panel de avance offline del estudiante (1°–6°, estrellas, precisión y racha)
        item {
            StudentProgressCard(
                summary = studentSummary,
                allGradesProgress = allGradesProgress,
                activeGrade = routeGrade,
                onEditStudent = {
                    draftName = studentSummary.studentName
                    showStudentDialog = true
                },
                onSelectGrade = onSelectRouteGrade
            )
        }

        // Lecturas: Kawsay ayuda a entender un texto
        item {
            ReadingsCard(title = strings.readingsTitle, text = strings.readingsText, onClick = onOpenReadings)
        }

        // 3. Accesos rápidos arriba (sin tener que scrollear hasta el fondo)
        item {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Button(
                    onClick = onContinueToTutor,
                    enabled = state.selectedSchool != null,
                    modifier = Modifier
                        .weight(1f)
                        .heightIn(min = 50.dp)
                ) {
                    Text(strings.askKawsay)
                }
                OutlinedButton(
                    onClick = onOpenExercises,
                    enabled = state.selectedSchool != null,
                    modifier = Modifier
                        .weight(1f)
                        .heightIn(min = 50.dp)
                ) {
                    Text("${strings.challenges} (${state.quizScore} ★)")
                }
            }
        }

        // 3. Banner KPI del colegio rural elegido
        item {
            state.selectedSchool?.let { school ->
                ContextualBannerCard(school = school)
            }
        }

        // 4. Buscador FTS4 + Filtro horizontal de departamentos
        item {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text(
                    text = strings.chooseSchool,
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.primary
                )
                OutlinedTextField(
                    value = state.ftsQuery,
                    onValueChange = onSearchFts,
                    modifier = Modifier.fillMaxWidth(),
                    leadingIcon = { Icon(Icons.Default.Search, contentDescription = null) },
                    label = { Text("Buscar colegio, UGEL, distrito o lengua") },
                    singleLine = true,
                    shape = MaterialTheme.shapes.medium
                )
                LazyRow(
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    items(state.departamentos) { dept ->
                        FilterChip(
                            selected = (state.selectedDepartment ?: state.selectedSchool?.departamento) == dept,
                            onClick = { onSelectDepartment(dept) },
                            modifier = Modifier.heightIn(min = 48.dp),
                            label = { Text(dept) }
                        )
                    }
                }
            }
        }

        // 5. Lista limpia de colegios rurales
        items(state.schools, key = { it.codigoModular }) { school ->
            val selected = state.selectedSchool?.codigoModular == school.codigoModular
            Card(
                onClick = { onSelectSchool(school) },
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.medium,
                border = BorderStroke(
                    width = if (selected) 2.dp else 1.dp,
                    color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outline
                ),
                colors = CardDefaults.cardColors(
                    containerColor = if (selected) MaterialTheme.colorScheme.primaryContainer
                    else MaterialTheme.colorScheme.surface
                )
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = school.nombreIE,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold
                        )
                        Text(
                            text = "${school.distrito} • ${school.ugel} • ${school.estudiantes} alumnos",
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = "${school.ruralidad} • ${school.lenguaOriginaria} • ${school.estadoConectividad}",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                    if (selected) {
                        Icon(
                            imageVector = Icons.Default.CheckCircle,
                            contentDescription = "Seleccionado",
                            tint = MaterialTheme.colorScheme.primary
                        )
                    }
                }
            }
        }

        // 6. Cerebro de Kawsay: estado simple del modelo local, sin datos técnicos
        item {
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.large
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
                        Text("Cerebro de WasiTutor", style = MaterialTheme.typography.titleMedium)
                        Surface(
                            shape = CircleShape,
                            color = if (state.isModelReady) Color(0xFFD8F3DC)
                            else MaterialTheme.colorScheme.secondaryContainer
                        ) {
                            Text(
                                text = if (state.isModelReady) "Listo" else "Modo básico",
                                modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                                style = MaterialTheme.typography.labelSmall,
                                color = Color(0xFF1B4332),
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }
                    Text(
                        text = if (state.isModelReady) {
                            "Kawsay ya puede explicar, crear retos y resumir lecturas en tu teléfono."
                        } else {
                            "Kawsay responde con lecciones guardadas. Carga el archivo del modelo para que piense por sí mismo."
                        },
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    if (!state.isModelReady || state.isImportingModel) {
                        OutlinedButton(
                            onClick = { filePicker.launch(arrayOf("*/*")) },
                            enabled = !state.isImportingModel,
                            modifier = Modifier
                                .fillMaxWidth()
                                .heightIn(min = 48.dp)
                        ) {
                            Icon(Icons.Default.UploadFile, contentDescription = null)
                            Spacer(modifier = Modifier.padding(4.dp))
                            Text(if (state.isImportingModel) "Cargando..." else "Cargar modelo (.task)")
                        }
                    }
                }
            }
            Spacer(modifier = Modifier.height(8.dp))
        }
    }
}


@Composable
private fun RouteProgressCard(progress: GradeProgress, grade: Int, onOpenRoute: () -> Unit) {
    val strings = LocalStrings.current
    val total = remember(grade) { StudyRoute.nodesFor(grade).size }
    val done = progress.completed.coerceAtMost(total)
    Card(
        onClick = onOpenRoute,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(22.dp),
        colors = CardDefaults.cardColors(containerColor = Color.Transparent)
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(Brush.linearGradient(listOf(Color(0xFFF59E0B), Color(0xFFEA580C))))
                .padding(16.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                Box(
                    modifier = Modifier
                        .size(52.dp)
                        .clip(CircleShape)
                        .background(Color.White.copy(alpha = 0.25f)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(Icons.Default.Map, contentDescription = null, tint = Color.White, modifier = Modifier.size(28.dp))
                }
                Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(
                        text = strings.yourRoute(grade),
                        style = MaterialTheme.typography.titleMedium,
                        color = Color.White,
                        fontWeight = FontWeight.ExtraBold
                    )
                    Text(
                        text = if (done >= total) strings.routeDoneShort
                        else strings.routeStop(done + 1, total),
                        style = MaterialTheme.typography.bodySmall,
                        color = Color.White.copy(alpha = 0.85f)
                    )
                    LinearProgressIndicator(
                        progress = { done / total.toFloat() },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(8.dp)
                            .clip(CircleShape),
                        color = Color.White,
                        trackColor = Color.White.copy(alpha = 0.3f)
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(Icons.Default.Star, contentDescription = null, tint = Color(0xFFFEF3C7), modifier = Modifier.size(20.dp))
                    Text(
                        text = "${progress.totalStars}",
                        style = MaterialTheme.typography.titleMedium,
                        color = Color.White,
                        fontWeight = FontWeight.Bold
                    )
                }
            }
        }
    }
}

@Composable
private fun ReadingsCard(title: String, text: String, onClick: () -> Unit) {
    Card(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(22.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFFEDE9FE))
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(52.dp)
                    .clip(CircleShape)
                    .background(Color(0xFF7C3AED)),
                contentAlignment = Alignment.Center
            ) {
                Icon(Icons.AutoMirrored.Filled.MenuBook, contentDescription = null, tint = Color.White, modifier = Modifier.size(28.dp))
            }
            Column(modifier = Modifier.weight(1f)) {
                Text(title, style = MaterialTheme.typography.titleMedium, color = Color(0xFF4C1D95), fontWeight = FontWeight.ExtraBold)
                Text(text, style = MaterialTheme.typography.bodySmall, color = Color(0xFF5B21B6))
            }
            Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = null, tint = Color(0xFF7C3AED))
        }
    }
}

@Composable
private fun StudentProgressCard(
    summary: StudentProgressSummary,
    allGradesProgress: Map<Int, GradeProgress>,
    activeGrade: Int,
    onEditStudent: () -> Unit,
    onSelectGrade: (Int) -> Unit
) {
    val strings = LocalStrings.current
    val nodesPerGrade = remember { StudyRoute.nodesFor(1).size }
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(22.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.5f)),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Row(
                    modifier = Modifier.weight(1f),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(42.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.primaryContainer),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.Person,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.primary
                        )
                    }
                    Column {
                        Text(
                            text = summary.studentName.ifBlank { strings.studentGuestName },
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.ExtraBold,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                        Text(
                            text = strings.stopsTotal(summary.totalCompletedStops, summary.totalStopsAllGrades),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
                OutlinedButton(
                    onClick = onEditStudent,
                    contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp)
                ) {
                    Icon(Icons.Default.Edit, contentDescription = null, modifier = Modifier.size(16.dp))
                    Spacer(modifier = Modifier.size(4.dp))
                    Text(
                        text = if (summary.studentName.isBlank()) strings.registerStudent else strings.editStudent,
                        style = MaterialTheme.typography.labelMedium
                    )
                }
            }

            // KPIs del avance: Estrellas, Precisión y Racha diaria (todo guardado offline)
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                ProgressStatPill(
                    title = "★ ${summary.totalStars}",
                    subtitle = "/ ${summary.maxStarsAllGrades}",
                    bg = Color(0xFFFEF3C7),
                    fg = Color(0xFF92400E),
                    modifier = Modifier.weight(1f)
                )
                ProgressStatPill(
                    title = "${summary.accuracyPercent}%",
                    subtitle = strings.accuracyLabel,
                    bg = Color(0xFFDCFCE7),
                    fg = Color(0xFF166534),
                    modifier = Modifier.weight(1f)
                )
                ProgressStatPill(
                    title = "🔥 ${strings.streakDays(summary.studyStreakDays)}",
                    subtitle = if (summary.completedLessonsCount > 0) "${summary.completedLessonsCount} ok" else "Offline",
                    bg = Color(0xFFFFEDD5),
                    fg = Color(0xFF9A3412),
                    modifier = Modifier.weight(1f)
                )
            }

            // Avance rápido por cada grado (1° a 6°): tocar un grado abre directo su ruta
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                (1..6).forEach { g ->
                    val done = (allGradesProgress[g]?.completed ?: 0).coerceAtMost(nodesPerGrade)
                    val selected = g == activeGrade
                    Surface(
                        onClick = { onSelectGrade(g) },
                        modifier = Modifier.weight(1f),
                        shape = RoundedCornerShape(12.dp),
                        color = if (selected) MaterialTheme.colorScheme.primaryContainer
                        else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f),
                        border = if (selected) BorderStroke(1.5.dp, MaterialTheme.colorScheme.primary) else null
                    ) {
                        Column(
                            modifier = Modifier.padding(vertical = 6.dp, horizontal = 2.dp),
                            horizontalAlignment = Alignment.CenterHorizontally
                        ) {
                            Text(
                                text = "${g}°",
                                style = MaterialTheme.typography.labelLarge,
                                fontWeight = FontWeight.ExtraBold,
                                color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurface
                            )
                            Text(
                                text = "$done/$nodesPerGrade",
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

@Composable
private fun ProgressStatPill(
    title: String,
    subtitle: String,
    bg: Color,
    fg: Color,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(14.dp),
        color = bg
    ) {
        Column(
            modifier = Modifier.padding(horizontal = 8.dp, vertical = 8.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.ExtraBold,
                color = fg,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.labelSmall,
                color = fg.copy(alpha = 0.85f),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}
