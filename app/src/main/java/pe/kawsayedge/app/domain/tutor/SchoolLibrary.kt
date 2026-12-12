package pe.kawsayedge.app.domain.tutor

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import java.text.Normalizer

/** Ficha verificada de la biblioteca escolar de Kawsay (assets/biblioteca/fichas.json). */
@Serializable
data class LibraryCard(
    @SerialName("t") val title: String,
    @SerialName("a") val area: String,
    @SerialName("k") val keys: List<String>,
    @SerialName("x") val text: String
)

@Serializable
private data class LibraryFile(val version: Int, val fichas: List<LibraryCard>)

/**
 * Biblioteca escolar sin internet. Pre-normaliza todas las claves una sola vez al cargar
 * para que cada búsqueda del Tutor sea instantánea (sin Normalizer ni Regex por ficha).
 */
class SchoolLibrary(val cards: List<LibraryCard>) {

    private data class IndexedCard(
        val card: LibraryCard,
        val normalizedTokens: List<Pair<String, Int>>
    )

    private val indexed: List<IndexedCard> = cards.map { card ->
        val tokens = card.keys
            .map { normalize(it) }
            .filter { it.isNotBlank() }
            .map { " $it " to it.length }
        IndexedCard(card, tokens)
    }

    /** Fichas que responden a la pregunta, de la más a la menos relevante. Busca palabras completas. */
    fun search(question: String, limit: Int = 1): List<LibraryCard> {
        val q = " ${normalize(question)} "
        return indexed.mapNotNull { entry ->
            var score = 0
            for ((needle, weight) in entry.normalizedTokens) {
                if (q.contains(needle)) score += weight
            }
            if (score > 0) entry.card to score else null
        }.sortedByDescending { it.second }.take(limit).map { it.first }
    }

    companion object {
        private val json = Json { ignoreUnknownKeys = true }
        private val ACCENT_RE = Regex("\\p{M}+")
        private val NON_ALNUM_RE = Regex("[^a-zñ0-9]+")

        fun parse(text: String): SchoolLibrary =
            SchoolLibrary(json.decodeFromString(LibraryFile.serializer(), text).fichas)

        /** Minúsculas, sin tildes (conserva la ñ) y solo letras, números y espacios. */
        fun normalize(text: String): String {
            val lower = text.lowercase().replace('ñ', '\u0001')
            val noAccents = Normalizer.normalize(lower, Normalizer.Form.NFD).replace(ACCENT_RE, "")
            return noAccents.replace('\u0001', 'ñ')
                .replace(NON_ALNUM_RE, " ")
                .trim()
        }
    }
}
