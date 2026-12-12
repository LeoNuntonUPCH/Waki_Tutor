package pe.kawsayedge.app.ui

import android.app.Activity
import android.content.Intent
import android.provider.OpenableColumns
import dagger.hilt.android.EntryPointAccessors
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch

/** Android services shared by the original app and the Flutter migration. */
class FlutterPreviewActivity : FlutterActivity() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val services by lazy {
        EntryPointAccessors.fromApplication(applicationContext, FlutterEdgeBridgeEntryPoint::class.java)
    }
    private var pendingImport: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wasitutor/edge")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "modelStatus" -> result.success(modelStatus())
                    "askTutor" -> asyncResult(result) {
                        val args = call.arguments as? Map<*, *> ?: error("Faltan datos de la pregunta")
                        val school = school(args)
                        val question = args.string("question").trim()
                        require(question.isNotEmpty()) { "Escribe una pregunta" }
                        val ready = services.gemma().ensureInitialized()
                        val answer = services.tutor().execute(school, args.string("subject"), question)
                            .toList().joinToString("").trim()
                        mapOf("text" to answer, "modelUsed" to ready)
                    }
                    "summarizeReading" -> asyncResult(result) {
                        val args = call.arguments as? Map<*, *> ?: error("Faltan datos de lectura")
                        val school = school(args)
                        val raw = args.string("text").trim()
                        require(raw.isNotEmpty()) { "Escribe una lectura" }
                        val ready = services.gemma().ensureInitialized()
                        val summary = services.reading().execute(args.string("title"), raw, school)
                        mapOf("title" to summary.title, "bullets" to summary.summaryBullets,
                            "glossary" to summary.glossary, "modelUsed" to ready)
                    }
                    "importModel" -> {
                        if (pendingImport != null) result.error("BUSY", "Ya hay una importación en curso", null)
                        else {
                            pendingImport = result
                            startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                type = "*/*"
                                addCategory(Intent.CATEGORY_OPENABLE)
                            }, MODEL_PICKER)
                        }
                    }
                    "speakText" -> {
                        services.speech().speak((call.arguments as? String).orEmpty())
                        result.success(null)
                    }
                    "stopSpeech" -> {
                        services.speech().stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private suspend fun school(args: Map<*, *>) = services.schools()
        .observeSchoolsByDepartment(args.string("department")).first()
        .firstOrNull { it.codigoModular == args.string("schoolCode") }
        ?: error("Selecciona un colegio válido en Inicio")

    private fun modelStatus(): Map<String, Any?> {
        val file = services.models().findLocalModelFile()
        return mapOf("present" to (file != null), "name" to file?.name,
            "bytes" to (file?.length() ?: 0L),
            "supported" to (file?.extension.equals("task", ignoreCase = true)))
    }

    private fun asyncResult(result: MethodChannel.Result, block: suspend () -> Any?) {
        scope.launch {
            runCatching { block() }
                .onSuccess { result.success(it) }
                .onFailure { result.error("EDGE_ERROR", it.message ?: "No se pudo completar", null) }
        }
    }

    @Deprecated("Android document picker callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != MODEL_PICKER) return
        val callback = pendingImport ?: return
        pendingImport = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(null)
            return
        }
        scope.launch {
            runCatching {
                val name = contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                    ?.use { if (it.moveToFirst()) it.getString(0) else null }.orEmpty()
                require(name.endsWith(".task", ignoreCase = true)) {
                    "Selecciona un modelo .task compatible; .litertlm necesita otro motor"
                }
                services.models().importModelFromUri(uri).getOrThrow()
                services.gemma().resetSession()
                modelStatus()
            }.onSuccess { callback.success(it) }
                .onFailure { callback.error("IMPORT_ERROR", it.message ?: "No se pudo importar", null) }
        }
    }

    override fun onDestroy() {
        pendingImport?.error("CANCELLED", "La importación se interrumpió", null)
        pendingImport = null
        scope.cancel()
        super.onDestroy()
    }

    private fun Map<*, *>.string(key: String) = this[key] as? String ?: ""

    private companion object { const val MODEL_PICKER = 9041 }
}
