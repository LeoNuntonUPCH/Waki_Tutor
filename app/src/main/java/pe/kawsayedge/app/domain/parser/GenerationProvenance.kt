package pe.kawsayedge.app.domain.parser

import java.util.concurrent.atomic.AtomicBoolean

/** Per-request source tracking, including native callbacks and fallback after partial output. */
class GenerationProvenance {
    private val receivedModelText = AtomicBoolean(false)
    private val usedFallback = AtomicBoolean(false)

    val modelUsed: Boolean get() = receivedModelText.get() && !usedFallback.get()

    fun recordModelChunk(text: String) {
        if (text.isNotBlank()) receivedModelText.set(true)
    }

    fun recordFallback() { usedFallback.set(true) }
}
