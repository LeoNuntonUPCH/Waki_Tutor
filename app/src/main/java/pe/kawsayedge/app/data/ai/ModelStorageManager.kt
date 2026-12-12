package pe.kawsayedge.app.data.ai

import android.content.Context
import android.net.Uri
import android.provider.OpenableColumns
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.File
import java.security.MessageDigest
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ModelStorageManager @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private val supportedNames = listOf(
        "gemma-3-1b-it-int4.task",
        "gemma3-1b-it-int4.task",
        "gemma-3-270m-it-int4.task",
        "gemma.task",
        "gemma.litertlm"
    )

    fun findLocalModelFile(): File? {
        val searchDirs = listOf(
            context.filesDir,
            File("/data/local/tmp/llm")
        )
        for (dir in searchDirs) {
            if (!dir.exists() || !dir.isDirectory) continue
            for (name in supportedNames) {
                val candidate = File(dir, name)
                if (candidate.exists() && candidate.canRead() && candidate.length() > 1024L) {
                    return candidate
                }
            }
            val anyEdgeFile = dir.listFiles()?.firstOrNull { f ->
                f.isFile && f.canRead() && (f.extension == "task" || f.extension == "litertlm")
            }
            if (anyEdgeFile != null) return anyEdgeFile
        }
        return null
    }

    suspend fun computeSha256(file: File): String = withContext(Dispatchers.IO) {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buffer = ByteArray(8192)
            var read = input.read(buffer)
            while (read > 0) {
                digest.update(buffer, 0, read)
                read = input.read(buffer)
            }
        }
        digest.digest().joinToString("") { "%02x".format(it) }
    }

    /**
     * Copia el modelo elegido por el usuario a la memoria interna de la app.
     * Conserva la extensión (.task o .litertlm) y copia primero a un archivo temporal,
     * para no dejar un modelo a medias si la copia falla.
     */
    suspend fun importModelFromUri(sourceUri: Uri): Result<File> =
        withContext(Dispatchers.IO) {
            runCatching {
                val displayName = context.contentResolver
                    .query(sourceUri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                    ?.use { c -> if (c.moveToFirst()) c.getString(0) else null }
                    .orEmpty()
                val targetName = if (displayName.endsWith(".litertlm", ignoreCase = true)) "gemma.litertlm" else "gemma.task"
                val tmp = File(context.filesDir, "$targetName.part")
                context.contentResolver.openInputStream(sourceUri)?.use { input ->
                    tmp.outputStream().use { output -> input.copyTo(output) }
                } ?: error("No se pudo abrir el archivo seleccionado")
                val dest = File(context.filesDir, targetName)
                if (dest.exists()) dest.delete()
                check(tmp.renameTo(dest)) { "No se pudo guardar el modelo" }
                dest
            }
        }
}
