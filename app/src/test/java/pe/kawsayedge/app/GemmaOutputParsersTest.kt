package pe.kawsayedge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import pe.kawsayedge.app.domain.parser.QuizOutputParser
import pe.kawsayedge.app.domain.parser.RunawayGuard
import pe.kawsayedge.app.domain.parser.SummaryOutputParser
import pe.kawsayedge.app.domain.parser.cleanModelText

class GemmaOutputParsersTest {

    @Test
    fun `parsea preguntas en el formato pedido`() {
        val raw = """
            P: Una chacra mide 10 m por 4 m. ¿Cuál es su área?
            A: 14 m²
            B: 40 m²
            C: 24 m²
            D: 44 m²
            R: B
            E: Multiplicamos 10 × 4 = 40 m².

            **P:** Si tengo 12 papas y como 5, ¿cuántas quedan?
            A) 7
            B) 6
            C) 8
            D) 17
            Respuesta: A
            Explicación: 12 - 5 = 7.
        """.trimIndent()
        val quizzes = QuizOutputParser.parse(raw)
        assertEquals(2, quizzes.size)
        assertEquals(1, quizzes[0].correctIndex)
        assertEquals("40 m²", quizzes[0].options[1])
        assertEquals(0, quizzes[1].correctIndex)
        assertEquals("12 - 5 = 7.", quizzes[1].explanation)
    }

    @Test
    fun `descarta preguntas incompletas`() {
        val raw = """
            P: Pregunta sin opciones completas
            A: uno
            B: dos
            R: A
        """.trimIndent()
        assertTrue(QuizOutputParser.parse(raw).isEmpty())
    }

    @Test
    fun `texto sin formato devuelve lista vacia`() {
        assertTrue(QuizOutputParser.parse("Hola, soy Kawsay y no seguí el formato.").isEmpty())
    }

    @Test
    fun `parsea resumen y glosario`() {
        val raw = """
            RESUMEN:
            - Kawsay encontró una semilla de quinua.
            - Los niños midieron un surco de 8 m².
            * El ayni ayuda a la cosecha.
            GLOSARIO:
            - Surco: línea abierta en la tierra para sembrar
            - Ayni: ayuda mutua entre familias
        """.trimIndent()
        val summary = SummaryOutputParser.parse(raw)
        assertEquals(3, summary.bullets.size)
        assertEquals(2, summary.glossary.size)
        assertEquals("Ayni", summary.glossary[1].first)
    }

    @Test
    fun `limpia markdown del texto de Gemma`() {
        val raw = "## Título\n**Hola** niño\n* uno\n- dos\n\n\n\nfin"
        assertEquals("Título\nHola niño\n• uno\n• dos\n\nfin", cleanModelText(raw))
    }

    @Test
    fun `corta cuando Gemma se queda repitiendo la misma frase`() {
        val raw = "El área es como una manta. Te pones el 7 m de cápsula" + " y 7 m de cápsula".repeat(20)
        assertTrue(RunawayGuard.shouldStop(raw))
        val trimmed = RunawayGuard.trim(raw)
        assertTrue(trimmed.length < 90)
        assertTrue(trimmed.startsWith("El área es como una manta."))
        assertTrue(trimmed.endsWith("…"))
    }

    @Test
    fun `no corta una respuesta normal`() {
        val ok = "Albert Einstein fue un científico del siglo XX. Descubrió la teoría de la relatividad. " +
            "Para un área multiplicamos largo por ancho: 12 × 8 = 96 m². ¡Muy bien, muy bien!"
        assertFalse(RunawayGuard.shouldStop(ok))
        assertEquals(ok, RunawayGuard.trim(ok))
    }

    @Test
    fun `corta respuestas demasiado largas`() {
        val long = (1..400).joinToString(" ") { "palabra$it" }
        assertTrue(RunawayGuard.shouldStop(long))
        assertTrue(RunawayGuard.trim(long).length <= RunawayGuard.MAX_ANSWER_CHARS + 1)
    }
}