package pe.kawsayedge.app.data.ai

import android.content.Context
import com.google.mediapipe.tasks.genai.llminference.LlmInference
import com.google.mediapipe.tasks.genai.llminference.LlmInferenceSession
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOn
import kotlinx.coroutines.flow.takeWhile
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import pe.kawsayedge.app.domain.parser.GenerationProvenance
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Única instancia de Gemma (INT4) para toda la app, usando MediaPipe LlmInference.
 *
 * Optimizaciones de tiempo de respuesta:
 * - Ventana optimizada (`MAX_CONTEXT_TOKENS = 768`, `topK = 32`) para menor KV-cache en 4 GB RAM.
 * - Reutilización de [LlmInferenceSession] por clave de conversación (`sessionKey`) para evitar
 *   re-procesar el system prompt en turnos consecutivos del Tutor (reduce el tiempo al primer token).
 * - Recorte de prompt en una sola pasada proporcional (evita llamadas JNI repetidas a `sizeInTokens`).
 * - Un [Mutex] garantiza una sola generación simultánea con timeout acotado al cancelar.
 */
@Singleton
class GemmaInferenceEngine @Inject constructor(
    @ApplicationContext private val context: Context,
    private val modelStorage: ModelStorageManager
) {
    @Volatile
    private var llmInference: LlmInference? = null
    private val initLock = Mutex()
    private val generationLock = Mutex()

    // Sesión reutilizable para turnos consecutivos del mismo contexto (escuela + materia).
    private var cachedSession: LlmInferenceSession? = null
    private var cachedSessionKey: String? = null
    private var cachedSessionTokens: Int = 0

    companion object {
        const val MAX_CONTEXT_TOKENS = 768
        /** Tokens máximos del prompt; el resto queda reservado para la respuesta. */
        const val SAFE_PROMPT_BUDGET = 480
        /** Margen mínimo libre para reutilizar una sesión sin riesgo de desbordar contexto. */
        private const val REUSE_RESERVE_TOKENS = 220
        /** Tiempo máximo de espera para detener una generación cancelada antes de liberar el candado. */
        private const val GENERATION_STOP_TIMEOUT_MS = 8_000L
    }

    /** Revisa archivos en disco: llamar fuera del hilo principal (o usar [hasModel]). */
    fun isModelAvailable(): Boolean = llmInference != null || modelStorage.findLocalModelFile() != null

    /** Igual que [isModelAvailable], pero siempre en segundo plano para no trabar la pantalla. */
    suspend fun hasModel(): Boolean = withContext(Dispatchers.IO) { isModelAvailable() }

    /** Carga el modelo una sola vez. Es seguro llamarlo desde varios lugares a la vez. */
    suspend fun ensureInitialized(): Boolean = withContext(Dispatchers.IO) {
        llmInference?.let { return@withContext true }
        initLock.withLock {
            if (llmInference != null) return@withLock true
            val modelFile = modelStorage.findLocalModelFile() ?: return@withLock false
            runCatching {
                val options = LlmInference.LlmInferenceOptions.builder()
                    .setModelPath(modelFile.absolutePath)
                    .setMaxTokens(MAX_CONTEXT_TOKENS)
                    .build()
                llmInference = LlmInference.createFromOptions(context, options)
                true
            }.getOrDefault(false)
        }
    }

    /** Cuenta tokens sin crear sesiones. Si el modelo no está cargado, usa estimación lineal rápida. */
    fun estimateTokens(text: String): Int =
        runCatching { llmInference?.sizeInTokens(text) }.getOrNull()
            ?: (text.length / 4).coerceAtLeast(1)

    private fun newSession(engine: LlmInference, temperature: Float): LlmInferenceSession {
        val sessionOptions = LlmInferenceSession.LlmInferenceSessionOptions.builder()
            .setTemperature(temperature)
            .setTopK(32)
            .build()
        return LlmInferenceSession.createFromOptions(engine, sessionOptions)
    }

    /**
     * Recorta el prompt en una sola pasada proporcional si excede [budget] tokens,
     * evitando múltiples llamadas JNI en bucle al tokenizador nativo.
     */
    private fun fitPrompt(prompt: String, budget: Int = SAFE_PROMPT_BUDGET): String {
        val tokens = estimateTokens(prompt)
        if (tokens <= budget || prompt.length <= 200) return prompt
        val ratio = (budget.toFloat() / tokens.toFloat()) * 0.92f
        val cutLen = (prompt.length * ratio).toInt().coerceAtLeast(200)
        return prompt.take(cutLen)
    }

    /** Cierra la sesión reutilizable (p. ej. al limpiar el chat o cambiar de escuela/materia). */
    fun resetSession() {
        runCatching { cachedSession?.close() }
        cachedSession = null
        cachedSessionKey = null
        cachedSessionTokens = 0
    }

    /**
     * Transmite la respuesta en partes. Si se pasa [sessionKey] y [followUpPrompt],
     * los turnos siguientes reutilizan la sesión activa sin re-procesar el system prompt.
     */
    fun streamPrompt(
        prompt: String,
        fallbackResponse: String,
        temperature: Float = 0.7f,
        sessionKey: String? = null,
        followUpPrompt: String? = null,
        provenance: GenerationProvenance = GenerationProvenance()
    ): Flow<String> = flow {
        if (!isModelAvailable()) {
            provenance.recordFallback()
            emitAll(streamSimulatedFallback(fallbackResponse))
        } else emitAll(streamFromModel(prompt, fallbackResponse, temperature, sessionKey, followUpPrompt, provenance))
    }.flowOn(Dispatchers.IO)

    private fun streamFromModel(
        prompt: String,
        fallbackResponse: String,
        temperature: Float,
        sessionKey: String?,
        followUpPrompt: String?,
        provenance: GenerationProvenance
    ): Flow<String> {
        return callbackFlow {
            generationLock.lock()
            var activeSession: LlmInferenceSession? = null
            var isReusable = false
            var cancelledMidway = false
            val generationDone = CompletableDeferred<Unit>()
            try {
                val engine = if (ensureInitialized()) llmInference else null

                if (engine != null) {
                    val canReuse = sessionKey != null &&
                        followUpPrompt != null &&
                        cachedSession != null &&
                        cachedSessionKey == sessionKey &&
                        (cachedSessionTokens + estimateTokens(followUpPrompt)) < (MAX_CONTEXT_TOKENS - REUSE_RESERVE_TOKENS)

                    if (canReuse) {
                        activeSession = cachedSession
                        isReusable = true
                    } else {
                        resetSession()
                        activeSession = runCatching { newSession(engine, temperature) }.getOrNull()
                        if (activeSession != null && sessionKey != null) {
                            cachedSession = activeSession
                            cachedSessionKey = sessionKey
                            cachedSessionTokens = 0
                            isReusable = true
                        }
                    }
                }

                if (activeSession == null) {
                    provenance.recordFallback()
                    generationDone.complete(Unit)
                    fallbackResponse.split(" ").forEach { word ->
                        trySend("$word ")
                        delay(14)
                    }
                    close()
                } else {
                    val queryToSend = if (isReusable && cachedSessionTokens > 0 && followUpPrompt != null) {
                        fitPrompt(followUpPrompt, (MAX_CONTEXT_TOKENS - cachedSessionTokens - REUSE_RESERVE_TOKENS).coerceAtLeast(120))
                    } else {
                        fitPrompt(prompt)
                    }
                    val promptTokens = estimateTokens(queryToSend)
                    val outputChars = StringBuilder()

                    val started = runCatching {
                        activeSession.addQueryChunk(queryToSend)
                        activeSession.generateResponseAsync { partialResult, done ->
                            if (partialResult != null) {
                                provenance.recordModelChunk(partialResult)
                                outputChars.append(partialResult)
                                trySend(partialResult)
                            }
                            if (done) {
                                if (isReusable) {
                                    cachedSessionTokens += promptTokens + (outputChars.length / 4).coerceAtLeast(1)
                                }
                                generationDone.complete(Unit)
                                close()
                            }
                        }
                    }
                    if (started.isFailure) {
                        provenance.recordFallback()
                        resetSession()
                        generationDone.complete(Unit)
                        trySend(fallbackResponse)
                        close()
                    }
                }
                awaitClose()
            } finally {
                withContext(NonCancellable) {
                    if (!generationDone.isCompleted) {
                        cancelledMidway = true
                        runCatching { activeSession?.cancelGenerateResponseAsync() }
                        withTimeoutOrNull(GENERATION_STOP_TIMEOUT_MS) { generationDone.await() }
                    }
                    // Si se canceló a medias o no es una sesión reutilizable, la cerramos limpiamente.
                    if (!isReusable || cancelledMidway) {
                        if (activeSession === cachedSession) {
                            resetSession()
                        } else {
                            runCatching { activeSession?.close() }
                        }
                    }
                    generationLock.unlock()
                }
            }
        }.flowOn(Dispatchers.IO)
    }

    /** Genera el texto completo (sin streaming). Útil para Retos y Lecturas. */
    suspend fun generateText(
        prompt: String,
        fallbackResponse: String,
        temperature: Float = 0.6f,
        stopWhen: (CharSequence) -> Boolean = { false },
        provenance: GenerationProvenance = GenerationProvenance()
    ): String {
        val sb = StringBuilder()
        try {
            streamPrompt(prompt, fallbackResponse, temperature, provenance = provenance)
                .takeWhile { sb.append(it); !stopWhen(sb) }
                .collect()
        } catch (e: CancellationException) {
            throw e
        } catch (_: Exception) {
            provenance.recordFallback()
            // Engine failure: do not label partial or fallback output as model success.
        }
        return sb.toString().trim().ifBlank {
            provenance.recordFallback()
            fallbackResponse
        }
    }

    private fun streamSimulatedFallback(text: String): Flow<String> = flow {
        for (token in text.split(" ")) {
            emit("$token ")
            delay(14)
        }
    }

    /** Wait for active generation before replacing the on-disk model. */
    suspend fun <T> replaceModel(importModel: suspend () -> T): T = withContext(Dispatchers.IO) {
        generationLock.withLock {
            initLock.withLock {
                release()
                importModel()
            }
        }
    }

    fun release() {
        resetSession()
        llmInference?.close()
        llmInference = null
    }
}
