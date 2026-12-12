package pe.kawsayedge.app.ui.viewmodel

import android.content.Context
import android.net.Uri
import android.os.SystemClock
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import pe.kawsayedge.app.core.audio.AndroidTtsManager
import pe.kawsayedge.app.data.ai.GemmaInferenceEngine
import pe.kawsayedge.app.data.ai.ModelStorageManager
import pe.kawsayedge.app.data.learning.RouteProgressStore
import pe.kawsayedge.app.domain.model.QuizItem
import pe.kawsayedge.app.domain.model.ReadingSummary
import pe.kawsayedge.app.domain.model.RuralContext
import pe.kawsayedge.app.domain.parser.RunawayGuard
import pe.kawsayedge.app.domain.parser.keepSingleQuestion
import pe.kawsayedge.app.domain.parser.cleanModelText
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.domain.usecase.GenerateExercisesUseCase
import pe.kawsayedge.app.domain.usecase.GenerateTutorResponseUseCase
import pe.kawsayedge.app.domain.usecase.GetRuralSchoolContextUseCase
import pe.kawsayedge.app.domain.usecase.SummarizeReadingUseCase
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.i18n.AppLanguage
import javax.inject.Inject

data class ChatMessageUi(
    val id: Long,
    val isUser: Boolean,
    val text: String
)

data class KawsayUiState(
    // Arranque
    val isAppReady: Boolean = false,
    val loadingMessage: String = "Iniciando WasiTutor...",
    // Escuela
    val departamentos: List<String> = emptyList(),
    val selectedDepartment: String? = null,
    val schools: List<RuralContext> = emptyList(),
    val selectedSchool: RuralContext? = null,
    val ftsQuery: String = "",
    // Tutor
    val selectedSubject: String = "Matemática",
    val messages: List<ChatMessageUi> = emptyList(),
    val isStreaming: Boolean = false,
    val mascotMood: KawsayMood = KawsayMood.IDLE,
    // Retos
    val selectedQuizGrade: Int = 1,
    /** null = Todas las dificultades; 1 = Fácil, 2 = Media, 3 = Difícil. */
    val selectedQuizDifficulty: Int? = null,
    val quizzes: List<QuizItem> = emptyList(),
    val isGeneratingQuizzes: Boolean = false,
    val currentQuizIndex: Int = 0,
    val selectedQuizOption: Int? = null,
    val quizResults: List<Boolean> = emptyList(),
    val quizScore: Int = 0,
    // Lecturas
    val summary: ReadingSummary? = null,
    val isSummarizing: Boolean = false,
    // Ajustes
    val isModelReady: Boolean = false,
    val isImportingModel: Boolean = false,
    val useOledPowerSave: Boolean = false,
    val isVoiceEnabled: Boolean = true,
    val language: AppLanguage = AppLanguage.ES
)

@HiltViewModel
class KawsayViewModel @Inject constructor(
    @ApplicationContext context: Context,
    private val getSchools: GetRuralSchoolContextUseCase,
    private val generateTutor: GenerateTutorResponseUseCase,
    private val generateExercises: GenerateExercisesUseCase,
    private val summarizeReading: SummarizeReadingUseCase,
    private val gemmaEngine: GemmaInferenceEngine,
    private val modelStorage: ModelStorageManager,
    private val ttsManager: AndroidTtsManager,
    private val routeProgress: RouteProgressStore
) : ViewModel() {

    private val prefs = context.getSharedPreferences("kawsay_prefs", Context.MODE_PRIVATE)
    private val _uiState = MutableStateFlow(
        KawsayUiState(
            useOledPowerSave = prefs.getBoolean("oled_save", false),
            isVoiceEnabled = prefs.getBoolean("voice_on", true),
            language = AppLanguage.fromCode(prefs.getString("ui_language", null)),
            quizScore = prefs.getInt("quiz_score", 0),
            selectedQuizGrade = routeProgress.lastGrade ?: 1
        )
    )
    val uiState: StateFlow<KawsayUiState> = _uiState.asStateFlow()

    private var schoolsJob: Job? = null
    private var quizJob: Job? = null
    private var summaryJob: Job? = null

    init {
        startUp()
    }

    /**
     * Arranque no bloqueante (< 0.5 s): abre la app apenas Room responde, mientras
     * Gemma se precalienta en segundo plano sin retener al niño en el splash.
     */
    private fun startUp() {
        viewModelScope.launch {
            val startMs = SystemClock.elapsedRealtime()
            val depts = getSchools.departamentos().first()
            _uiState.update { it.copy(departamentos = depts, loadingMessage = "Preparando tu escuela...") }
            val savedDept = prefs.getString("saved_dept", null)
            (savedDept?.takeIf { it in depts } ?: depts.firstOrNull())?.let { loadSchoolsByDepartment(it) }

            val hasModel = gemmaEngine.hasModel()
            val elapsed = SystemClock.elapsedRealtime() - startMs
            if (elapsed < MIN_SPLASH_MS) delay(MIN_SPLASH_MS - elapsed)

            _uiState.update { it.copy(isAppReady = true, isModelReady = hasModel) }

            if (hasModel) {
                launch {
                    val ready = gemmaEngine.ensureInitialized()
                    _uiState.update { it.copy(isModelReady = ready || hasModel) }
                }
            }
        }
    }

    fun loadSchoolsByDepartment(dept: String) {
        _uiState.update { it.copy(selectedDepartment = dept, ftsQuery = "") }
        observeSchools(getSchools.byDepartment(dept), debounceMs = 0L)
    }

    /** Búsqueda FTS4 con debounce de 180 ms para evitar consultas SQLite en cada tecla. */
    fun searchSchoolsFts(query: String) {
        _uiState.update { it.copy(ftsQuery = query) }
        observeSchools(getSchools.search(query), debounceMs = FTS_DEBOUNCE_MS)
    }

    private fun observeSchools(source: kotlinx.coroutines.flow.Flow<List<RuralContext>>, debounceMs: Long) {
        schoolsJob?.cancel()
        schoolsJob = viewModelScope.launch {
            if (debounceMs > 0L) delay(debounceMs)
            runCatching {
                source.collect { list ->
                    val savedCode = prefs.getString("saved_school_code", null)
                    _uiState.update { state ->
                        state.copy(
                            schools = list,
                            selectedSchool = state.selectedSchool
                                ?: list.firstOrNull { it.codigoModular == savedCode }
                                ?: list.firstOrNull()
                        )
                    }
                }
            }
        }
    }

    fun selectSchool(school: RuralContext) {
        prefs.edit()
            .putString("saved_dept", school.departamento)
            .putString("saved_school_code", school.codigoModular)
            .apply()
        val changed = _uiState.value.selectedSchool?.codigoModular != school.codigoModular
        if (changed) gemmaEngine.resetSession()
        _uiState.update {
            it.copy(
                selectedSchool = school,
                selectedDepartment = school.departamento,
                selectedQuizGrade = routeProgress.lastGrade ?: StudyRoute.gradeFromLevel(school.nivelEducativo),
                quizzes = if (changed) emptyList() else it.quizzes,
                currentQuizIndex = if (changed) 0 else it.currentQuizIndex,
                selectedQuizOption = if (changed) null else it.selectedQuizOption,
                quizResults = if (changed) emptyList() else it.quizResults
            )
        }
    }

    fun selectSubject(subject: String) {
        if (subject == _uiState.value.selectedSubject) return
        quizJob?.cancel()
        gemmaEngine.resetSession()
        _uiState.update {
            it.copy(
                selectedSubject = subject,
                quizzes = emptyList(),
                isGeneratingQuizzes = false,
                currentQuizIndex = 0,
                selectedQuizOption = null,
                quizResults = emptyList()
            )
        }
    }

    fun selectQuizGrade(grade: Int) {
        val g = grade.coerceIn(1, 6)
        if (g == _uiState.value.selectedQuizGrade) return
        quizJob?.cancel()
        _uiState.update {
            it.copy(
                selectedQuizGrade = g,
                quizzes = emptyList(),
                isGeneratingQuizzes = false,
                currentQuizIndex = 0,
                selectedQuizOption = null,
                quizResults = emptyList()
            )
        }
    }

    fun selectQuizDifficulty(difficulty: Int?) {
        val d = difficulty?.takeIf { it in 1..StudyRoute.HARD }
        if (d == _uiState.value.selectedQuizDifficulty) return
        quizJob?.cancel()
        _uiState.update {
            it.copy(
                selectedQuizDifficulty = d,
                quizzes = emptyList(),
                isGeneratingQuizzes = false,
                currentQuizIndex = 0,
                selectedQuizOption = null,
                quizResults = emptyList()
            )
        }
    }

    fun setLanguage(language: AppLanguage) {
        prefs.edit().putString("ui_language", language.code).apply()
        _uiState.update { it.copy(language = language) }
    }

    fun toggleOledPowerSave() {
        val next = !_uiState.value.useOledPowerSave
        prefs.edit().putBoolean("oled_save", next).apply()
        _uiState.update { it.copy(useOledPowerSave = next) }
    }

    fun toggleVoice() {
        val next = !_uiState.value.isVoiceEnabled
        if (!next) ttsManager.stop()
        prefs.edit().putBoolean("voice_on", next).apply()
        _uiState.update { it.copy(isVoiceEnabled = next) }
    }

    fun speakText(text: String) {
        if (_uiState.value.isVoiceEnabled) {
            ttsManager.speak(text)
            _uiState.update { it.copy(mascotMood = KawsayMood.TALKING) }
            viewModelScope.launch {
                delay(2_500)
                _uiState.update { if (it.mascotMood == KawsayMood.TALKING && !it.isStreaming) it.copy(mascotMood = KawsayMood.IDLE) else it }
            }
        }
    }

    fun importLocalModel(uri: Uri) {
        _uiState.update { it.copy(isImportingModel = true) }
        viewModelScope.launch {
            val result = modelStorage.importModelFromUri(uri)
            if (result.isSuccess) {
                gemmaEngine.release()
                gemmaEngine.ensureInitialized()
            }
            _uiState.update { it.copy(isImportingModel = false, isModelReady = gemmaEngine.hasModel()) }
        }
    }

    fun sendTutorQuestion(question: String) {
        val school = _uiState.value.selectedSchool ?: return
        val clean = question.trim()
        if (clean.isBlank() || _uiState.value.isStreaming) return

        val userMsg = ChatMessageUi(id = System.nanoTime(), isUser = true, text = clean)
        val aiMsgId = System.nanoTime() + 1L
        val aiPlaceholder = ChatMessageUi(id = aiMsgId, isUser = false, text = "")

        _uiState.update {
            it.copy(
                messages = it.messages + userMsg + aiPlaceholder,
                isStreaming = true,
                mascotMood = KawsayMood.THINKING
            )
        }

        viewModelScope.launch {
            val acc = StringBuilder()
            var lastUiEmitMs = 0L

            fun flushUi(finalPass: Boolean) {
                val raw = acc.toString()
                val display = if (finalPass) cleanModelText(keepSingleQuestion(RunawayGuard.trim(raw))) else cleanModelText(raw)
                _uiState.update { state ->
                    state.copy(
                        mascotMood = if (finalPass) KawsayMood.IDLE else KawsayMood.TALKING,
                        messages = state.messages.map { m ->
                            if (m.id == aiMsgId) m.copy(text = display) else m
                        }
                    )
                }
            }

            runCatching {
                generateTutor.execute(school, _uiState.value.selectedSubject, clean).collect { chunk ->
                    acc.append(chunk)
                    val now = SystemClock.elapsedRealtime()
                    // Batching de UI cada ~65 ms: evita recomposiciones por cada token individual.
                    if (now - lastUiEmitMs >= STREAM_UI_THROTTLE_MS) {
                        lastUiEmitMs = now
                        flushUi(finalPass = false)
                    }
                }
                if (acc.isNotEmpty()) flushUi(finalPass = true)
            }.onFailure {
                _uiState.update { state ->
                    state.copy(messages = state.messages.map { m ->
                        if (m.id == aiMsgId && m.text.isBlank()) m.copy(text = "Uy, me distraje. ¿Me lo preguntas otra vez?") else m
                    })
                }
            }
            _uiState.update { it.copy(isStreaming = false, mascotMood = KawsayMood.IDLE) }
        }
    }

    fun clearChat() {
        if (_uiState.value.isStreaming) return
        gemmaEngine.resetSession()
        _uiState.update { it.copy(messages = emptyList()) }
    }

    fun loadExercises() {
        val school = _uiState.value.selectedSchool ?: return
        if (_uiState.value.isGeneratingQuizzes) return
        val subject = _uiState.value.selectedSubject
        val grade = _uiState.value.selectedQuizGrade
        val difficulty = _uiState.value.selectedQuizDifficulty
        _uiState.update { it.copy(isGeneratingQuizzes = true, mascotMood = KawsayMood.THINKING) }
        quizJob = viewModelScope.launch {
            val generated = runCatching {
                generateExercises.execute(
                    school = school,
                    subject = subject,
                    gradeOverride = grade,
                    difficultyFilter = difficulty
                )
            }.getOrDefault(emptyList())
            if (!isActive) return@launch
            _uiState.update {
                it.copy(
                    quizzes = generated,
                    isGeneratingQuizzes = false,
                    currentQuizIndex = 0,
                    selectedQuizOption = null,
                    quizResults = emptyList(),
                    mascotMood = KawsayMood.IDLE
                )
            }
        }
    }

    fun answerQuiz(optionIndex: Int) {
        if (_uiState.value.selectedQuizOption != null) return
        val currentQuiz = _uiState.value.quizzes.getOrNull(_uiState.value.currentQuizIndex) ?: return
        val isCorrect = optionIndex == currentQuiz.correctIndex
        routeProgress.recordQuizAnswer(isCorrect)
        val updatedScore = if (isCorrect) _uiState.value.quizScore + POINTS_PER_ANSWER else _uiState.value.quizScore
        if (isCorrect) prefs.edit().putInt("quiz_score", updatedScore).apply()
        _uiState.update {
            it.copy(
                selectedQuizOption = optionIndex,
                quizResults = it.quizResults + isCorrect,
                quizScore = updatedScore,
                mascotMood = if (isCorrect) KawsayMood.CELEBRATING else KawsayMood.IDLE
            )
        }
    }

    fun nextQuiz() {
        val total = _uiState.value.quizzes.size
        if (total == 0) return
        val nextIndex = _uiState.value.currentQuizIndex + 1
        if (nextIndex >= total) {
            loadExercises()
        } else {
            _uiState.update {
                it.copy(currentQuizIndex = nextIndex, selectedQuizOption = null, mascotMood = KawsayMood.IDLE)
            }
        }
    }

    fun summarizeText(title: String, rawText: String) {
        val school = _uiState.value.selectedSchool ?: return
        if (_uiState.value.isSummarizing) return
        _uiState.update { it.copy(isSummarizing = true, summary = null, mascotMood = KawsayMood.THINKING) }
        summaryJob = viewModelScope.launch {
            val result = runCatching { summarizeReading.execute(title, rawText, school) }.getOrNull()
            if (!isActive) return@launch
            _uiState.update { it.copy(summary = result, isSummarizing = false, mascotMood = KawsayMood.IDLE) }
        }
    }

    fun cancelSummary() {
        if (!_uiState.value.isSummarizing) return
        summaryJob?.cancel()
        _uiState.update { it.copy(isSummarizing = false, mascotMood = KawsayMood.IDLE) }
    }

    fun cancelExercises() {
        if (!_uiState.value.isGeneratingQuizzes) return
        quizJob?.cancel()
        _uiState.update { it.copy(isGeneratingQuizzes = false, mascotMood = KawsayMood.IDLE) }
    }

    override fun onCleared() {
        gemmaEngine.release()
        ttsManager.stop()
        super.onCleared()
    }

    private companion object {
        const val MIN_SPLASH_MS = 450L
        const val FTS_DEBOUNCE_MS = 180L
        const val STREAM_UI_THROTTLE_MS = 65L
        const val POINTS_PER_ANSWER = 10
    }
}
