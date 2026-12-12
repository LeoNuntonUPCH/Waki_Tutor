package pe.kawsayedge.app.domain.usecase

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flowOn
import kotlinx.coroutines.flow.onCompletion
import kotlinx.coroutines.flow.transformWhile
import kotlinx.coroutines.withContext
import pe.kawsayedge.app.data.ai.GemmaInferenceEngine
import pe.kawsayedge.app.data.learning.LearningContentRepository
import pe.kawsayedge.app.data.learning.RouteProgressStore
import pe.kawsayedge.app.data.repository.OfflineStudyRepository
import pe.kawsayedge.app.data.repository.RuralContextRepository
import pe.kawsayedge.app.domain.model.QuizItem
import pe.kawsayedge.app.domain.model.ReadingSummary
import pe.kawsayedge.app.domain.model.RuralContext
import pe.kawsayedge.app.domain.parser.GenerationProvenance
import pe.kawsayedge.app.domain.parser.keepSingleQuestion
import pe.kawsayedge.app.domain.parser.RunawayGuard
import pe.kawsayedge.app.domain.parser.SummaryOutputParser
import pe.kawsayedge.app.domain.tutor.DirectAnswers
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.domain.tutor.LibraryCard
import pe.kawsayedge.app.domain.tutor.MathFacts
import javax.inject.Inject

class GetRuralSchoolContextUseCase @Inject constructor(
    private val repository: RuralContextRepository
) {
    fun departamentos(): Flow<List<String>> = repository.observeDepartamentos()
    fun byDepartment(departamento: String): Flow<List<RuralContext>> =
        repository.observeSchoolsByDepartment(departamento)
    fun search(query: String): Flow<List<RuralContext>> = repository.searchSchoolsFts(query)
}

class GenerateTutorResponseUseCase @Inject constructor(
    private val contextRepo: RuralContextRepository,
    private val studyRepo: OfflineStudyRepository,
    private val gemma: GemmaInferenceEngine,
    private val content: LearningContentRepository
) {
    fun execute(
        school: RuralContext, subject: String, question: String,
        conversationId: String = "legacy",
        provenance: GenerationProvenance = GenerationProvenance()
    ): Flow<String> {
        val buffer = StringBuilder()
        var fallback = buildFallbackTutorText(subject, question, emptyList(), null)
        return kotlinx.coroutines.flow.flow {
            val mathFacts = MathFacts.solve(question)
            val card = runCatching { content.schoolLibrary().search(question).firstOrNull() }.getOrNull()
            fallback = buildFallbackTutorText(subject, question, mathFacts, card)

            // Las cuentas y los datos sin respaldo no pasan por el modelo: un modelo
            // pequeno reescribe los numeros e inventa nombres.
            val direct = DirectAnswers.resolve(question, subject, mathFacts, card != null)
            if (direct != null) {
                provenance.recordExactAnswer()
                buffer.append(direct)
                emit(direct)
                return@flow
            }

            val systemPrompt = contextRepo.loadSystemPromptTemplate().fillSchool(school)
            val verified = buildString {
                if (mathFacts.isNotEmpty()) {
                    appendLine("Cuentas ya resueltas (son correctas, úsalas tal cual y no cambies los números):")
                    mathFacts.forEach { appendLine("- $it") }
                }
                if (card != null) {
                    appendLine("Información verificada sobre «${card.title}» (responde usando solo esto):")
                    appendLine(card.text)
                }
            }
            val turnBody = buildString {
                if (verified.isNotBlank()) append(verified)
                else appendLine("Si pide un dato y no estás seguro, di: «No estoy seguro, pregúntale a tu profe».")
                appendLine("Pregunta del estudiante: $question")
                append("Respuesta:")
            }
            val fullPrompt = buildString {
                appendLine(systemPrompt)
                appendLine("Materia: $subject")
                append(turnBody)
            }

            // Reuse only within the same profile conversation, school and subject.
            val sessionKey = "$conversationId:${school.codigoModular}:$subject"
            gemma.streamPrompt(
                prompt = fullPrompt,
                fallbackResponse = fallback,
                temperature = TUTOR_TEMPERATURE,
                sessionKey = sessionKey,
                followUpPrompt = "\n$turnBody",
                provenance = provenance
            )
                .transformWhile { chunk ->
                    buffer.append(chunk)
                    emit(chunk)
                    !RunawayGuard.shouldStop(buffer)
                }
                .collect { emit(it) }
        }.flowOn(Dispatchers.IO).onCompletion { error ->
            if (error != null) return@onCompletion
            val finalResponse = keepSingleQuestion(RunawayGuard.trim(buffer.toString().trim())).ifBlank { fallback }
            studyRepo.saveTutorTurn(
                codigoModular = school.codigoModular,
                subject = subject,
                userPrompt = question,
                assistantResponse = finalResponse,
                tokensUsed = gemma.estimateTokens(finalResponse)
            )
        }
    }

    private fun buildFallbackTutorText(subject: String, q: String, mathFacts: List<String>, card: LibraryCard?): String {
        if (mathFacts.isNotEmpty() || card != null) {
            return buildString {
                append("¡Allillanchu! ")
                if (mathFacts.isNotEmpty()) {
                    append("Hice la cuenta: ")
                    append(mathFacts.joinToString("; "))
                    append(". ")
                }
                if (card != null) {
                    append("\n\n📚 ${card.title}: ${card.text}")
                }
                append("\n\n¿Quieres practicar más en la Ruta o en Retos?")
            }
        }
        val pregunta = q.trim().take(80)
        return "¡Allillanchu! Todavía no tengo mi cerebro de IA en este celular, por eso aún no puedo " +
            "responder «$pregunta». 🦙\n\n" +
            "Pídele a tu profe que lo cargue en Inicio → Cerebro de Kawsay. " +
            "Mientras tanto, ¡practica $subject en la Ruta o en Retos, que funcionan sin internet!"
    }

    private companion object {
        const val TUTOR_TEMPERATURE = 0.3f
    }
}

class GenerateExercisesUseCase @Inject constructor(
    private val studyRepo: OfflineStudyRepository,
    private val content: LearningContentRepository,
    private val routeProgress: RouteProgressStore
) {
    suspend fun execute(
        school: RuralContext,
        subject: String,
        gradeOverride: Int? = null,
        difficultyFilter: Int? = null
    ): List<QuizItem> {
        val grade = gradeOverride?.coerceIn(1, 6)
            ?: routeProgress.lastGrade
            ?: StudyRoute.gradeFromLevel(school.nivelEducativo)
        val fromBank = runCatching {
            StudyRoute.practiceSet(
                bank = content.curriculum(),
                grade = grade,
                area = subject,
                count = 5,
                seed = System.nanoTime(),
                difficultyFilter = difficultyFilter
            )
        }.getOrDefault(emptyList()).map {
            QuizItem(
                subject = subject,
                gradeLevel = "$grade° grado",
                question = it.question,
                options = it.options,
                correctIndex = it.correctIndex,
                explanation = it.explanation,
                difficulty = it.difficulty
            )
        }
        val items = fromBank.ifEmpty { fallbackItems(school, subject) }
        // Guardado en una sola transacción SQLite.
        studyRepo.saveQuizzes(items)
        return items
    }

    private fun fallbackItems(school: RuralContext, subject: String): List<QuizItem> {
        return when (subject) {
            "Ciencia" -> listOf(
                QuizItem(
                    subject = subject,
                    gradeLevel = school.nivelEducativo,
                    question = "¿Por qué los paneles solares de ${school.nombreIE} generan más energía al mediodía?",
                    options = listOf("Hace más frío", "La radiación solar llega más directa", "Hay más viento", "El agua refleja luz"),
                    correctIndex = 1,
                    explanation = "¡Exacto! La radiación directa del Inti maximiza la carga fotovoltaica."
                )
            )
            "Personal Social" -> listOf(
                QuizItem(
                    subject = subject,
                    gradeLevel = school.nivelEducativo,
                    question = "En ${school.distrito}, las familias se ayudan a sembrar y luego devuelven la ayuda. ¿Cómo se llama esta costumbre andina?",
                    options = listOf("Minka", "Ayni", "Faena", "Trueque"),
                    correctIndex = 1,
                    explanation = "¡Allin! El ayni es ayuda mutua: hoy te ayudo, mañana me ayudas."
                ),
                QuizItem(
                    subject = subject,
                    gradeLevel = school.nivelEducativo,
                    question = "¿En qué departamento está tu escuela ${school.nombreIE}?",
                    options = listOf("Lima", school.departamento, "Tacna", "Ucayali").distinct().let { if (it.size == 4) it else listOf("Lima", school.departamento, "Tacna", "Loreto") },
                    correctIndex = 1,
                    explanation = "¡Muy bien! ${school.nombreIE} está en ${school.departamento}."
                )
            )
            "Comunicación" -> listOf(
                QuizItem(
                    subject = subject,
                    gradeLevel = school.nivelEducativo,
                    question = "En ${school.lenguaOriginaria} / Quechua, ¿qué significa el saludo 'Allillanchu'?",
                    options = listOf("¿Cómo estás?", "¿Dónde vives?", "Hasta mañana", "Muchas gracias"),
                    correctIndex = 0,
                    explanation = "¡Muy bien! 'Allillanchu' pregunta cómo estás, y se responde 'Allillanmi'."
                )
            )
            else -> listOf(
                QuizItem(
                    subject = "Matemática",
                    gradeLevel = school.nivelEducativo,
                    question = "Una parcela escolar en ${school.distrito} mide 15 m de largo y 6 m de ancho. ¿Cuál es su área total?",
                    options = listOf("42 m²", "90 m²", "21 m²", "80 m²"),
                    correctIndex = 1,
                    explanation = "¡Súper! Multiplicamos largo × ancho: 15 × 6 = 90 m²."
                ),
                QuizItem(
                    subject = "Matemática",
                    gradeLevel = school.nivelEducativo,
                    question = "Si cosechamos 48 kg de papa nativa en 4 sacos iguales, ¿cuántos kg van en cada saco?",
                    options = listOf("10 kg", "14 kg", "12 kg", "16 kg"),
                    correctIndex = 2,
                    explanation = "¡Kusa! 48 ÷ 4 = 12 kg exactos por saco."
                )
            )
        }
    }
}

class SummarizeReadingUseCase @Inject constructor(
    private val contextRepo: RuralContextRepository,
    private val gemma: GemmaInferenceEngine,
    private val studyRepo: OfflineStudyRepository
) {
    /**
     * Optimizado para baja latencia: textos escolares de hasta 420 palabras se procesan en
     * una sola pasada de Gemma (evita doble inferencia secuencial). Textos más extensos se
     * dividen en 2 bloques como máximo.
     */
    suspend fun execute(
        title: String, rawText: String, school: RuralContext,
        onModelUsed: (Boolean) -> Unit = {}
    ): ReadingSummary {
        val clean = rawText.trim()
        val finalTitle = title.ifBlank { "Lectura escolar (${school.distrito})" }
        val allWords = clean.split(WHITESPACE_RE).filter { it.isNotBlank() }
        val chunks = if (allWords.size <= 420) {
            if (allWords.isEmpty()) emptyList() else listOf(allWords)
        } else {
            allWords.chunked(320).take(2)
        }

        val bullets = mutableListOf<String>()
        val glossary = mutableListOf<Pair<String, String>>()
        var allChunksFromModel = chunks.isNotEmpty()

        if (gemma.hasModel() && chunks.isNotEmpty()) {
            val template = withContext(Dispatchers.IO) { contextRepo.loadPrompt("resumen_es.txt", DEFAULT_SUMMARY_PROMPT) }
                .fillSchool(school)
            for (chunk in chunks) {
                val prompt = template
                    .replace("{{TITULO}}", finalTitle)
                    .replace("{{TEXTO}}", chunk.joinToString(" "))
                val provenance = GenerationProvenance()
                val parsed = SummaryOutputParser.parse(
                    gemma.generateText(prompt, "", temperature = 0.3f, stopWhen = RunawayGuard::shouldStop, provenance = provenance)
                )
                allChunksFromModel = allChunksFromModel && provenance.modelUsed && parsed.bullets.isNotEmpty()
                bullets += parsed.bullets
                glossary += parsed.glossary
            }
        }

        onModelUsed(allChunksFromModel && bullets.isNotEmpty())
        if (bullets.isEmpty()) bullets += fallbackBullets(clean)
        if (glossary.isEmpty()) glossary += DEFAULT_GLOSSARY

        val summary = ReadingSummary(
            title = finalTitle,
            summaryBullets = bullets.distinct().take(6).joinToString("\n") { "• $it" },
            glossary = glossary.distinctBy { it.first.lowercase() }.take(5)
                .joinToString("\n") { (word, meaning) -> "$word: $meaning" }
        )
        studyRepo.saveSummary(summary, clean.length)
        return summary
    }

    private fun fallbackBullets(text: String): List<String> {
        val sentences = text.split(SENTENCE_SPLIT_RE).map { it.trim() }.filter { it.length > 3 }
        return if (sentences.isEmpty()) listOf("No se ingresó texto para resumir.") else sentences.take(3)
    }

    private companion object {
        val WHITESPACE_RE = Regex("\\s+")
        val SENTENCE_SPLIT_RE = Regex("(?<=[.!?])\\s+")
    }
}

private fun String.fillSchool(school: RuralContext): String = this
    .replace("{{COLEGIO}}", school.nombreIE)
    .replace("{{DISTRITO}}", school.distrito)
    .replace("{{DEPARTAMENTO}}", school.departamento)
    .replace("{{NIVEL}}", school.nivelEducativo)
    .replace("{{LENGUA}}", school.lenguaOriginaria)

private val DEFAULT_GLOSSARY = listOf(
    "Yaku" to "agua",
    "Inti" to "sol",
    "Ayni" to "ayuda mutua entre familias"
)

private const val DEFAULT_SUMMARY_PROMPT =
    "Resume para {{NIVEL}} en 3 ideas cortas. Formato: RESUMEN: - idea ... GLOSARIO: - palabra: significado.\n" +
        "Texto \"{{TITULO}}\": {{TEXTO}}"
