package pe.kawsayedge.app.ui.screens.route

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.Whatshot
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import pe.kawsayedge.app.domain.route.NodeType
import pe.kawsayedge.app.domain.route.RouteNode
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.ui.components.AreaStyle
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.components.MascotFraming
import pe.kawsayedge.app.ui.i18n.LocalStrings
import pe.kawsayedge.app.ui.viewmodel.RouteUiState
import kotlin.math.sin
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.spring
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.draw.rotate
import kotlin.math.floor
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.hypot
import androidx.compose.animation.core.Animatable
import androidx.compose.foundation.layout.widthIn
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.graphicsLayer

// Medidas del camino
private val NodeSize = 80.dp
private val FinalSize = 96.dp
private val Step = 152.dp
private val TopPad = 24.dp
private val BannerSpace = 108.dp
private val STOPS_PER_TRAMO = StudyRoute.LESSONS_PER_AREA

// Colores del camino (tierra andina) y del oro de los logros
private val Road = Color(0xFFE9DCC6)
private val RoadEdge = Color(0xFFD6C3A3)
private val Locked = Color(0xFFCBD5E1)
private val LockedDark = Color(0xFF94A3B8)
private val Gold = Color(0xFFF59E0B)
private val GoldDark = Color(0xFFB45309)
private val BonusFlame = Color(0xFFEA580C)
private val BonusFlameDark = Color(0xFF9A3412)

/** Un color alegre distinto para cada grado. */
private val GradeColors = listOf(
    Color(0xFF16A34A), Color(0xFF2563EB), Color(0xFFEA580C),
    Color(0xFF7C3AED), Color(0xFFDB2777), Color(0xFF0891B2)
)

private fun tramoOf(i: Float): Float {
    var total = 0f
    for (t in 1..StudyRoute.AREA_ORDER.size) {
        total += (i - (t * STOPS_PER_TRAMO - 1)).coerceIn(0f, 1f)
    }
    return total
}

private fun nodeX(i: Float, center: Dp, amp: Dp): Dp = center + amp * sin(i * 0.9f)
private fun nodeY(i: Float): Dp = TopPad + BannerSpace * (tramoOf(i) + 1f) + Step * i

/** Ruta de estudio de WasiTutor: tramos por curso (Matemática, Ciencia, Comunicación, Personal Social) + Nuevo Reto lateral. */
@Composable
fun RouteScreen(
    state: RouteUiState,
    schoolLevel: String?,
    onEnsureGrade: (String?) -> Unit,
    onSelectGrade: (Int) -> Unit,
    onOpenNode: (RouteNode) -> Unit,
    onOpenBonusChallenge: () -> Unit = {},
    onConsumeMessage: () -> Unit
) {
    val strings = LocalStrings.current
    LaunchedEffect(Unit) { onEnsureGrade(schoolLevel) }
    LaunchedEffect(state.message) {
        if (state.message != null) {
            delay(2200)
            onConsumeMessage()
        }
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(
                Brush.verticalGradient(
                    listOf(Color(0xFFBAE6FD), Color(0xFFE0F2FE), Color(0xFFDCFCE7), MaterialTheme.colorScheme.background)
                )
            )
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            GradeHeader(state, onSelectGrade, onOpenBonusChallenge)
            RoutePath(state, onOpenNode, onOpenBonusChallenge)
        }
        AnimatedVisibility(
            visible = state.message != null,
            enter = slideInVertically { it } + fadeIn(),
            exit = slideOutVertically { it } + fadeOut(),
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .padding(20.dp)
        ) {
            val msg = state.message.orEmpty()
            Surface(shape = RoundedCornerShape(18.dp), color = Color(0xFF1E293B), shadowElevation = 6.dp) {
                Row(
                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    KawsayLlamaMascot(mood = KawsayMood.THINKING, size = 36.dp, framing = MascotFraming.BUST)
                    Spacer(Modifier.width(10.dp))
                    Text(
                        if (msg.contains("🔒")) strings.lockedMessage else msg,
                        color = Color.White,
                        style = MaterialTheme.typography.titleSmall
                    )
                }
            }
        }
    }
}

@Composable
private fun GradeHeader(
    state: RouteUiState,
    onSelectGrade: (Int) -> Unit,
    onOpenBonusChallenge: () -> Unit
) {
    val strings = LocalStrings.current
    val total = state.nodes.size.coerceAtLeast(1)
    val done = state.gradeProgress.completed.coerceAtMost(total)
    val gradeColor = GradeColors[(state.grade - 1).coerceIn(0, 5)]
    val progress by animateFloatAsState(done / total.toFloat(), tween(700), label = "progreso")

    Surface(
        color = MaterialTheme.colorScheme.surface,
        shadowElevation = 4.dp,
        shape = RoundedCornerShape(bottomStart = 30.dp, bottomEnd = 30.dp)
    ) {
        Column(modifier = Modifier.padding(start = 16.dp, end = 16.dp, top = 10.dp, bottom = 16.dp)) {
            // Selector de grado: 6 botones de colores
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                (1..6).forEach { g ->
                    val selected = g == state.grade
                    val color = GradeColors[g - 1]
                    val complete = (state.progress[g]?.completed ?: 0) >= total
                    val size by animateDpAsState(if (selected) 50.dp else 42.dp, label = "grado")
                    Box(contentAlignment = Alignment.Center, modifier = Modifier.size(52.dp)) {
                        Box(
                            modifier = Modifier
                                .size(size)
                                .shadow(if (selected) 6.dp else 0.dp, CircleShape)
                                .clip(CircleShape)
                                .background(if (selected) color else color.copy(alpha = 0.12f))
                                .clickable { onSelectGrade(g) },
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                "$g°",
                                style = MaterialTheme.typography.titleLarge,
                                color = if (selected) Color.White else color
                            )
                        }
                        if (complete) {
                            Icon(
                                Icons.Default.Star, null, tint = Gold,
                                modifier = Modifier
                                    .size(18.dp)
                                    .align(Alignment.TopEnd)
                            )
                        }
                    }
                }
            }
            Spacer(Modifier.height(12.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(modifier = Modifier.weight(1f)) {
                    val studentLabel = state.summary.studentName.takeIf { it.isNotBlank() }?.let { " · $it" }.orEmpty()
                    Text(
                        "${strings.routeTitle(state.grade)}$studentLabel",
                        style = MaterialTheme.typography.headlineSmall,
                        color = gradeColor,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                    Text(
                        if (state.isGradeComplete) strings.routeComplete else strings.routeHint(done + 1, total),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Surface(
                        onClick = onOpenBonusChallenge,
                        shape = CircleShape,
                        color = Color(0xFFFFEDD5)
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            Icon(Icons.Default.Whatshot, null, tint = BonusFlame, modifier = Modifier.size(18.dp))
                            Text(
                                strings.newChallengeTitle,
                                style = MaterialTheme.typography.labelLarge,
                                fontWeight = FontWeight.ExtraBold,
                                color = BonusFlameDark
                            )
                        }
                    }
                    Surface(shape = CircleShape, color = Color(0xFFFEF3C7)) {
                        Row(
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(Icons.Default.Star, null, tint = Gold, modifier = Modifier.size(20.dp))
                            Spacer(Modifier.width(3.dp))
                            Text(
                                "${state.gradeProgress.totalStars}",
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.ExtraBold,
                                color = Color(0xFF92400E)
                            )
                        }
                    }
                }
            }
            Spacer(Modifier.height(10.dp))
            // Barra de avance gruesa con brillo
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(14.dp)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.surfaceVariant)
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth(progress.coerceAtLeast(0.04f))
                        .height(14.dp)
                        .clip(CircleShape)
                        .background(Brush.horizontalGradient(listOf(Color(0xFFFCD34D), Gold)))
                ) {
                    Box(
                        modifier = Modifier
                            .padding(start = 8.dp, end = 8.dp, top = 3.dp)
                            .fillMaxWidth()
                            .height(3.dp)
                            .clip(CircleShape)
                            .background(Color.White.copy(alpha = 0.45f))
                    )
                }
            }
            // Aviso visible en la ruta cuando se acerca o se está en el tramo difícil (Unidad 3 / Final).
            if (state.isApproachingHardUnit || state.isInHardSection) {
                Spacer(Modifier.height(10.dp))
                val isHardNow = state.isInHardSection
                Surface(
                    shape = RoundedCornerShape(14.dp),
                    color = if (isHardNow) Color(0xFFFEE2E2) else Color(0xFFFFEDD5)
                ) {
                    Text(
                        text = if (isHardNow) strings.hardSectionBanner else strings.hardAheadBanner,
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.Bold,
                        color = if (isHardNow) Color(0xFF991B1B) else Color(0xFF9A3412),
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 12.dp, vertical = 8.dp)
                    )
                }
            }
        }
    }
}

@Composable
private fun RoutePath(
    state: RouteUiState,
    onOpenNode: (RouteNode) -> Unit,
    onOpenBonusChallenge: () -> Unit
) {
    val strings = LocalStrings.current
    val scroll = rememberScrollState()
    val density = LocalDensity.current
    val current = state.currentIndex
    val lastIndex = state.nodes.lastIndex.coerceAtLeast(0)
    val target = current.coerceAtMost(lastIndex)

    // La llama camina por el camino hasta la parada actual. Al cambiar de grado (o al abrir la
    // pantalla) aparece directo en su parada, sin cruzar la pantalla de un lado a otro.
    val walk = remember { Animatable(target.toFloat()) }
    var shownGrade by remember { mutableIntStateOf(state.grade) }
    LaunchedEffect(state.grade, target) {
        val goal = target.toFloat()
        if (state.grade != shownGrade || abs(goal - walk.value) > 1.01f) {
            shownGrade = state.grade
            walk.snapTo(goal)
        } else if (walk.value != goal) {
            walk.animateTo(goal, tween(2000, easing = LinearEasing))
        }
    }
    val llamaPos = walk.value
    val walking = llamaPos != target.toFloat()
    // Celebra unos segundos cada vez que se supera una parada.
    var celebrating by remember { mutableStateOf(false) }
    var lastSeen by remember { mutableIntStateOf(current) }
    LaunchedEffect(current) {
        if (current > lastSeen) {
            celebrating = true
            delay(2600)
            celebrating = false
        }
        lastSeen = current
    }
    LaunchedEffect(state.grade, current) {
        val y = with(density) { (nodeY(target.toFloat()) - 200.dp).toPx() }.toInt().coerceAtLeast(0)
        scroll.animateScrollTo(y, tween(900))
    }

    // Animaciones ricas del paisaje andino: nubes, sol rotando, aves, mariposas, humo, banderines y brillo.
    val ambient = rememberInfiniteTransition(label = "paisaje")
    val drift by ambient.animateFloat(
        initialValue = 0f, targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(14000, easing = LinearEasing), RepeatMode.Reverse),
        label = "nubes"
    )
    val sway by ambient.animateFloat(
        initialValue = -1f, targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(1800, easing = FastOutSlowInEasing), RepeatMode.Reverse),
        label = "flores"
    )
    val roadFlow by ambient.animateFloat(
        initialValue = 0f, targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(1100, easing = LinearEasing)),
        label = "camino"
    )
    val flutter by ambient.animateFloat(
        initialValue = 0f, targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(3600, easing = LinearEasing)),
        label = "fauna"
    )
    // Confeti cuando se supera una parada.
    val burst = remember { Animatable(0f) }
    LaunchedEffect(celebrating) {
        if (celebrating) {
            burst.snapTo(0f)
            burst.animateTo(1f, tween(1800, easing = LinearEasing))
        }
    }

    BoxWithConstraints(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(scroll)
    ) {
        val center = maxWidth / 2
        val amp = (maxWidth / 2 - NodeSize).coerceAtMost(96.dp)
        val height = nodeY(state.nodes.size.toFloat()) + 120.dp

        fun roadX(i: Float): Dp = nodeX(i, center, amp)
        fun roadY(i: Float): Dp = nodeY(i) + NodeSize / 2 + 4.dp

        // Posición del "Nuevo Reto" fuera de la ruta: siempre en el claro libre opuesto al siguiente tramo.
        val nextIdx = (target + 1).coerceAtMost(lastIndex)
        val bonusOnLeft = roadX(nextIdx.toFloat()) >= center
        val bonusX = if (bonusOnLeft) 66.dp else (maxWidth - 66.dp)
        val bonusY = nodeY(target.toFloat()) + 76.dp

        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(height)
        ) {
            // Paisaje andino animado + camino de tierra + desvío hacia el Nuevo Reto
            Canvas(modifier = Modifier.fillMaxSize()) {
                drawScenery(state.nodes.size, drift, sway, flutter, roadFlow, current)
                // Tramo de entrada: el camino llega a la primera parada desde la izquierda
                if (state.nodes.isNotEmpty()) {
                    val a = Offset(trailStartX(roadX(0f)).toPx(), roadY(0f).toPx())
                    val b = Offset(roadX(0f).toPx(), roadY(0f).toPx())
                    val started = current > 0
                    drawLine(if (started) GoldDark else RoadEdge, a, b, strokeWidth = 32.dp.toPx(), cap = StrokeCap.Round)
                    drawLine(if (started) Gold else Road, a, b, strokeWidth = 25.dp.toPx(), cap = StrokeCap.Round)
                }
                for (i in 0 until state.nodes.lastIndex) {
                    val a = Offset(roadX(i.toFloat()).toPx(), roadY(i.toFloat()).toPx())
                    val b = Offset(roadX(i + 1f).toPx(), roadY(i + 1f).toPx())
                    val done = i < current
                    drawLine(if (done) GoldDark else RoadEdge, a, b, strokeWidth = 32.dp.toPx(), cap = StrokeCap.Round)
                    drawLine(if (done) Gold else Road, a, b, strokeWidth = 25.dp.toPx(), cap = StrokeCap.Round)
                    drawLine(
                        color = Color.White.copy(alpha = if (done) 0.7f else 0.9f),
                        start = a, end = b,
                        strokeWidth = 4.dp.toPx(),
                        cap = StrokeCap.Round,
                        pathEffect = PathEffect.dashPathEffect(
                            floatArrayOf(10.dp.toPx(), 14.dp.toPx()),
                            phase = if (done) -roadFlow * 24.dp.toPx() else 0f
                        )
                    )
                    // Destellos dorados flotando en tramos ya superados
                    if (done) {
                        val sp = (roadFlow + i * 0.37f) % 1f
                        val sx = a.x + (b.x - a.x) * sp
                        val sy = a.y + (b.y - a.y) * sp - 12.dp.toPx() * sin(sp * PI.toFloat())
                        drawCircle(Color(0xFFFEF08A).copy(alpha = 1f - abs(sp - 0.5f) * 1.8f), 4.dp.toPx(), Offset(sx, sy))
                    }
                }
                // Sendero lateral brillante que sale FUERA de la ruta hacia el "Nuevo Reto"
                if (state.nodes.isNotEmpty()) {
                    val origin = Offset(roadX(target.toFloat()).toPx(), roadY(target.toFloat()).toPx())
                    val dest = Offset(bonusX.toPx(), (bonusY + 34.dp).toPx())
                    drawLine(
                        color = BonusFlame.copy(alpha = 0.28f),
                        start = origin,
                        end = dest,
                        strokeWidth = 14.dp.toPx(),
                        cap = StrokeCap.Round
                    )
                    drawLine(
                        color = BonusFlame,
                        start = origin,
                        end = dest,
                        strokeWidth = 4.5.dp.toPx(),
                        cap = StrokeCap.Round,
                        pathEffect = PathEffect.dashPathEffect(
                            floatArrayOf(10.dp.toPx(), 10.dp.toPx()),
                            phase = -roadFlow * 20.dp.toPx()
                        )
                    )
                }
            }

            // Carteles por curso de primaria (Tramo 1 Matemática → Tramo 2 Ciencia → Tramo 3 Comunicación → Tramo 4 Personal Social → Final)
            state.nodes.filter { it.index % STOPS_PER_TRAMO == 0 }.forEach { first ->
                val tramoIndex = first.index / STOPS_PER_TRAMO
                val isFinal = first.type == NodeType.FINAL
                val unlocked = first.index <= current
                val bannerColor = when {
                    !unlocked -> LockedDark
                    isFinal -> Gold
                    else -> AreaStyle.color(first.area)
                }
                UnitBanner(
                    title = if (isFinal) strings.finalChallenge else strings.tramoTitle(tramoIndex + 1, first.area),
                    subtitle = if (isFinal) "🏆 ${StudyRoute.AREA_ORDER.joinToString(" · ")}" else strings.tramoSubtitle(state.grade),
                    color = bannerColor,
                    locked = !unlocked,
                    icon = if (isFinal) Icons.Default.EmojiEvents else AreaStyle.icon(first.area),
                    modifier = Modifier
                        .padding(horizontal = 20.dp)
                        .offset(y = nodeY(first.index.toFloat()) - BannerSpace + 10.dp)
                )
            }

            state.nodes.forEach { node ->
                val i = node.index.toFloat()
                val status = when {
                    node.index < current -> NodeStatus.DONE
                    node.index == current -> NodeStatus.CURRENT
                    else -> NodeStatus.LOCKED
                }
                val nodeSize = if (node.type == NodeType.FINAL) FinalSize else NodeSize
                RouteNodeView(
                    node = node,
                    status = status,
                    stars = state.gradeProgress.stars[node.index] ?: 0,
                    size = nodeSize,
                    onClick = { onOpenNode(node) },
                    modifier = Modifier.offset(
                        x = roadX(i) - 55.dp,
                        y = nodeY(i) - (nodeSize - NodeSize) / 2
                    )
                )
            }

            // Isla lateral FUERA de la ruta: "Nuevo Reto" (siempre más difícil que donde llegó el estudiante)
            if (state.nodes.isNotEmpty()) {
                val bonus = state.bonusChallengeNode
                BonusChallengeNodeView(
                    title = strings.newChallengeTitle,
                    subtitle = if (bonus.sourceGrade > state.grade) "${strings.newChallengeSubtitle} (${bonus.sourceGrade}°)"
                    else "${strings.newChallengeSubtitle} · ${strings.difficulty(bonus.difficultyTier)}",
                    onClick = onOpenBonusChallenge,
                    modifier = Modifier.offset(
                        x = bonusX - 58.dp,
                        y = bonusY
                    )
                )
            }

            if (state.nodes.isNotEmpty()) {
                // Cartel «¡Empieza!» al lado de la parada actual, hacia el centro de la pantalla.
                if (!state.isGradeComplete) {
                    // El cartel va al lado contrario de donde llega el camino (y la llama).
                    val toLeft = roadX(target.toFloat()) > center
                    val bubbleBox = 150.dp
                    Box(
                        contentAlignment = if (toLeft) Alignment.CenterEnd else Alignment.CenterStart,
                        modifier = Modifier
                            .offset(
                                x = if (toLeft) roadX(target.toFloat()) - NodeSize / 2 - 10.dp - bubbleBox
                                else roadX(target.toFloat()) + NodeSize / 2 + 10.dp,
                                y = nodeY(target.toFloat()) + 18.dp
                            )
                            .width(bubbleBox)
                    ) {
                        StartBubble(
                            text = strings.start,
                            color = if (state.nodes[target].type == NodeType.FINAL) GoldDark else AreaStyle.color(state.nodes[target].area),
                            pointsLeft = !toLeft,
                            visible = !walking,
                            key = state.grade * 100 + target
                        )
                    }
                }

                // Kawsay camina SOBRE el camino, justo antes de la parada actual.
                val llamaSize = 78.dp
                val anchor = llamaPoint(llamaPos, ::roadX, ::roadY)
                // Mira hacia donde camina (el dibujo mira a la izquierda; se voltea para ir a la derecha).
                val facingRight = llamaFacingRight(llamaPos, ::roadX, ::roadY)
                // Saltitos al caminar, al ritmo de sus pasos.
                val hop = if (walking) 9.dp * abs(sin(llamaPos * PI.toFloat() * 7f)) else 0.dp
                if (burst.value in 0.001f..0.999f) {
                    Confetti(
                        progress = burst.value,
                        modifier = Modifier
                            .offset(x = anchor.first - 90.dp, y = anchor.second - 130.dp)
                            .size(180.dp)
                    )
                }
                KawsayLlamaMascot(
                    mood = when {
                        celebrating || state.isGradeComplete -> KawsayMood.CELEBRATING
                        walking -> KawsayMood.TALKING
                        else -> KawsayMood.IDLE
                    },
                    size = llamaSize,
                    framing = MascotFraming.FREE,
                    modifier = Modifier
                        .offset(
                            x = anchor.first - llamaSize / 2,
                            y = anchor.second - llamaSize * 0.9f - hop
                        )
                        .graphicsLayer { scaleX = if (facingRight) -1f else 1f }
                )
            }
        }
    }
}

/** Inicio del tramo de entrada a la primera parada (pegado al borde izquierdo). */
private fun trailStartX(firstX: Dp): Dp = (firstX - 170.dp).coerceAtLeast(10.dp)

/**
 * Dónde descansa la llama en la parada [n]: sobre el camino que llega a esa parada, al 70 % del
 * tramo (sin tapar la parada ni las estrellas de la anterior). En la primera parada, sobre el
 * tramo de entrada, a su izquierda.
 */
private fun llamaRest(n: Int, roadX: (Float) -> Dp, roadY: (Float) -> Dp): Pair<Dp, Dp> =
    if (n <= 0) Pair(roadX(0f) - 88.dp, roadY(0f) + 8.dp)
    else {
        val f = 0.7f
        val x = roadX(n - 1f) + (roadX(n.toFloat()) - roadX(n - 1f)) * f
        val y = roadY(n - 1f) + (roadY(n.toFloat()) - roadY(n - 1f)) * f - NodeSize / 2 * 0.2f
        Pair(x, y)
    }

/**
 * Punto del camino para la posición [pos] (puede ser fraccionaria mientras camina). Entre la
 * parada k y la k+1 la llama sigue el camino: primero hasta la parada k y luego por el tramo
 * hacia la siguiente, así nunca corta en diagonal ni salta de un lado a otro.
 */
private fun llamaPoint(pos: Float, roadX: (Float) -> Dp, roadY: (Float) -> Dp): Pair<Dp, Dp> {
    val k = floor(pos).toInt()
    val t = pos - k
    val a = llamaRest(k, roadX, roadY)
    if (t <= 0.0001f) return a
    val mid = Pair(roadX(k.toFloat()), roadY(k.toFloat()))
    val b = llamaRest(k + 1, roadX, roadY)
    val l1 = hypot((mid.first - a.first).value, (mid.second - a.second).value)
    val l2 = hypot((b.first - mid.first).value, (b.second - mid.second).value)
    val d = t * (l1 + l2)
    return if (d <= l1 || l2 == 0f) {
        val u = if (l1 == 0f) 1f else d / l1
        Pair(a.first + (mid.first - a.first) * u, a.second + (mid.second - a.second) * u)
    } else {
        val u = (d - l1) / l2
        Pair(mid.first + (b.first - mid.first) * u, mid.second + (b.second - mid.second) * u)
    }
}

/** Hacia dónde mira la llama: hacia donde avanza (o, quieta, hacia su parada). */
private fun llamaFacingRight(pos: Float, roadX: (Float) -> Dp, roadY: (Float) -> Dp): Boolean {
    val k = floor(pos).toInt()
    if (pos - k <= 0.0001f) {
        return if (k <= 0) true else roadX(k.toFloat()) >= roadX(k - 1f)
    }
    val now = llamaPoint(pos, roadX, roadY).first
    val next = llamaPoint((pos + 0.02f).coerceAtMost(k + 1f), roadX, roadY).first
    return next >= now
}

@Composable
private fun Confetti(progress: Float, modifier: Modifier = Modifier) {
    val colors = listOf(Gold, Color(0xFFF472B6), Color(0xFF22C55E), Color(0xFF3B82F6), Color(0xFFA78BFA), Color(0xFFEF4444))
    Canvas(modifier = modifier) {
        val c = Offset(size.width / 2, size.height / 2)
        val u = 1.dp.toPx()
        for (i in 0 until 18) {
            val angle = i * (2 * PI / 18) + (i % 3) * 0.3
            val dist = (40 + (i % 4) * 12) * u * progress
            val fall = 60 * u * progress * progress
            val x = c.x + (cos(angle) * dist).toFloat()
            val y = c.y + (sin(angle) * dist).toFloat() + fall
            rotate(degrees = progress * 540f + i * 20f, pivot = Offset(x, y)) {
                drawRect(
                    color = colors[i % colors.size].copy(alpha = 1f - progress),
                    topLeft = Offset(x - 4 * u, y - 2 * u),
                    size = Size(8 * u, 4 * u)
                )
            }
        }
    }
}

/** Paisaje andino animado: sol Inti, cordillera, casitas wasi con humo, lagunas, mariposas, aves, árboles y banderines. */
private fun DrawScope.drawScenery(
    nodes: Int,
    drift: Float,
    sway: Float,
    flutter: Float,
    roadFlow: Float,
    current: Int
) {
    val u = 1.dp.toPx()
    val w = size.width

    // 1. Sol Inti radiante girando suavemente en la parte superior derecha
    val sunCenter = Offset(w - 58 * u, 56 * u)
    drawCircle(Color(0xFFFEF08A).copy(alpha = 0.35f), 42 * u, sunCenter)
    drawCircle(Color(0xFFFDE047).copy(alpha = 0.45f), 30 * u, sunCenter)
    rotate(degrees = drift * 360f, pivot = sunCenter) {
        for (r in 0 until 8) {
            val angle = (r * 45.0) * PI / 180.0
            val p1 = Offset(sunCenter.x + (24 * u * cos(angle)).toFloat(), sunCenter.y + (24 * u * sin(angle)).toFloat())
            val p2 = Offset(sunCenter.x + (34 * u * cos(angle)).toFloat(), sunCenter.y + (34 * u * sin(angle)).toFloat())
            drawLine(Color(0xFFF59E0B), p1, p2, strokeWidth = 3.5f * u, cap = StrokeCap.Round)
        }
    }
    drawCircle(Color(0xFFFBBF24), 19 * u, sunCenter)
    drawCircle(Color(0xFFFEF9C3), 12 * u, Offset(sunCenter.x - 3 * u, sunCenter.y - 3 * u))

    for (k in 0..nodes) {
        val y = nodeY(k.toFloat()).toPx()
        val left = k % 2 == 0

        // 2. Cerros andinos con doble capa y nieve en la cima (alternados a ambos lados para llenar el paisaje)
        if (k % 2 == 0) {
            val onLeft = (k / 2) % 2 == 0
            val baseX = if (onLeft) 0f else w
            val dir = if (onLeft) 1 else -1
            // Cerro lejano suave
            val farPeak = Offset(baseX + dir * 78 * u, y + 6 * u)
            val farHill = androidx.compose.ui.graphics.Path().apply {
                moveTo(baseX, y + 118 * u)
                lineTo(farPeak.x, farPeak.y)
                lineTo(baseX + dir * 136 * u, y + 118 * u)
                close()
            }
            drawPath(farHill, Color(0xFF99F6E4).copy(alpha = 0.55f))
            // Cerro principal con cumbre nevada
            val peak = Offset(baseX + dir * 48 * u, y + 18 * u)
            val hill = androidx.compose.ui.graphics.Path().apply {
                moveTo(baseX, y + 116 * u)
                lineTo(peak.x, peak.y)
                lineTo(baseX + dir * 108 * u, y + 116 * u)
                close()
            }
            drawPath(hill, Color(0xFF6EE7B7))
            val snow = androidx.compose.ui.graphics.Path().apply {
                moveTo(peak.x - 14 * u, peak.y + 22 * u)
                lineTo(peak.x, peak.y)
                lineTo(peak.x + 14 * u, peak.y + 22 * u)
                lineTo(peak.x + 5 * u, peak.y + 16 * u)
                lineTo(peak.x - 5 * u, peak.y + 20 * u)
                close()
            }
            drawPath(snow, Color.White)
            drawOval(Color(0xFF86EFAC), Offset(baseX - 48 * u, y + 96 * u), Size(144 * u, 38 * u))
        }

        // 3. Nubes suaves desplazándose
        if (k % 2 == 1) {
            val base = if (left) w * 0.16f else w * 0.80f
            val cx = base + (drift - 0.5f) * 44 * u * (if (left) 1 else -1)
            drawOval(Color.White.copy(alpha = 0.92f), Offset(cx - 34 * u, y + 12 * u), Size(68 * u, 20 * u))
            drawOval(Color.White.copy(alpha = 0.92f), Offset(cx - 18 * u, y + 2 * u), Size(36 * u, 26 * u))
            drawOval(Color.White.copy(alpha = 0.92f), Offset(cx + 4 * u, y + 6 * u), Size(26 * u, 20 * u))
        }

        // 4. Escenas temáticas por tramo para que la ruta tenga vida propia
        // 4a. Casita andina (Wasi) con humo animado en Tramo 1 (Matemática) y Tramo 3 (Comunicación)
        if (k == 1 || k == 7) {
            val hx = if (k == 1) w - 62 * u else 30 * u
            val hy = y + 34 * u
            // Humito subiendo de la chimenea
            for (p in 0..2) {
                val t = (roadFlow + p * 0.33f) % 1f
                val sx = hx + 28 * u + sin(t * 6f) * 4 * u
                val sy = hy - 14 * u - t * 24 * u
                drawCircle(Color.White.copy(alpha = (1f - t) * 0.7f), (3.5f + t * 4f) * u, Offset(sx, sy))
            }
            // Paredes de adobe y techo de tejas
            drawRect(Color(0xFFFEF3C7), Offset(hx, hy), Size(36 * u, 26 * u))
            drawRect(Color(0xFFB45309), Offset(hx + 24 * u, hy - 12 * u), Size(7 * u, 14 * u))
            val roof = androidx.compose.ui.graphics.Path().apply {
                moveTo(hx - 6 * u, hy + 2 * u)
                lineTo(hx + 18 * u, hy - 16 * u)
                lineTo(hx + 42 * u, hy + 2 * u)
                close()
            }
            drawPath(roof, Color(0xFFDC2626))
            drawRect(Color(0xFF92400E), Offset(hx + 6 * u, hy + 10 * u), Size(10 * u, 16 * u))
            drawRect(Color(0xFF38BDF8), Offset(hx + 21 * u, hy + 9 * u), Size(9 * u, 9 * u))
        }

        // 4b. Laguna andina brillante con ondas animadas en Tramo 2 (Ciencia)
        if (k == 4) {
            val lx = 14 * u
            val ly = y + 48 * u
            drawOval(Color(0xFF38BDF8).copy(alpha = 0.55f), Offset(lx, ly), Size(86 * u, 30 * u))
            drawOval(Color(0xFF0EA5E9).copy(alpha = 0.45f), Offset(lx + 10 * u, ly + 5 * u), Size(64 * u, 18 * u))
            val waveShift = (roadFlow - 0.5f) * 14 * u
            drawLine(
                Color.White.copy(alpha = 0.8f),
                Offset(lx + 20 * u + waveShift, ly + 12 * u),
                Offset(lx + 42 * u + waveShift, ly + 12 * u),
                strokeWidth = 2.5f * u,
                cap = StrokeCap.Round
            )
            drawLine(
                Color.White.copy(alpha = 0.65f),
                Offset(lx + 36 * u - waveShift, ly + 19 * u),
                Offset(lx + 58 * u - waveShift, ly + 19 * u),
                strokeWidth = 2 * u,
                cap = StrokeCap.Round
            )
        }

        // 4c. Banderines festivos ondeando cerca de Tramo 4 (Personal Social) y el Final
        if (k == 10 || k == nodes - 1) {
            val bx = if (k == 10) w - 84 * u else 18 * u
            val by = y + 26 * u
            drawLine(Color(0xFF78350F), Offset(bx, by + 34 * u), Offset(bx, by), strokeWidth = 2.5f * u)
            drawLine(Color(0xFF78350F), Offset(bx + 64 * u, by + 34 * u), Offset(bx + 64 * u, by), strokeWidth = 2.5f * u)
            val dip = sway * 4 * u
            val flagColors = listOf(Color(0xFFDC2626), Color.White, Color(0xFFDC2626), Color(0xFFF59E0B))
            for (f in 0 until 4) {
                val fx = bx + 6 * u + f * 14 * u
                val fy = by + 4 * u + sin((f + 1) * 0.8f) * 5 * u + dip * 0.4f
                val tri = androidx.compose.ui.graphics.Path().apply {
                    moveTo(fx, fy)
                    lineTo(fx + 11 * u, fy + 1 * u)
                    lineTo(fx + 5.5f * u + sway * 2 * u, fy + 13 * u)
                    close()
                }
                drawPath(tri, flagColors[f % flagColors.size])
            }
        }

        // 5. Arbolitos andinos (queñua / pino) que se mecen suavemente
        if (k % 2 == 1) {
            val tx = if (left) w - 34 * u else 34 * u
            val ty = y + 66 * u
            drawRect(Color(0xFF92400E), Offset(tx - 3 * u, ty + 14 * u), Size(6 * u, 14 * u))
            val crown = androidx.compose.ui.graphics.Path().apply {
                moveTo(tx + sway * 2.5f * u, ty - 14 * u)
                lineTo(tx - 16 * u, ty + 16 * u)
                lineTo(tx + 16 * u, ty + 16 * u)
                close()
            }
            drawPath(crown, Color(0xFF15803D))
            val topCrown = androidx.compose.ui.graphics.Path().apply {
                moveTo(tx + sway * 3.5f * u, ty - 24 * u)
                lineTo(tx - 12 * u, ty + 2 * u)
                lineTo(tx + 12 * u, ty + 2 * u)
                close()
            }
            drawPath(topCrown, Color(0xFF22C55E))
        }

        // 6. Florcitas andinas que se mecen
        if (k % 2 == 0 && k > 0) {
            val fx = if (left) w * 0.86f else w * 0.14f
            val fy = y + 72 * u
            listOf(Color(0xFFF472B6), Color(0xFFFBBF24), Color(0xFFA78BFA)).forEachIndexed { j, c ->
                val ox = fx + (j - 1) * 14 * u
                val oy = fy + (j % 2) * 6 * u
                val tip = Offset(ox + sway * 3 * u, oy)
                drawLine(Color(0xFF16A34A), Offset(ox, oy + 16 * u), tip, strokeWidth = 2 * u)
                drawCircle(c, 5 * u, tip)
                drawCircle(Color.White, 2 * u, tip)
            }
        }

        // 7. Aves andinas planeando suavemente por el cielo
        if (k % 4 == 1) {
            val birdX = ((drift + k * 0.23f) % 1f) * (w - 40 * u) + 20 * u
            val birdY = y + 8 * u + sin(flutter * 2 * PI).toFloat() * 6 * u
            val wing = sin(flutter * 4 * PI).toFloat() * 5 * u
            drawLine(Color(0xFF334155), Offset(birdX - 9 * u, birdY + wing), Offset(birdX, birdY), strokeWidth = 2.2f * u, cap = StrokeCap.Round)
            drawLine(Color(0xFF334155), Offset(birdX, birdY), Offset(birdX + 9 * u, birdY + wing), strokeWidth = 2.2f * u, cap = StrokeCap.Round)
        }

        // 8. Mariposas de colores revoloteando cerca de las paradas
        if (k % 3 == 2) {
            val angle = flutter * 2 * PI + k
            val mx = (if (left) w * 0.22f else w * 0.78f) + (cos(angle) * 16 * u).toFloat()
            val my = y + 48 * u + (sin(angle * 2) * 10 * u).toFloat()
            val flap = 3.5f + abs(sin(flutter * 8 * PI)).toFloat() * 3f
            val wingColor = if (k % 2 == 0) Color(0xFFF97316) else Color(0xFFA855F7)
            drawOval(wingColor, Offset(mx - flap * u, my - 4 * u), Size(flap * u, 8 * u))
            drawOval(wingColor, Offset(mx, my - 4 * u), Size(flap * u, 8 * u))
        }

        // 9. Estrellitas flotantes sutiles cerca de la parada actual
        if (k == current) {
            val sparkleY = y + 20 * u - roadFlow * 18 * u
            val sparkleX = (if (left) w * 0.84f else w * 0.16f)
            drawCircle(Color(0xFFFACC15).copy(alpha = 0.8f * (1f - roadFlow)), 4 * u, Offset(sparkleX, sparkleY))
        }
    }
}

@Composable
private fun StartBubble(
    text: String,
    color: Color,
    pointsLeft: Boolean,
    visible: Boolean,
    key: Int,
    modifier: Modifier = Modifier
) {
    // Aparece con un saltito cuando la llama llega a la parada.
    val pop = remember(key) { Animatable(0f) }
    LaunchedEffect(key, visible) {
        if (visible) pop.animateTo(1f, spring(dampingRatio = 0.45f, stiffness = 260f))
    }
    val bounce = rememberInfiniteTransition(label = "cartel")
    val dx by bounce.animateFloat(
        initialValue = 0f, targetValue = 6f,
        animationSpec = infiniteRepeatable(tween(600, easing = FastOutSlowInEasing), RepeatMode.Reverse),
        label = "vaiven"
    )
    Surface(
        shape = RoundedCornerShape(14.dp),
        color = Color.White,
        shadowElevation = 5.dp,
        modifier = modifier
            .widthIn(min = 96.dp)
            .scale(pop.value)
            .offset(x = (if (pointsLeft) -dx else dx).dp)
    ) {
        Text(
            text,
            style = MaterialTheme.typography.labelLarge,
            color = color,
            fontWeight = FontWeight.Black,
            maxLines = 1,
            softWrap = false,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(horizontal = 6.dp, vertical = 8.dp)
        )
    }
}

@Composable
private fun UnitBanner(
    title: String,
    subtitle: String,
    color: Color,
    locked: Boolean,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        color = color,
        shadowElevation = 3.dp
    ) {
        Row(
            modifier = Modifier
                .background(Brush.horizontalGradient(listOf(Color.White.copy(alpha = 0.22f), Color.Transparent)))
                .padding(horizontal = 16.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(40.dp)
                    .clip(CircleShape)
                    .background(Color.White.copy(alpha = 0.22f)),
                contentAlignment = Alignment.Center
            ) {
                Icon(icon, contentDescription = null, tint = Color.White, modifier = Modifier.size(24.dp))
            }
            Column(modifier = Modifier.weight(1f)) {
                Text(title, style = MaterialTheme.typography.titleLarge, color = Color.White)
                Text(
                    subtitle,
                    style = MaterialTheme.typography.labelMedium,
                    color = Color.White.copy(alpha = 0.92f),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
            if (locked) {
                Icon(Icons.Default.Lock, contentDescription = null, tint = Color.White.copy(alpha = 0.9f))
            }
        }
    }
}

/** Isla lateral FUERA de la ruta principal: "Nuevo Reto" con animación pulsante de fuego. */
@Composable
private fun BonusChallengeNodeView(
    title: String,
    subtitle: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val pulse = rememberInfiniteTransition(label = "reto_extra")
    val ring by pulse.animateFloat(
        initialValue = 0.96f,
        targetValue = 1.24f,
        animationSpec = infiniteRepeatable(tween(950, easing = FastOutSlowInEasing), RepeatMode.Reverse),
        label = "aura_reto"
    )
    val floatY by pulse.animateFloat(
        initialValue = -3f,
        targetValue = 3f,
        animationSpec = infiniteRepeatable(tween(1100, easing = FastOutSlowInEasing), RepeatMode.Reverse),
        label = "flote_reto"
    )
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val press by animateDpAsState(if (pressed) 5.dp else 0.dp, tween(90), label = "presion_reto")
    val nodeSize = 66.dp

    Column(
        modifier = modifier
            .width(116.dp)
            .offset(y = floatY.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Box(
            contentAlignment = Alignment.TopCenter,
            modifier = Modifier.size(width = nodeSize + 12.dp, height = nodeSize + 10.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(nodeSize)
                    .scale(ring)
                    .border(4.dp, BonusFlame.copy(alpha = 0.42f), CircleShape)
            )
            Box(
                modifier = Modifier
                    .size(nodeSize)
                    .offset(y = 6.dp)
                    .clip(CircleShape)
                    .background(BonusFlameDark)
            )
            Box(
                modifier = Modifier
                    .offset(y = press)
                    .size(nodeSize)
                    .clip(CircleShape)
                    .background(
                        Brush.verticalGradient(listOf(Color(0xFFF97316), Color(0xFFDC2626), Color(0xFF7C3AED)))
                    )
                    .border(3.5.dp, Color.White.copy(alpha = 0.85f), CircleShape)
                    .clickable(interactionSource = interaction, indication = null, onClick = onClick),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = Icons.Default.Whatshot,
                    contentDescription = title,
                    tint = Color(0xFFFEF08A),
                    modifier = Modifier.size(34.dp)
                )
            }
        }
        Spacer(Modifier.height(4.dp))
        Surface(
            shape = RoundedCornerShape(12.dp),
            color = Color(0xFFFFEDD5),
            shadowElevation = 3.dp
        ) {
            Column(
                modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = "⚡ $title",
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.Black,
                    color = BonusFlameDark,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.labelSmall,
                    color = Color(0xFFC2410C),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }
    }
}

private enum class NodeStatus { DONE, CURRENT, LOCKED }

@Composable
private fun RouteNodeView(
    node: RouteNode,
    status: NodeStatus,
    stars: Int,
    size: Dp,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val isFinal = node.type == NodeType.FINAL
    val base = if (status == NodeStatus.LOCKED) Locked else if (isFinal) Gold else AreaStyle.color(node.area)
    val shade = if (status == NodeStatus.LOCKED) LockedDark else base.copy(red = base.red * 0.68f, green = base.green * 0.68f, blue = base.blue * 0.68f)
    val pulse = rememberInfiniteTransition(label = "pulso")
    val ring by pulse.animateFloat(
        initialValue = 1f, targetValue = 1.22f,
        animationSpec = infiniteRepeatable(tween(900), RepeatMode.Reverse), label = "anillo"
    )
    val wobble by pulse.animateFloat(
        initialValue = -7f, targetValue = 7f,
        animationSpec = infiniteRepeatable(tween(700, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "icono"
    )
    // Botón 3D: al presionarlo se hunde.
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val press by animateDpAsState(if (pressed) 6.dp else 0.dp, tween(90), label = "presion")
    // Las estrellas aparecen con un pequeño salto.
    val starScale by animateFloatAsState(
        if (status == NodeStatus.DONE) 1f else 0f,
        spring(dampingRatio = 0.4f, stiffness = 300f), label = "estrellas"
    )

    // Ancho fijo de 110dp para que el título quepa debajo del botón
    Column(modifier = modifier.width(110.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(contentAlignment = Alignment.TopCenter, modifier = Modifier.size(width = size + 8.dp, height = size + 10.dp)) {
            if (status == NodeStatus.CURRENT) {
                Box(
                    modifier = Modifier
                        .size(size)
                        .scale(ring)
                        .border(5.dp, base.copy(alpha = 0.35f), CircleShape)
                )
            }
            // Sombra inferior que da efecto de botón 3D
            Box(
                modifier = Modifier
                    .size(size)
                    .offset(y = 7.dp)
                    .clip(CircleShape)
                    .background(shade)
            )
            Box(
                modifier = Modifier
                    .offset(y = press)
                    .size(size)
                    .clip(CircleShape)
                    .background(Brush.verticalGradient(listOf(base.copy(alpha = 0.82f), base)))
                    .border(4.dp, Color.White.copy(alpha = 0.35f), CircleShape)
                    .clickable(interactionSource = interaction, indication = null, onClick = onClick),
                contentAlignment = Alignment.Center
            ) {
                // Brillo superior
                Box(
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .padding(top = 10.dp)
                        .size(width = size * 0.45f, height = 8.dp)
                        .clip(CircleShape)
                        .background(Color.White.copy(alpha = 0.35f))
                )
                Icon(
                    imageVector = when {
                        status == NodeStatus.LOCKED -> Icons.Default.Lock
                        status == NodeStatus.DONE && !isFinal -> Icons.Default.Check
                        isFinal -> Icons.Default.EmojiEvents
                        else -> AreaStyle.icon(node.area)
                    },
                    contentDescription = node.title,
                    tint = Color.White,
                    modifier = Modifier
                        .size(size * 0.46f)
                        .rotate(if (status == NodeStatus.CURRENT) wobble else 0f)
                )
            }
        }
        Spacer(Modifier.height(4.dp))
        if (status == NodeStatus.DONE) {
            // Fondo blanco para que las estrellas doradas se vean sobre el camino dorado.
            Surface(
                shape = CircleShape,
                color = Color.White.copy(alpha = 0.92f),
                modifier = Modifier.scale(starScale)
            ) {
                Row(modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp)) {
                    repeat(3) { s ->
                        Icon(
                            Icons.Default.Star, null,
                            tint = if (s < stars) Gold else Locked,
                            modifier = Modifier.size(if (s == 1) 22.dp else 18.dp)
                        )
                    }
                }
            }
        } else {
            Surface(
                shape = CircleShape,
                color = if (status == NodeStatus.LOCKED) Color.White.copy(alpha = 0.75f) else base.copy(alpha = 0.15f)
            ) {
                Text(
                    node.title,
                    style = MaterialTheme.typography.labelMedium,
                    color = if (status == NodeStatus.LOCKED) LockedDark else shade,
                    textAlign = TextAlign.Center,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp)
                )
            }
        }
    }
}
