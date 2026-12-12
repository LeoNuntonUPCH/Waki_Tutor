package pe.kawsayedge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import pe.kawsayedge.app.domain.tutor.DirectAnswers
import pe.kawsayedge.app.domain.tutor.MathFacts

/**
 * Casos vistos en el telefono con Gemma 3 1B INT4: el modelo recibia la cuenta
 * resuelta y aun asi respondia otro numero, o inventaba nombres historicos.
 */
class DirectAnswersTest {

    private fun answerFor(question: String, subject: String = "Matemática"): String? =
        DirectAnswers.resolve(question, subject, MathFacts.solve(question), hasVerifiedCard = false)

    @Test
    fun `el area de la chacra sale exacta y no la reescribe el modelo`() {
        val answer = answerFor("Área de una chacra de 12m × 8m")
        assertTrue("debe responder sin modelo", answer != null)
        assertTrue("debe contener 96", answer!!.contains("96"))
        assertTrue("no debe aparecer el 66 que inventaba", !answer.contains("66"))
    }

    @Test
    fun `una multiplicacion con equis se responde con el resultado`() {
        assertTrue(answerFor("cuánto es 8x9?")!!.contains("72"))
    }

    @Test
    fun `la palabra por tambien se calcula`() {
        assertTrue(answerFor("cuánto es 9 por 30?")!!.contains("270"))
    }

    @Test
    fun `seis por siete no devuelve la pregunta repetida`() {
        val answer = answerFor("cuanto es 6x7")!!
        assertTrue(answer.contains("42"))
        assertTrue(!answer.contains("¿Qué es seis veces siete?"))
    }

    @Test
    fun `un dato historico sin respaldo se responde con honestidad`() {
        val answer = answerFor("quiénes fueron los hijos de huayna cápac", "Personal Social")
        assertTrue("no debe ir al modelo", answer != null)
        assertTrue(answer!!.contains("No estoy seguro"))
        assertTrue("debe sugerir al profe", answer.contains("profe"))
    }

    @Test
    fun `una ficha verificada si va al modelo`() {
        val answer = DirectAnswers.resolve(
            "quién fue Túpac Amaru", "Personal Social", emptyList(), hasVerifiedCard = true
        )
        assertNull("con material verificado el modelo redacta la explicacion", answer)
    }

    @Test
    fun `una pregunta de explicacion sigue yendo al modelo`() {
        assertNull(answerFor("explícame por qué llueve", "Ciencia"))
    }

    @Test
    fun `un saludo no se frena`() {
        assertNull(answerFor("hola, cómo estás", "Ciencia"))
    }

    @Test
    fun `la cuenta se muestra completa`() {
        assertEquals(
            true,
            DirectAnswers.forMath(listOf("12 × 8 = 96")).contains("12 × 8 = 96")
        )
    }
}
