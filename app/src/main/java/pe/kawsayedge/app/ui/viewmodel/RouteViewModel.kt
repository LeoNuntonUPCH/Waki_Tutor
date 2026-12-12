package pe.kawsayedge.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import pe.kawsayedge.app.data.learning.GradeProgress
import pe.kawsayedge.app.data.learning.LearningContentRepository
import pe.kawsayedge.app.data.learning.RouteProgressStore
import pe.kawsayedge.app.data.learning.StudentProgressSummary
import pe.kawsayedge.app.domain.route.CurriculumBank
import pe.kawsayedge.app.domain.route.NodeType
import pe.kawsayedge.app.domain.route.RouteNode
import pe.kawsayedge.app.domain.route.RouteQuestion
import pe.kawsayedge.app.domain.route.StudyRoute
import javax.inject.Inject

data class LessonState(
    val node: RouteNode,
    val questions: List<RouteQuestion>,
    val current: Int = 0,
    val selected: Int? = null,
    val revealed: Boolean = false,
    val results: List<Boolean?> = List(questions.size) { null },
    val finished: Boolean = false
) {
    val question: RouteQuestion? get() = questions.getOrNull(current)
    val correctCount: Int get() = results.count { it == true }
    val passed: Boolean get() = StudyRoute.passed(node, correctCount, questions.size)
    val stars: Int get() = StudyRoute.stars(node, correctCount, questions.size)
    val required: Int get() = StudyRoute.requiredCorrect(node, questions.size)
}

data class RouteUiState(
    val isLoading: Boolean = true,
    val grade: Int = 1,
    val nodes: List<RouteNode> = emptyList(),
    val progress: Map<Int, GradeProgress> = emptyMap(),
    val summary: StudentProgressSummary = StudentProgressSummary(),
    val lesson: LessonState? = null,
    val message: String? = null
) {
    val gradeProgress: GradeProgress get() = progress[grade] ?: GradeProgress()
    val currentIndex: Int get() = gradeProgress.completed.coerceAtMost(nodes.size)
    val isGradeComplete: Boolean get() = nodes.isNotEmpty() && gradeProgress.completed >= nodes.size
    val currentNode: RouteNode? get() = nodes.getOrNull(currentIndex)
    /** Nodo lateral "Nuevo Reto" fuera de la ruta, siempre más difícil respecto a donde llegó. */
    val bonusChallengeNode: RouteNode get() = StudyRoute.bonusChallengeNode(grade, currentIndex)
    /** True cuando el estudiante está en la parada II (Media), justo antes de la parada III (Difícil) del curso. */
    val isApproachingHardUnit: Boolean
        get() = !isGradeComplete && currentNode?.difficultyTier == 2
    /** True cuando el estudiante está en una parada III (Difícil) o en el Desafío Final. */
    val isInHardSection: Boolean
        get() = !isGradeComplete && (currentNode?.difficultyTier ?: 0) >= StudyRoute.HARD
}

/**
 * Ruta de estudio por grados (1° a 6°). Solo se desbloquea la siguiente parada
 * cuando el estudiante aprueba la actual.
 */
@HiltViewModel
class RouteViewModel @Inject constructor(
    private val content: LearningContentRepository,
    private val progressStore: RouteProgressStore
) : ViewModel() {

    private val _state = MutableStateFlow(RouteUiState())
    val state: StateFlow<RouteUiState> = _state.asStateFlow()

    private var bank: CurriculumBank? = null
    private var bankFailed = false

    init {
        // Si el estudiante ya eligió un grado, retoma ese; si no, empieza en 1° hasta conocer su escuela.
        val g = progressStore.lastGrade ?: 1
        _state.update { it.copy(grade = g, nodes = StudyRoute.nodesFor(g)) }
        viewModelScope.launch {
            progressStore.progress.collect { p -> _state.update { it.copy(progress = p) } }
        }
        viewModelScope.launch {
            progressStore.summary.collect { s -> _state.update { it.copy(summary = s) } }
        }
        viewModelScope.launch {
            bank = runCatching { content.curriculum() }.getOrNull()
            bankFailed = bank == null
            _state.update { it.copy(isLoading = false) }
        }
    }

    /**
     * Ajusta el grado al de la escuela seleccionada, salvo que el estudiante ya haya
     * elegido uno a mano. Se puede llamar cada vez que cambia la escuela.
     */
    fun ensureGrade(schoolLevel: String?) {
        if (progressStore.lastGrade != null) return
        val g = StudyRoute.gradeFromLevel(schoolLevel)
        if (g == _state.value.grade && _state.value.nodes.isNotEmpty()) return
        _state.update { it.copy(grade = g, nodes = StudyRoute.nodesFor(g), lesson = null) }
    }

    /** El estudiante eligió un grado: se recuerda para la próxima vez. */
    fun selectGrade(grade: Int) {
        val g = grade.coerceIn(1, 6)
        progressStore.lastGrade = g
        _state.update { it.copy(grade = g, nodes = StudyRoute.nodesFor(g), lesson = null) }
    }

    fun openNode(node: RouteNode) {
        val s = _state.value
        if (node.index > s.currentIndex) {
            _state.update { it.copy(message = "Primero supera la parada anterior 🔒") }
            return
        }
        val b = bank
        if (b == null) {
            val msg = if (bankFailed) "No pude abrir las preguntas de esta parada. Intenta otra vez más tarde."
            else "Estoy preparando tus preguntas… toca de nuevo en un momento."
            _state.update { it.copy(message = msg) }
            return
        }
        val questions = StudyRoute.questionsFor(node, b, seed = System.nanoTime())
        if (questions.isEmpty()) {
            _state.update { it.copy(message = "Esta parada todavía no tiene preguntas. ¡Prueba con otra!") }
            return
        }
        _state.update { it.copy(lesson = LessonState(node, questions), message = null) }
    }

    /** Abre el "Nuevo Reto" fuera de la ruta (más difícil respecto a la parada actual). */
    fun openBonusChallenge() {
        val b = bank
        if (b == null) {
            val msg = if (bankFailed) "No pude abrir el Nuevo Reto. Intenta otra vez más tarde."
            else "Estoy preparando tu Nuevo Reto… toca de nuevo en un momento."
            _state.update { it.copy(message = msg) }
            return
        }
        val bonusNode = _state.value.bonusChallengeNode
        val questions = StudyRoute.questionsFor(bonusNode, b, seed = System.nanoTime())
        if (questions.isEmpty()) {
            _state.update { it.copy(message = "El Nuevo Reto se está preparando. ¡Intenta en un momento!") }
            return
        }
        _state.update { it.copy(lesson = LessonState(bonusNode, questions), message = null) }
    }

    fun consumeMessage() = _state.update { it.copy(message = null) }

    fun selectOption(index: Int) = updateLesson { if (it.revealed) it else it.copy(selected = index) }

    fun check() = updateLesson { l ->
        val q = l.question ?: return@updateLesson l
        val chosen = l.selected ?: return@updateLesson l
        if (l.revealed) l
        else l.copy(revealed = true, results = l.results.toMutableList().also { it[l.current] = chosen == q.correctIndex })
    }

    fun next() {
        val l = _state.value.lesson ?: return
        if (l.current + 1 < l.questions.size) {
            updateLesson { it.copy(current = it.current + 1, selected = null, revealed = false) }
        } else {
            val done = l.copy(finished = true)
            if (l.node.type == NodeType.BONUS_CHALLENGE) {
                progressStore.recordBonusChallenge(
                    passed = done.passed,
                    correctInLesson = done.correctCount,
                    totalInLesson = done.questions.size
                )
            } else {
                progressStore.saveResult(
                    grade = _state.value.grade,
                    nodeIndex = l.node.index,
                    stars = done.stars,
                    passed = done.passed,
                    correctInLesson = done.correctCount,
                    totalInLesson = done.questions.size
                )
            }
            _state.update { it.copy(lesson = done) }
        }
    }

    fun setStudentName(name: String) {
        progressStore.setStudentName(name)
    }

    fun resetAllProgress() {
        progressStore.resetAllProgress()
    }

    fun retry() {
        val node = _state.value.lesson?.node ?: return
        _state.update { it.copy(lesson = null) }
        if (node.type == NodeType.BONUS_CHALLENGE) openBonusChallenge() else openNode(node)
    }

    fun closeLesson() = _state.update { it.copy(lesson = null) }

    private inline fun updateLesson(crossinline f: (LessonState) -> LessonState) =
        _state.update { s -> s.lesson?.let { s.copy(lesson = f(it)) } ?: s }
}
