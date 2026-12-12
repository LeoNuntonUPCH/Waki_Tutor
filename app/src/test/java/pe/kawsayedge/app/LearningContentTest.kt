package pe.kawsayedge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import pe.kawsayedge.app.domain.route.CurriculumBank
import pe.kawsayedge.app.domain.route.NodeType
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.domain.translator.QuechuaDictionary
import pe.kawsayedge.app.domain.translator.TranslationDirection
import java.io.File

class LearningTest {
    private val bank = CurriculumBank.parse(File("src/main/assets/curriculum/ruta_primaria.json").readText())
    private val dict = QuechuaDictionary.parseTsv(File("src/main/assets/diccionario/quechua_es.tsv").readText())

    @Test fun `cada grado tiene 13 paradas ordenadas por curso y dificultad creciente`() {
        val nodes = StudyRoute.nodesFor(3)
        assertEquals(13, nodes.size)
        // Orden de cursos: Matemática -> Ciencia -> Comunicación -> Personal Social -> Final
        assertEquals(listOf("Matemática", "Ciencia", "Comunicación", "Personal Social"), StudyRoute.AREA_ORDER)
        assertTrue(nodes.subList(0, 3).all { it.area == "Matemática" })
        assertTrue(nodes.subList(3, 6).all { it.area == "Ciencia" })
        assertTrue(nodes.subList(6, 9).all { it.area == "Comunicación" })
        assertTrue(nodes.subList(9, 12).all { it.area == "Personal Social" })
        // Cada tramo de curso va de Fácil (1) -> Media (2) -> Difícil (3)
        for (tramo in 0 until 4) {
            assertEquals(listOf(1, 2, 3), nodes.subList(tramo * 3, tramo * 3 + 3).map { it.difficultyTier })
        }
        assertEquals(NodeType.FINAL, nodes.last().type)
        assertEquals(3, nodes.last().difficultyTier)
    }
    @Test fun `lecciones separan estrictamente por grado y dificultad`() {
        for (g in 1..6) for (node in StudyRoute.nodesFor(g)) {
            val qs = StudyRoute.questionsFor(node, bank, seed = 42L + node.index)
            assertEquals("g$g ${node.title}", if (node.type == NodeType.FINAL) 8 else 5, qs.size)
            qs.forEach { assertTrue(it.correctIndex in 0..3); assertEquals(4, it.options.toSet().size) }
            // Siempre de fácil a difícil
            assertEquals(qs.map { it.difficulty }.sorted(), qs.map { it.difficulty })
            if (node.type == NodeType.FINAL) {
                assertTrue(qs.all { it.difficulty >= 2 })
                assertEquals(4, StudyRoute.firstHardIndex(qs))
                StudyRoute.AREA_ORDER.forEach { area -> assertEquals(2, qs.count { it.area == area }) }
            } else {
                // Cada parada usa estrictamente su nivel de dificultad (1=Fácil, 2=Media, 3=Difícil).
                assertTrue("g$g ${node.title}", qs.all { it.difficulty == node.difficultyTier })
                if (node.difficultyTier == StudyRoute.HARD) {
                    assertEquals(0, StudyRoute.firstHardIndex(qs))
                } else {
                    assertEquals(-1, StudyRoute.firstHardIndex(qs))
                }
            }
        }
        val m1 = StudyRoute.questionsFor(StudyRoute.nodesFor(1)[0], bank, 1).map { it.question }.toSet()
        val m2 = StudyRoute.questionsFor(StudyRoute.nodesFor(1)[1], bank, 1).map { it.question }.toSet()
        val m3 = StudyRoute.questionsFor(StudyRoute.nodesFor(1)[2], bank, 1).map { it.question }.toSet()
        assertTrue(m1.intersect(m2).isEmpty())
        assertTrue(m2.intersect(m3).isEmpty())
        assertTrue(m1.intersect(m3).isEmpty())
    }
    @Test fun `nuevo reto fuera de la ruta siempre es mas dificil respecto a donde llego`() {
        // Parada 0 (Matemática I - Fácil) -> Nuevo Reto en Matemática Media/Difícil (>= 2)
        val b0 = StudyRoute.bonusChallengeNode(grade = 2, currentIndex = 0)
        assertEquals(NodeType.BONUS_CHALLENGE, b0.type)
        assertEquals("Matemática", b0.area)
        assertEquals(2, b0.difficultyTier)
        val q0 = StudyRoute.questionsFor(b0, bank, seed = 7L)
        assertEquals(5, q0.size)
        assertTrue(q0.all { it.difficulty >= 2 })
        assertTrue(q0.any { it.difficulty == 3 })

        // Parada 4 (Ciencia II - Media) -> Nuevo Reto en Ciencia Difícil (3)
        val b4 = StudyRoute.bonusChallengeNode(grade = 3, currentIndex = 4)
        assertEquals("Ciencia", b4.area)
        assertEquals(3, b4.difficultyTier)
        val q4 = StudyRoute.questionsFor(b4, bank, seed = 7L)
        assertEquals(5, q4.size)
        assertTrue(q4.all { it.difficulty == 3 })

        // Parada 2 (Matemática III - Difícil en 3°) -> Escala a 4° grado Difícil
        val b2 = StudyRoute.bonusChallengeNode(grade = 3, currentIndex = 2)
        assertEquals(4, b2.sourceGrade)
        assertEquals(3, b2.difficultyTier)
        val q2 = StudyRoute.questionsFor(b2, bank, seed = 7L)
        assertEquals(5, q2.size)
        assertTrue(q2.all { it.difficulty == 3 })

        // En 6° grado Final -> Reto Maestro 6° Difícil
        val b6 = StudyRoute.bonusChallengeNode(grade = 6, currentIndex = 12)
        assertEquals(6, b6.sourceGrade)
        val q6 = StudyRoute.questionsFor(b6, bank, seed = 7L)
        assertEquals(5, q6.size)
        assertTrue(q6.all { it.difficulty == 3 })
    }
    @Test fun `retos filtran estrictamente por grado y dificultad`() {
        for (g in 1..6) for (area in StudyRoute.AREA_ORDER) {
            val gradeQuestions = bank.grade(g)!!.preguntas[area]!!.map { it.question }.toSet()
            for (d in 1..3) {
                val filtered = StudyRoute.practiceSet(bank, g, area, count = 5, seed = 99L, difficultyFilter = d)
                assertEquals("g$g $area d$d", 5, filtered.size)
                assertTrue(filtered.all { it.difficulty == d })
                assertTrue(filtered.all { it.question in gradeQuestions })
            }
            val mixed = StudyRoute.practiceSet(bank, g, area, count = 5, seed = 99L, difficultyFilter = null)
            assertEquals(5, mixed.size)
            assertTrue(mixed.all { it.question in gradeQuestions })
            assertEquals(mixed.map { it.difficulty }.sorted(), mixed.map { it.difficulty })
            assertTrue(StudyRoute.firstHardIndex(mixed) >= 0)
        }
    }
    @Test fun `banco con 15 preguntas por area y grado y dificultad 5-5-5`() {
        for (g in 1..6) for (area in StudyRoute.AREA_ORDER) {
            val qs = bank.grade(g)!!.preguntas[area]!!
            assertEquals("$g $area", 15, qs.size)
            assertEquals("$g $area", listOf(5, 5, 5), (1..3).map { d -> qs.count { it.difficulty == d } })
            assertEquals(15, qs.map { it.question }.toSet().size)
            qs.forEach {
                assertEquals(it.question, 4, it.options.toSet().size)
                assertTrue(it.question, it.correctIndex in 0..3 && it.explanation.isNotBlank())
            }
        }
    }
    @Test fun `barajar opciones conserva la respuesta correcta`() {
        val node = StudyRoute.nodesFor(1)[0]
        val original = bank.grade(1)!!.preguntas["Matemática"]!!.associateBy { it.question }
        StudyRoute.questionsFor(node, bank, 7).forEach { q ->
            val o = original[q.question]!!
            assertEquals(o.options[o.correctIndex], q.options[q.correctIndex])
        }
    }
    @Test fun `reglas de aprobacion`() {
        val lesson = StudyRoute.nodesFor(1)[0]; val final = StudyRoute.nodesFor(1).last()
        assertTrue(StudyRoute.passed(lesson, 4, 5)); assertFalse(StudyRoute.passed(lesson, 3, 5))
        assertTrue(StudyRoute.passed(final, 6, 8)); assertFalse(StudyRoute.passed(final, 5, 8))
        assertEquals(4, StudyRoute.requiredCorrect(lesson, 5)); assertEquals(6, StudyRoute.requiredCorrect(final, 8))
        assertEquals(3, StudyRoute.stars(lesson, 5, 5)); assertEquals(2, StudyRoute.stars(lesson, 4, 5)); assertEquals(0, StudyRoute.stars(lesson, 3, 5))
        assertEquals(3, StudyRoute.stars(final, 8, 8)); assertEquals(2, StudyRoute.stars(final, 7, 8)); assertEquals(1, StudyRoute.stars(final, 6, 8))
        assertEquals(5, StudyRoute.gradeFromLevel("Primaria 5°")); assertEquals(1, StudyRoute.gradeFromLevel(null))
        assertEquals(6, StudyRoute.gradeFromLevel("Secundaria 1°"))
        assertEquals(1, StudyRoute.gradeFromLevel("Inicial 5 años"))
    }
    @Test fun `diccionario busca en ambos sentidos`() {
        assertTrue(dict.entries.size > 150)
        assertEquals("yaku", dict.search("agua", TranslationDirection.ES_TO_QU).first().quechua)
        assertEquals("sol", dict.search("Inti", TranslationDirection.QU_TO_ES).first().spanish)
        assertEquals("allillanchu", dict.search("¿hola?", TranslationDirection.ES_TO_QU).first().quechua)
        assertEquals("niño", dict.search("irqi", TranslationDirection.QU_TO_ES).first().spanish)
        val words = dict.translateWords("agua sol escuela", TranslationDirection.ES_TO_QU)
        assertEquals(listOf("yaku","inti","yachaywasi"), words.map { it.translation })
        assertNull(dict.translateWords("computadora", TranslationDirection.ES_TO_QU).first().translation)
        assertTrue(dict.categories.contains("Números"))
    }
}
