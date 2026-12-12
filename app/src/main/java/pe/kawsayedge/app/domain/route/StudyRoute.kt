package pe.kawsayedge.app.domain.route

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

/** Pregunta del banco curricular (assets/curriculum/ruta_primaria.json). */
@Serializable
data class BankQuestion(
    @SerialName("p") val question: String,
    @SerialName("o") val options: List<String>,
    @SerialName("r") val correctIndex: Int,
    @SerialName("e") val explanation: String,
    /** 1 fácil, 2 media, 3 difícil. */
    @SerialName("d") val difficulty: Int = 1
)

@Serializable
data class GradeBank(
    val grado: Int,
    val preguntas: Map<String, List<BankQuestion>>
)

@Serializable
data class CurriculumBank(
    val version: Int,
    val areas: List<String>,
    val grados: List<GradeBank>
) {
    fun grade(grade: Int): GradeBank? = grados.firstOrNull { it.grado == grade }

    companion object {
        private val json = Json { ignoreUnknownKeys = true }
        fun parse(text: String): CurriculumBank = json.decodeFromString(serializer(), text)
    }
}

enum class NodeType { LESSON, FINAL, BONUS_CHALLENGE }

/** Una parada del camino. [lessonSlot] indica el nivel dentro del curso (0=Fácil, 1=Media, 2=Difícil). */
data class RouteNode(
    val index: Int,
    val grade: Int,
    val area: String,
    val type: NodeType,
    val lessonSlot: Int,
    val title: String,
    /** Nivel de dificultad principal de esta parada: 1 fácil, 2 media, 3 difícil. */
    val difficultyTier: Int = (lessonSlot + 1).coerceIn(1, 3),
    /** Grado objetivo de las preguntas (en Nuevo Reto puede escalar a grade + 1). */
    val sourceGrade: Int = grade
)

data class RouteQuestion(
    val area: String,
    val question: String,
    val options: List<String>,
    val correctIndex: Int,
    val explanation: String,
    val difficulty: Int = 1
)

/**
 * Reglas de la Ruta de estudio de WasiTutor:
 * - Cada grado organiza los cursos de primaria en tramos secuenciales:
 *   1° Matemática → 2° Ciencia → 3° Comunicación → 4° Personal Social → Desafío final.
 * - Cada tramo de curso tiene 3 paradas progresivas: I (Fácil), II (Media), III (Difícil).
 * - Total por grado: 12 paradas de cursos + 1 desafío final = 13 paradas.
 * - Además existe un "Nuevo Reto" fuera del camino principal, siempre más difícil respecto
 *   a la parada donde llegó el estudiante.
 */
object StudyRoute {
    const val QUESTIONS_PER_LESSON = 5
    const val FINAL_PER_AREA = 2
    const val HARD = 3
    const val LESSONS_PER_AREA = 3

    /** Orden de cursos de primaria en la Ruta: Matemática primero, luego Ciencia y el resto. */
    val AREA_ORDER = listOf("Matemática", "Ciencia", "Comunicación", "Personal Social")
    private val ROMAN_SLOTS = listOf("I", "II", "III")

    fun nodesFor(grade: Int): List<RouteNode> {
        val lessons = AREA_ORDER.flatMap { area ->
            (0 until LESSONS_PER_AREA).map { slot -> area to slot }
        }.mapIndexed { i, (area, slot) ->
            val roman = ROMAN_SLOTS.getOrElse(slot) { "${slot + 1}" }
            RouteNode(
                index = i,
                grade = grade,
                area = area,
                type = NodeType.LESSON,
                lessonSlot = slot,
                title = "$area $roman",
                difficultyTier = (slot + 1).coerceIn(1, HARD)
            )
        }
        val final = RouteNode(
            index = lessons.size,
            grade = grade,
            area = "Todas las áreas",
            type = NodeType.FINAL,
            lessonSlot = LESSONS_PER_AREA,
            title = "Desafío final de ${grade}°",
            difficultyTier = HARD
        )
        return lessons + final
    }

    /**
     * Genera el nodo lateral "Nuevo Reto" (fuera de la ruta) con dificultad superior
     * respecto a la parada actual [currentIndex] donde llegó el estudiante en [grade].
     */
    fun bonusChallengeNode(grade: Int, currentIndex: Int): RouteNode {
        val nodes = nodesFor(grade)
        val anchor = nodes.getOrNull(currentIndex.coerceIn(0, nodes.lastIndex)) ?: nodes.last()
        return when {
            anchor.type == NodeType.LESSON && anchor.difficultyTier < HARD -> {
                val harderTier = (anchor.difficultyTier + 1).coerceAtMost(HARD)
                RouteNode(
                    index = -1,
                    grade = grade,
                    area = anchor.area,
                    type = NodeType.BONUS_CHALLENGE,
                    lessonSlot = harderTier - 1,
                    title = "Nuevo Reto · ${anchor.area} (${grade}°)",
                    difficultyTier = harderTier,
                    sourceGrade = grade
                )
            }
            grade < 6 -> {
                val nextGrade = grade + 1
                val targetArea = if (anchor.type == NodeType.FINAL) "Todas las áreas" else anchor.area
                RouteNode(
                    index = -1,
                    grade = grade,
                    area = targetArea,
                    type = NodeType.BONUS_CHALLENGE,
                    lessonSlot = HARD - 1,
                    title = "Nuevo Reto · $targetArea (${nextGrade}°)",
                    difficultyTier = HARD,
                    sourceGrade = nextGrade
                )
            }
            else -> {
                RouteNode(
                    index = -1,
                    grade = 6,
                    area = "Todas las áreas",
                    type = NodeType.BONUS_CHALLENGE,
                    lessonSlot = HARD - 1,
                    title = "Nuevo Reto Maestro (6°)",
                    difficultyTier = HARD,
                    sourceGrade = 6
                )
            }
        }
    }

    /** Preguntas de una parada o del Nuevo Reto separadas estrictamente por grado y dificultad. */
    fun questionsFor(node: RouteNode, bank: CurriculumBank, seed: Long): List<RouteQuestion> {
        val grade = bank.grade(node.sourceGrade) ?: bank.grade(node.grade) ?: return emptyList()
        val random = kotlin.random.Random(seed)
        return when (node.type) {
            NodeType.LESSON -> {
                val pool = grade.preguntas[node.area].orEmpty()
                val byTier = pool.filter { it.difficulty == node.difficultyTier }
                val block = if (byTier.size >= QUESTIONS_PER_LESSON) {
                    byTier.shuffled(random).take(QUESTIONS_PER_LESSON)
                } else {
                    val sorted = pool.sortedBy { it.difficulty }
                    val start = (node.lessonSlot * QUESTIONS_PER_LESSON).coerceAtMost((sorted.size - QUESTIONS_PER_LESSON).coerceAtLeast(0))
                    sorted.drop(start).take(QUESTIONS_PER_LESSON)
                }
                easyToHard(block.map { node.area to it }, random)
            }
            NodeType.FINAL -> {
                val picked = AREA_ORDER.flatMap { area ->
                    val pool = grade.preguntas[area].orEmpty()
                    val medium = pool.filter { it.difficulty == 2 }.shuffled(random)
                    val hard = pool.filter { it.difficulty >= HARD }.shuffled(random)
                    val pair = buildList {
                        medium.firstOrNull()?.let { add(it) }
                        hard.firstOrNull()?.let { add(it) }
                    }
                    val chosen = if (pair.size >= FINAL_PER_AREA) {
                        pair.take(FINAL_PER_AREA)
                    } else {
                        val fallback = pool.filter { it.difficulty >= 2 }.ifEmpty { pool }
                        (pair + fallback.shuffled(random)).distinctBy { it.question }.take(FINAL_PER_AREA)
                    }
                    chosen.map { area to it }
                }
                easyToHard(picked, random)
            }
            NodeType.BONUS_CHALLENGE -> {
                if (node.area == "Todas las áreas") {
                    // Reto maestro difícil combinando todos los cursos del grado objetivo
                    val allHard = AREA_ORDER.flatMap { area ->
                        grade.preguntas[area].orEmpty()
                            .filter { it.difficulty >= HARD }
                            .shuffled(random)
                            .take(2)
                            .map { area to it }
                    }
                    val picked = allHard.shuffled(random).take(QUESTIONS_PER_LESSON)
                    easyToHard(picked, random)
                } else {
                    val pool = grade.preguntas[node.area].orEmpty()
                    val primary = pool.filter { it.difficulty == node.difficultyTier }.shuffled(random)
                    val harder = pool.filter { it.difficulty > node.difficultyTier }.shuffled(random)
                    // Incluye 1 pregunta aún más difícil si estamos en nivel medio, para sentir el reto extra.
                    val chosen = if (node.difficultyTier < HARD && harder.isNotEmpty()) {
                        (primary.take(QUESTIONS_PER_LESSON - 1) + harder.take(1))
                            .distinctBy { it.question }
                    } else {
                        primary.take(QUESTIONS_PER_LESSON)
                    }
                    val filled = if (chosen.size >= QUESTIONS_PER_LESSON) chosen
                    else (chosen + pool.filter { it.difficulty >= node.difficultyTier }.shuffled(random))
                        .distinctBy { it.question }
                        .take(QUESTIONS_PER_LESSON)
                    easyToHard(filled.map { node.area to it }, random)
                }
            }
        }
    }

    /** Baraja solo dentro de cada nivel y presenta de fácil a difícil. */
    private fun easyToHard(items: List<Pair<String, BankQuestion>>, random: kotlin.random.Random): List<RouteQuestion> =
        items.shuffled(random)
            .sortedBy { it.second.difficulty }
            .map { (area, q) -> q.toRouteQuestion(area, random) }

    /** Posición de la primera pregunta difícil, o -1 si no hay. */
    fun firstHardIndex(questions: List<RouteQuestion>): Int = questions.indexOfFirst { it.difficulty >= HARD }

    /**
     * Preguntas de práctica para Retos separadas estrictamente por grado y dificultad:
     * - Si [difficultyFilter] es 1 (Fácil), 2 (Media) o 3 (Difícil), devuelve solo preguntas de ese nivel y grado.
     * - Si [difficultyFilter] es null ("Todas"), combina de forma progresiva Fácil → Media → Difícil del mismo grado.
     */
    fun practiceSet(
        bank: CurriculumBank,
        grade: Int,
        area: String,
        count: Int,
        seed: Long,
        difficultyFilter: Int? = null
    ): List<RouteQuestion> {
        val random = kotlin.random.Random(seed)
        val gradePool = bank.grade(grade)?.preguntas?.get(area).orEmpty()
        if (gradePool.isEmpty()) return emptyList()

        val picked = if (difficultyFilter != null && difficultyFilter in 1..HARD) {
            gradePool.filter { it.difficulty == difficultyFilter }
                .shuffled(random)
                .take(count)
        } else {
            val easy = gradePool.filter { it.difficulty == 1 }.shuffled(random)
            val medium = gradePool.filter { it.difficulty == 2 }.shuffled(random)
            val hard = gradePool.filter { it.difficulty >= HARD }.shuffled(random)
            // Progresión equilibrada: 2 fáciles, 2 medias y 1 difícil (o proporcional según count).
            val balanced = buildList {
                addAll(easy.take((count / 2).coerceAtLeast(1)))
                addAll(medium.take((count / 2).coerceAtLeast(1)))
                addAll(hard.take((count - size).coerceAtLeast(1)))
            }
            (balanced + gradePool.shuffled(random)).distinctBy { it.question }.take(count)
        }
        return easyToHard(picked.map { area to it }, random)
    }

    fun passed(node: RouteNode, correct: Int, total: Int): Boolean =
        total > 0 && correct >= requiredCorrect(node, total)

    /** Errores permitidos: 1 en lecciones (4 de 5), 2 en el desafío final (6 de 8). */
    fun requiredCorrect(node: RouteNode, total: Int): Int {
        val allowedErrors = if (node.type == NodeType.FINAL) 2 else 1
        return (total - allowedErrors).coerceAtLeast(1)
    }

    /** 3 estrellas sin errores, 2 con un error, 1 con dos errores (solo en el final), 0 si no aprobó. */
    fun stars(node: RouteNode, correct: Int, total: Int): Int = when {
        !passed(node, correct, total) -> 0
        correct == total -> 3
        correct == total - 1 -> 2
        else -> 1
    }

    /**
     * Intenta leer el grado de textos como "Primaria 5°" o "5to grado".
     * La Ruta es de primaria: para secundaria se usa 6° (el grado más alto disponible).
     */
    fun gradeFromLevel(level: String?): Int {
        if (level.isNullOrBlank()) return 1
        if (level.contains("secundaria", ignoreCase = true)) return 6
        if (level.contains("inicial", ignoreCase = true)) return 1
        return Regex("([1-6])").find(level)?.groupValues?.get(1)?.toIntOrNull() ?: 1
    }

    private fun BankQuestion.toRouteQuestion(area: String, random: kotlin.random.Random): RouteQuestion {
        // Baraja las opciones para que la respuesta no esté siempre en el mismo lugar.
        val order = options.indices.shuffled(random)
        return RouteQuestion(
            area = area,
            question = question,
            options = order.map { options[it] },
            correctIndex = order.indexOf(correctIndex),
            explanation = explanation,
            difficulty = difficulty
        )
    }
}
