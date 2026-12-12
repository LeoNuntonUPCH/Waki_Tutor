package pe.kawsayedge.app.domain.parser

/**
 * Convierte el texto libre que genera Gemma en datos que la app puede mostrar.
 * Optimizado con Regex precompilados y ventana deslizante O(1) en [RunawayGuard.shouldStop].
 */

data class ParsedQuiz(
    val question: String,
    val options: List<String>,
    val correctIndex: Int,
    val explanation: String
)

data class ParsedSummary(
    val bullets: List<String>,
    val glossary: List<Pair<String, String>>
)

object QuizOutputParser {
    private val questionRe = Regex("""^(?:\d+\s*[.)]\s*)?P(?:regunta)?\s*\d*\s*[:.)-]\s*(.+)$""", RegexOption.IGNORE_CASE)
    private val optionRe = Regex("""^\(?([A-D])\s*[:.)-]\s*(.+)$""")
    private val answerRe = Regex("""^R(?:espuesta)?(?:\s+correcta)?\s*[:.-]\s*\(?([A-Da-d])\b.*$""", RegexOption.IGNORE_CASE)
    private val explanationRe = Regex("""^E(?:xplicaci[oó]n)?\s*[:.-]\s*(.+)$""", RegexOption.IGNORE_CASE)

    fun parse(raw: String, maxItems: Int = 5): List<ParsedQuiz> {
        val result = mutableListOf<ParsedQuiz>()
        var question: String? = null
        val options = arrayOfNulls<String>(4)
        var answer = -1
        var explanation = ""

        fun flush() {
            val q = question
            if (q != null && options.all { !it.isNullOrBlank() } && answer in 0..3 &&
                options.toSet().size == 4
            ) {
                result += ParsedQuiz(q, options.map { it!! }, answer, explanation.ifBlank { "¡Bien hecho!" })
            }
            question = null
            options.fill(null)
            answer = -1
            explanation = ""
        }

        raw.lineSequence()
            .map { cleanLine(it) }
            .filter { it.isNotBlank() }
            .forEach { line ->
                val q = questionRe.matchEntire(line)
                val r = answerRe.matchEntire(line)
                val o = optionRe.matchEntire(line)
                val e = explanationRe.matchEntire(line)
                when {
                    q != null -> {
                        flush()
                        question = q.groupValues[1].trim()
                    }
                    r != null -> answer = r.groupValues[1].uppercase()[0] - 'A'
                    o != null && question != null -> options[o.groupValues[1][0] - 'A'] = o.groupValues[2].trim()
                    e != null -> explanation = e.groupValues[1].trim()
                }
            }
        flush()
        return result.take(maxItems)
    }
}

object SummaryOutputParser {
    private val bulletRe = Regex("""^(?:[-*•·]|\d+[.)])\s*(.+)$""")
    private val glossaryRe = Regex("""^(.{1,40}?)\s*[:=–-]\s+(.+)$""")

    fun parse(raw: String): ParsedSummary {
        val bullets = mutableListOf<String>()
        val glossary = mutableListOf<Pair<String, String>>()
        var inGlossary = false

        raw.lineSequence()
            .map { cleanLine(it) }
            .filter { it.isNotBlank() }
            .forEach { line ->
                val upper = line.uppercase()
                when {
                    upper.startsWith("RESUMEN") -> {
                        inGlossary = false
                        line.substringAfter(':', "").trim().takeIf { it.isNotBlank() }?.let { bullets += it }
                    }
                    upper.startsWith("GLOSARIO") -> inGlossary = true
                    inGlossary -> {
                        val body = bulletRe.matchEntire(line)?.groupValues?.get(1) ?: line
                        glossaryRe.matchEntire(body)?.let {
                            glossary += it.groupValues[1].trim() to it.groupValues[2].trim()
                        }
                    }
                    else -> {
                        val body = bulletRe.matchEntire(line)?.groupValues?.get(1)?.trim()
                        if (body != null && body.isNotBlank()) bullets += body
                    }
                }
            }
        return ParsedSummary(bullets.take(5), glossary.take(5))
    }
}

/** Quita negritas/cursivas de Markdown y espacios sobrantes. */
internal fun cleanLine(line: String): String =
    line.replace("**", "").replace("__", "").replace("`", "").trim()

private val WORD_RE = Regex("\\S+")
private val HEADER_MD_RE = Regex("^\\s*#{1,6}\\s*")
private val BULLET_MD_RE = Regex("^(\\s*)[*-]\\s+")
private val MULTI_NEWLINE_RE = Regex("\n{3,}")

/**
 * Freno rápido para cuando Gemma se queda repitiendo la misma frase.
 * Usa ventana final de caracteres en [shouldStop] para mantener costo O(1) por token.
 */
object RunawayGuard {
    /** Largo máximo de una respuesta para niños; más que esto ya no ayuda. */
    const val MAX_ANSWER_CHARS = 1_400
    private const val MAX_PHRASE_WORDS = 12
    private const val MIN_REPEATED_WORDS = 12
    /** Ventana suficiente para detectar 3 repeticiones de una frase de hasta 12 palabras (~450 chars). */
    private const val TAIL_WINDOW_CHARS = 480

    /** true si hay que cortar la generación: se pasó de largo o está repitiendo al final. */
    fun shouldStop(text: CharSequence): Boolean {
        if (text.length > MAX_ANSWER_CHARS) return true
        val slice = if (text.length > TAIL_WINDOW_CHARS) {
            text.subSequence(text.length - TAIL_WINDOW_CHARS, text.length)
        } else {
            text
        }
        return repeatedTailStart(words(slice)) != null
    }

    /** Quita la repetición del final (deja una sola vez la frase) y corta si quedó muy largo. */
    fun trim(text: String): String {
        val tokens = words(text)
        val start = repeatedTailStart(tokens)
        val cut = if (start == null) text else {
            val keepWords = start.first + start.second
            var count = 0
            var idx = 0
            val m = WORD_RE.findAll(text).iterator()
            while (m.hasNext() && count < keepWords) {
                idx = m.next().range.last + 1
                count++
            }
            text.substring(0, idx).trimEnd() + "…"
        }
        return if (cut.length > MAX_ANSWER_CHARS) cut.take(MAX_ANSWER_CHARS).substringBeforeLast(' ') + "…" else cut
    }

    private fun words(text: CharSequence): List<String> =
        WORD_RE.findAll(text).map { it.value.lowercase() }.toList()

    private fun repeatedTailStart(w: List<String>): Pair<Int, Int>? {
        for (p in 1..MAX_PHRASE_WORDS) {
            val needed = maxOf(3, (MIN_REPEATED_WORDS + p - 1) / p)
            if (w.size < p * needed) continue
            val phrase = w.subList(w.size - p, w.size)
            var reps = 1
            var i = w.size - 2 * p
            while (i >= 0 && w.subList(i, i + p) == phrase) {
                reps++
                i -= p
            }
            if (reps >= needed) return (i + p) to p
        }
        return null
    }
}

/**
 * Limpia el texto del modelo para mostrarlo a niños: quita Markdown (negritas, títulos)
 * y convierte viñetas "* " o "- " en "• ".
 */
fun cleanModelText(raw: String): String =
    raw.lineSequence().joinToString("\n") { line ->
        val l = line.replace("**", "").replace("__", "").replace("`", "")
            .replace(HEADER_MD_RE, "")
        BULLET_MD_RE.replace(l) { m -> "${m.groupValues[1]}• " }
    }.replace(MULTI_NEWLINE_RE, "\n\n")

/**
 * Deja una sola pregunta al final de la respuesta del Tutor.
 *
 * Gemma 3 1B agrega preguntas extra que cambian de tema ("¿Quieres saber más sobre...?")
 * aunque el prompt se lo prohíba de forma explícita; medido en Gemma 3 1B el 12/12/2026.
 * El corte es determinista y no depende de que el modelo obedezca.
 *
 * No corta si el único "?" aparece al inicio (el modelo a veces repite la pregunta del
 * estudiante antes de responder) ni si solo hay una pregunta.
 */
fun keepSingleQuestion(text: String): String {
    if (text.count { it == '?' } < 2) return text
    val idx = text.indexOf('?')
    if (idx < MIN_CHARS_BEFORE_QUESTION) return text
    return text.substring(0, idx + 1).trimEnd()
}

/** Antes de este punto un "?" suele ser la pregunta del estudiante repetida, no la de cierre. */
private const val MIN_CHARS_BEFORE_QUESTION = 60
