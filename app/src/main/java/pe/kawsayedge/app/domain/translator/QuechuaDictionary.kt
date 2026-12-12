package pe.kawsayedge.app.domain.translator

import java.text.Normalizer

data class DictionaryEntry(val spanish: String, val quechua: String, val category: String)

enum class TranslationDirection { ES_TO_QU, QU_TO_ES }

/** Palabra de una frase con su traducción (o null si no está en el diccionario). */
data class WordTranslation(val original: String, val translation: String?)

/**
 * Diccionario local español ↔ quechua sureño (Cusco-Collao / Chanka).
 * Funciona sin internet y sin modelo. Es una ayuda escolar: la escritura puede variar por región.
 */
class QuechuaDictionary(val entries: List<DictionaryEntry>) {

    val categories: List<String> = entries.map { it.category }.distinct()

    fun byCategory(category: String): List<DictionaryEntry> = entries.filter { it.category == category }

    /** Busca coincidencias exactas primero y luego parciales. */
    fun search(query: String, direction: TranslationDirection, limit: Int = 12): List<DictionaryEntry> {
        val q = normalize(query)
        if (q.isBlank()) return emptyList()
        fun keys(e: DictionaryEntry) = source(e, direction).split("/").map { normalize(it) }
        val exact = entries.filter { e -> keys(e).any { it == q } }
        val partial = entries.filter { e -> e !in exact && keys(e).any { it.contains(q) || (q.length > 3 && q.contains(it) && it.length > 2) } }
        return (exact + partial).take(limit)
    }

    /** Traducción palabra por palabra (útil para frases cortas). */
    fun translateWords(text: String, direction: TranslationDirection): List<WordTranslation> =
        text.split(Regex("\\s+")).filter { it.isNotBlank() }.map { raw ->
            val clean = raw.trim { !it.isLetter() && it != '\'' }
            val hit = search(clean, direction, limit = 1).firstOrNull()?.takeIf { e ->
                source(e, direction).split("/").any { normalize(it) == normalize(clean) }
            }
            WordTranslation(raw, hit?.let { target(it, direction).split("/").first().trim() })
        }

    private fun source(e: DictionaryEntry, d: TranslationDirection) =
        if (d == TranslationDirection.ES_TO_QU) e.spanish else e.quechua

    private fun target(e: DictionaryEntry, d: TranslationDirection) =
        if (d == TranslationDirection.ES_TO_QU) e.quechua else e.spanish

    companion object {
        fun parseTsv(text: String): QuechuaDictionary = QuechuaDictionary(
            text.lineSequence()
                .map { it.trimEnd('\r') }
                .filter { it.isNotBlank() && !it.startsWith("#") }
                .mapNotNull { line ->
                    val parts = line.split('\t')
                    if (parts.size >= 3) DictionaryEntry(parts[0].trim(), parts[1].trim(), parts[2].trim()) else null
                }
                .toList()
        )

        /** Minúsculas, sin tildes ni signos (conserva ñ y el apóstrofo del quechua). */
        fun normalize(s: String): String {
            val lower = s.lowercase().trim().replace("ñ", "\u0001")
            val noAccents = Normalizer.normalize(lower, Normalizer.Form.NFD).replace(Regex("\\p{Mn}+"), "")
            return noAccents.replace("\u0001", "ñ").replace(Regex("[¿?¡!.,;:()\"]"), "").trim()
        }
    }
}
