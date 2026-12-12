package pe.kawsayedge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import pe.kawsayedge.app.domain.route.CurriculumBank
import pe.kawsayedge.app.domain.route.StudyRoute
import pe.kawsayedge.app.domain.tutor.MathFacts
import pe.kawsayedge.app.domain.tutor.SchoolLibrary
import java.io.File

class TutorGroundingTest {
    private val library = SchoolLibrary.parse(File("src/main/assets/biblioteca/fichas.json").readText())
    private val bank = CurriculumBank.parse(File("src/main/assets/curriculum/ruta_primaria.json").readText())

    @Test fun `calcula el area de la chacra sin errores`() {
        val facts = MathFacts.solve("Área de una chacra de 12m × 8m")
        assertTrue(facts.first(), facts.first().startsWith("12 × 8 = 96"))
    }

    @Test fun `entiende operaciones escritas con palabras`() {
        assertEquals(listOf("15 + 7 = 22"), MathFacts.solve("¿cuánto es 15 más 7?"))
        assertEquals(listOf("20 ÷ 4 = 5"), MathFacts.solve("20 entre 4"))
        assertEquals(listOf("17 ÷ 5 = 3 y sobran 2 (en decimales, 3.4)"), MathFacts.solve("17 / 5"))
        assertEquals(listOf("9 × 6 = 54"), MathFacts.solve("cuanto es 9x6"))
        assertTrue(MathFacts.solve("¿quién es Albert Einstein?").isEmpty())
    }

    @Test fun `la biblioteca encuentra fichas por palabras completas`() {
        assertEquals("Albert Einstein", library.search("quien es albert einstein?").first().title)
        assertEquals("Miguel Grau", library.search("¿Qué hizo Miguel Grau?").first().title)
        assertEquals("La fotosíntesis", library.search("explicame la fotosíntesis").first().title)
        // «para» no debe confundirse con la ficha de números pares
        assertTrue(library.search("una pregunta para ti").isEmpty())
    }

    @Test fun `todas las fichas tienen palabras clave y texto`() {
        assertTrue(library.cards.size >= 40)
        library.cards.forEach { assertTrue(it.title, it.keys.isNotEmpty() && it.text.length > 40) }
    }

    @Test fun `retos salen del banco verificado sin repetir`() {
        for (g in 1..6) for (area in StudyRoute.AREA_ORDER) {
            val set = StudyRoute.practiceSet(bank, g, area, count = 5, seed = 7L)
            assertEquals("$g $area", 5, set.size)
            assertEquals(5, set.map { it.question }.toSet().size)
            set.forEach { assertTrue(it.correctIndex in it.options.indices) }
            assertEquals("la ronda va de fácil a difícil", set.map { it.difficulty }.sorted(), set.map { it.difficulty })
        }
    }
}
