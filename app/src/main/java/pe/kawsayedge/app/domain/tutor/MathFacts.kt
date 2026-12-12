package pe.kawsayedge.app.domain.tutor

import java.math.BigDecimal
import java.math.RoundingMode

/**
 * Encuentra operaciones en la pregunta del estudiante («12 × 8», «15 más 7», «20 entre 4»...)
 * y las calcula con exactitud. El resultado se le da a Gemma como dato verificado, porque un modelo
 * pequeño se equivoca con las cuentas.
 */
object MathFacts {

    private val number = "(\\d+(?:[.,]\\d+)?)"
    private val unit = "(?:\\s*(?:m|cm|km|kg|g|l|soles|metros|kilos)\\b)?"
    private val operator = "(×|x|\\*|por|\\+|mas|más|−|-|menos|÷|/|entre|dividido entre|dividido por)"
    private val pattern = Regex("$number$unit\\s*$operator\\s*$number$unit", RegexOption.IGNORE_CASE)

    /** Operaciones calculadas, listas para mostrarse: «12 × 8 = 96». Como máximo [limit]. */
    fun solve(question: String, limit: Int = 3): List<String> {
        val wantsArea = Regex("\\b[áa]rea\\b", RegexOption.IGNORE_CASE).containsMatchIn(question)
        return pattern.findAll(question).mapNotNull { m ->
            val a = m.groupValues[1].toDecimal() ?: return@mapNotNull null
            val b = m.groupValues[3].toDecimal() ?: return@mapNotNull null
            when (m.groupValues[2].lowercase()) {
                "×", "x", "*", "por" -> {
                    val r = a.multiply(b).plain()
                    if (wantsArea) "${a.plain()} × ${b.plain()} = $r (el área es $r unidades cuadradas, por ejemplo $r m²)"
                    else "${a.plain()} × ${b.plain()} = $r"
                }
                "+", "mas", "más" -> "${a.plain()} + ${b.plain()} = ${a.add(b).plain()}"
                "−", "-", "menos" -> "${a.plain()} − ${b.plain()} = ${a.subtract(b).plain()}"
                else -> divide(a, b)
            }
        }.distinct().take(limit).toList()
    }

    private fun divide(a: BigDecimal, b: BigDecimal): String? {
        if (b.signum() == 0) return "${a.plain()} ÷ 0 no se puede calcular: no se puede dividir entre cero"
        val isWhole = a.stripTrailingZeros().scale() <= 0 && b.stripTrailingZeros().scale() <= 0
        if (isWhole) {
            val (q, r) = a.toBigInteger().divideAndRemainder(b.toBigInteger()).let { it[0] to it[1] }
            if (r.signum() != 0) {
                val dec = a.divide(b, 2, RoundingMode.HALF_UP).plain()
                return "${a.plain()} ÷ ${b.plain()} = $q y sobran $r (en decimales, $dec)"
            }
            return "${a.plain()} ÷ ${b.plain()} = $q"
        }
        return "${a.plain()} ÷ ${b.plain()} = ${a.divide(b, 2, RoundingMode.HALF_UP).plain()}"
    }

    private fun String.toDecimal(): BigDecimal? = replace(',', '.').toBigDecimalOrNull()

    private fun BigDecimal.plain(): String = stripTrailingZeros().toPlainString()
}
