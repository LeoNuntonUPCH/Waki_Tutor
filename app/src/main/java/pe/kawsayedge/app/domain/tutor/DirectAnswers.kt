package pe.kawsayedge.app.domain.tutor

/**
 * Respuestas que NO pasan por el modelo.
 *
 * Un modelo de 1B en INT4 reescribe los números aunque se le entreguen resueltos
 * («12 × 8 = 96» salía como «66 metros cuadrados»), y sobre datos que no están en
 * el material verificado inventa nombres y fechas. Por eso las cuentas exactas y la
 * negativa honesta se arman aquí, en código, y se devuelven tal cual.
 */
object DirectAnswers {

    /** Pide un dato concreto (quién, cuándo, cuántos, nombre…), no una explicación. */
    private val factualQuestion = Regex(
        "\\b(qui[eé]n(?:es)?|c[oó]mo se llama(?:ba|ban)?|cu[aá]ndo|en qu[eé] a[nñ]o|" +
            "qu[eé] a[nñ]o|fecha|d[oó]nde (?:naci|muri|qued)|cu[aá]nt[oa]s|nombre de)\\b",
        RegexOption.IGNORE_CASE
    )

    /** El estudiante saluda o conversa: no hace falta frenar al modelo. */
    private val smallTalk = Regex(
        "^\\s*(hola|allillanchu|buenas?|gracias|chau|adi[oó]s|ok|ya)\\b",
        RegexOption.IGNORE_CASE
    )

    /**
     * Devuelve la respuesta ya lista, o null si la pregunta debe ir al modelo.
     * [facts] son las cuentas resueltas por [MathFacts]; [hasVerifiedCard] indica si
     * hay una ficha del material offline que respalde la respuesta.
     */
    fun resolve(
        question: String,
        subject: String,
        facts: List<String>,
        hasVerifiedCard: Boolean
    ): String? = when {
        facts.isNotEmpty() -> forMath(facts)
        hasVerifiedCard -> null
        needsVerifiedData(question) -> unsure(subject)
        else -> null
    }

    fun needsVerifiedData(question: String): Boolean =
        !smallTalk.containsMatchIn(question) && factualQuestion.containsMatchIn(question)

    /** La cuenta exacta, con las palabras del tutor alrededor pero sin tocar los números. */
    fun forMath(facts: List<String>): String = buildString {
        append("¡Allillanchu! ")
        append(if (facts.size == 1) "La cuenta es así:" else "Las cuentas son así:")
        facts.forEach { append("\n• $it") }
        append("\n\n¿Quieres que lo veamos con un ejemplo de tu chacra?")
    }

    /** Cuando no hay material que respalde el dato: se dice, no se inventa. */
    fun unsure(subject: String): String =
        "¡Allillanchu! No estoy seguro de ese dato y no quiero inventarte nada. " +
            "Pregúntale a tu profe o búscalo en tu libro. 🦙\n\n" +
            "¿Quieres que practiquemos $subject en la Ruta o en Retos?"
}
