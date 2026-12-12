package pe.kawsayedge.app.ui

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.content.res.ColorStateList
import androidx.core.content.FileProvider
import java.io.File
import kotlinx.coroutines.withContext
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.SystemClock
import android.os.Looper
import android.provider.OpenableColumns
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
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
import pe.kawsayedge.app.domain.parser.GenerationProvenance
import pe.kawsayedge.app.domain.parser.cleanModelText
import pe.kawsayedge.app.domain.parser.keepSingleQuestion
import pe.kawsayedge.app.domain.parser.RunawayGuard
import pe.kawsayedge.app.R

/** Android services shared by the original app and the Flutter migration. */
class FlutterPreviewActivity : FlutterActivity() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val loadingHandler = Handler(Looper.getMainLooper())
    private var appLanguage = "es"
    private var keepSplashOnScreen = true
    private val releaseSplashFallback = Runnable { keepSplashOnScreen = false }
    private val resumeLoadingPolicy = ResumeLoadingPolicy()
    private var backgroundLoadingView: View? = null
    private val hideBackgroundLoading = Runnable {
        backgroundLoadingView?.let { (it.parent as? ViewGroup)?.removeView(it) }
        backgroundLoadingView = null
    }
    private val services by lazy {
        EntryPointAccessors.fromApplication(applicationContext, FlutterEdgeBridgeEntryPoint::class.java)
    }
    private var pendingImport: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        val splash = installSplashScreen()
        splash.setKeepOnScreenCondition { keepSplashOnScreen }
        super.onCreate(savedInstanceState)
        loadingHandler.postDelayed(releaseSplashFallback, 900L)
        splash.setOnExitAnimationListener { splashView ->
            splashView.view.animate()
                .alpha(0f)
                .setDuration(160L)
                .withEndAction { splashView.remove() }
                .start()
        }
    }

    override fun onStop() {
        loadingHandler.removeCallbacks(releaseSplashFallback)
        loadingHandler.removeCallbacks(hideBackgroundLoading)
        hideBackgroundLoading.run()
        if (!isFinishing) resumeLoadingPolicy.onBackground(SystemClock.elapsedRealtime())
        super.onStop()
    }

    override fun onResume() {
        super.onResume()
        if (resumeLoadingPolicy.onForeground(SystemClock.elapsedRealtime())) {
            showBackgroundLoading()
            loadingHandler.removeCallbacks(hideBackgroundLoading)
            loadingHandler.postDelayed(hideBackgroundLoading, 900L)
        }
    }

    private fun showBackgroundLoading() {
        if (backgroundLoadingView != null) return
        val density = resources.displayMetrics.density
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.rgb(22, 58, 43))
            addView(ImageView(context).apply {
                setImageResource(R.drawable.splash_icon)
            }, LinearLayout.LayoutParams((144 * density).toInt(), (144 * density).toInt()))
            addView(TextView(context).apply {
                text = "WasiTutor"
                setTextColor(Color.WHITE)
                textSize = 34f
                setTypeface(typeface, android.graphics.Typeface.BOLD)
                gravity = Gravity.CENTER
            }, LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT).apply {
                topMargin = (10 * density).toInt()
            })
            addView(TextView(context).apply {
                text = if (appLanguage == "qu") "Wasiykipi yachachiq, mana internetniyuq" else "Tu tutor en casa, sin internet"
                setTextColor(Color.rgb(183, 228, 199))
                textSize = 14f
                gravity = Gravity.CENTER
            }, LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT).apply {
                topMargin = (4 * density).toInt()
            })
            addView(ProgressBar(context).apply {
                isIndeterminate = true
                indeterminateTintList = ColorStateList.valueOf(Color.rgb(245, 158, 11))
            }, LinearLayout.LayoutParams((44 * density).toInt(), (44 * density).toInt()).apply {
                topMargin = (22 * density).toInt()
            })
            addView(TextView(context).apply {
                text = if (appLanguage == "qu") "WasiTutorman kutimuspa…" else "Volviendo a WasiTutor…"
                setTextColor(Color.rgb(216, 243, 220))
                textSize = 15f
                gravity = Gravity.CENTER
            }, LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT).apply {
                topMargin = (12 * density).toInt()
            })
        }
        (window.decorView as ViewGroup).addView(content, FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        ))
        backgroundLoadingView = content
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wasitutor/edge")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareResult" -> asyncResult(result) {
                        shareResult(call.arguments as ByteArray)
                        null
                    }
                    "setAppLanguage" -> {
                        appLanguage = if (call.arguments == "qu") "qu" else "es"
                        result.success(null)
                    }
                    "firstScreenReady" -> {
                        loadingHandler.removeCallbacks(releaseSplashFallback)
                        keepSplashOnScreen = false
                        result.success(null)
                    }
                    "modelStatus" -> result.success(modelStatus())
                    "askTutor" -> asyncResult(result) {
                        val args = call.arguments as? Map<*, *> ?: error("Faltan datos de la pregunta")
                        val school = school(args)
                        val question = args.string("question").trim()
                        require(question.isNotEmpty()) { "Escribe una pregunta" }
                        val provenance = GenerationProvenance()
                        val conversationId = args.string("conversationId")
                        require(conversationId.isNotBlank()) { "Falta la conversación del estudiante" }
                        val answer = services.tutor().execute(
                            school, args.string("subject"), question, conversationId, provenance
                        ).toList().joinToString("").trim()
                        mapOf("text" to cleanModelText(keepSingleQuestion(RunawayGuard.trim(answer))),
                            "modelUsed" to provenance.modelUsed,
                            "exact" to provenance.exactAnswer)
                    }
                    "summarizeReading" -> asyncResult(result) {
                        val args = call.arguments as? Map<*, *> ?: error("Faltan datos de lectura")
                        val school = school(args)
                        val raw = args.string("text").trim()
                        require(raw.isNotEmpty()) { "Escribe una lectura" }
                        var modelUsed = false
                        val summary = services.reading().execute(args.string("title"), raw, school) { modelUsed = it }
                        mapOf("title" to summary.title, "bullets" to summary.summaryBullets,
                            "glossary" to summary.glossary, "modelUsed" to modelUsed)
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

    private suspend fun shareResult(png: ByteArray) {
        val file = withContext(Dispatchers.IO) {
            val folder = File(cacheDir, "results").apply { mkdirs() }
            val cutoff = System.currentTimeMillis() - 24L * 60 * 60 * 1000
            folder.listFiles()?.filter { it.lastModified() < cutoff }?.forEach { it.delete() }
            File.createTempFile("result-", ".png", folder).apply { writeBytes(png) }
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.results", file)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = "image/png"
            putExtra(Intent.EXTRA_STREAM, uri)
            clipData = ClipData.newRawUri("WasiTutor", uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(Intent.createChooser(send, null))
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
                services.gemma().replaceModel {
                    services.models().importModelFromUri(uri).getOrThrow()
                }
                modelStatus()
            }.onSuccess { callback.success(it) }
                .onFailure { callback.error("IMPORT_ERROR", it.message ?: "No se pudo importar", null) }
        }
    }

    override fun onDestroy() {
        loadingHandler.removeCallbacks(hideBackgroundLoading)
        hideBackgroundLoading.run()
        pendingImport?.error("CANCELLED", "La importación se interrumpió", null)
        pendingImport = null
        scope.cancel()
        super.onDestroy()
    }

    private fun Map<*, *>.string(key: String) = this[key] as? String ?: ""

    private companion object { const val MODEL_PICKER = 9041 }
}
