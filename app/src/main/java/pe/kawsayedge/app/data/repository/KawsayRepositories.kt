package pe.kawsayedge.app.data.repository

import android.content.Context
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import pe.kawsayedge.app.data.local.dao.ContextoEscolarDao
import pe.kawsayedge.app.data.local.dao.EstudioOfflineDao
import pe.kawsayedge.app.data.local.entity.ColegioRuralEntity
import pe.kawsayedge.app.data.local.entity.QuizEntity
import pe.kawsayedge.app.data.local.entity.SummaryEntity
import pe.kawsayedge.app.data.local.entity.TutorSessionEntity
import pe.kawsayedge.app.domain.model.QuizItem
import pe.kawsayedge.app.domain.model.ReadingSummary
import pe.kawsayedge.app.domain.model.RuralContext
import java.util.concurrent.ConcurrentHashMap
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class RuralContextRepository @Inject constructor(
    private val contextoDao: ContextoEscolarDao,
    @ApplicationContext private val context: Context
) {
    private val promptCache = ConcurrentHashMap<String, String>()

    fun observeDepartamentos(): Flow<List<String>> = contextoDao.observeDepartamentos()

    fun observeSchoolsByDepartment(departamento: String): Flow<List<RuralContext>> =
        contextoDao.observeByDepartamento(departamento).map { list -> list.map { it.toDomain() } }

    fun searchSchoolsFts(query: String): Flow<List<RuralContext>> {
        val terms = query.split(FTS_SPLIT_RE).filter { it.isNotBlank() }
        return if (terms.isEmpty()) {
            observeSchoolsByDepartment("Cusco")
        } else {
            val ftsQuery = terms.joinToString(" ") { "$it*" }
            contextoDao.searchFts(ftsQuery).map { list -> list.map { it.toDomain() } }
        }
    }

    /** Lee una plantilla de `assets/prompts/` con caché en memoria (evita I/O en cada turno). */
    fun loadPrompt(fileName: String, fallback: String): String =
        promptCache.getOrPut(fileName) {
            runCatching {
                context.assets.open("prompts/$fileName").bufferedReader().use { it.readText() }
            }.getOrDefault(fallback)
        }

    fun loadSystemPromptTemplate(): String = loadPrompt(
        "tutor_pedagogico_es.txt",
        "Eres Kawsay, tutor rural amigable de primaria en {{DISTRITO}} ({{DEPARTAMENTO}}), lengua {{LENGUA}}. Explica claro y corto."
    )

    private fun ColegioRuralEntity.toDomain() = RuralContext(
        codigoModular = codigoModular,
        nombreIE = nombreIE,
        ugel = ugel,
        departamento = departamento,
        provincia = provincia,
        distrito = distrito,
        nivelEducativo = nivelEducativo,
        ruralidad = ruralidad,
        lenguaOriginaria = lenguaOriginaria,
        brechaConectividadPct = brechaConectividadPct,
        estadoConectividad = estadoConectividad,
        estudiantes = estudiantes
    )

    private companion object {
        val FTS_SPLIT_RE = Regex("[^\\p{L}\\p{N}]+")
    }
}

@Singleton
class OfflineStudyRepository @Inject constructor(
    private val estudioDao: EstudioOfflineDao
) {
    fun observeSessions(codigoModular: String): Flow<List<TutorSessionEntity>> =
        estudioDao.observeSessions(codigoModular)

    suspend fun saveTutorTurn(
        codigoModular: String,
        subject: String,
        userPrompt: String,
        assistantResponse: String,
        tokensUsed: Int
    ) {
        estudioDao.insertSession(
            TutorSessionEntity(
                codigoModular = codigoModular,
                subject = subject,
                userPrompt = userPrompt,
                assistantResponse = assistantResponse,
                tokensUsed = tokensUsed,
                createdAtEpochMs = System.currentTimeMillis()
            )
        )
    }

    suspend fun saveQuiz(item: QuizItem) {
        estudioDao.insertQuiz(item.toEntity())
    }

    /** Inserta toda la ronda en una sola transacción SQLite (5x menos I/O que guardar uno a uno). */
    suspend fun saveQuizzes(items: List<QuizItem>) {
        if (items.isEmpty()) return
        estudioDao.insertQuizzes(items.map { it.toEntity() })
    }

    suspend fun saveSummary(summary: ReadingSummary, originalChars: Int) {
        estudioDao.insertSummary(
            SummaryEntity(
                title = summary.title,
                originalLengthChars = originalChars,
                summaryText = summary.summaryBullets,
                glossaryText = summary.glossary,
                createdAtEpochMs = System.currentTimeMillis()
            )
        )
    }

    private fun QuizItem.toEntity() = QuizEntity(
        subject = subject,
        gradeLevel = gradeLevel,
        question = question,
        optionsJson = Json.encodeToString(options),
        correctIndex = correctIndex,
        explanation = explanation
    )
}
