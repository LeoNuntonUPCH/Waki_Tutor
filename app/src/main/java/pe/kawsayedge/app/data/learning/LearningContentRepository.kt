package pe.kawsayedge.app.data.learning

import android.content.Context
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import pe.kawsayedge.app.domain.route.CurriculumBank
import pe.kawsayedge.app.domain.translator.QuechuaDictionary
import pe.kawsayedge.app.domain.tutor.SchoolLibrary
import javax.inject.Inject
import javax.inject.Singleton

/** Carga (una sola vez) el banco de preguntas de la Ruta y el diccionario quechua desde assets. */
@Singleton
class LearningContentRepository @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private val lock = Mutex()
    private var bank: CurriculumBank? = null
    private var dictionary: QuechuaDictionary? = null
    private var library: SchoolLibrary? = null

    suspend fun curriculum(): CurriculumBank = lock.withLock {
        bank ?: withContext(Dispatchers.IO) {
            CurriculumBank.parse(readAsset("curriculum/ruta_primaria.json"))
        }.also { bank = it }
    }

    suspend fun quechuaDictionary(): QuechuaDictionary = lock.withLock {
        dictionary ?: withContext(Dispatchers.IO) {
            QuechuaDictionary.parseTsv(readAsset("diccionario/quechua_es.tsv"))
        }.also { dictionary = it }
    }

    /** Biblioteca escolar verificada que usa el Tutor para no inventar datos. */
    suspend fun schoolLibrary(): SchoolLibrary = lock.withLock {
        library ?: withContext(Dispatchers.IO) {
            SchoolLibrary.parse(readAsset("biblioteca/fichas.json"))
        }.also { library = it }
    }

    private fun readAsset(path: String): String =
        context.assets.open(path).bufferedReader(Charsets.UTF_8).use { it.readText() }
}
