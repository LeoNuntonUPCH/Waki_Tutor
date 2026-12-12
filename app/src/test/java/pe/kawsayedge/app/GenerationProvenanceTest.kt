package pe.kawsayedge.app

import org.junit.Assert.*
import org.junit.Test
import pe.kawsayedge.app.domain.parser.GenerationProvenance

class GenerationProvenanceTest {
    @Test fun initializationAndEmptyOutputAreNotModelAnswers() {
        val source = GenerationProvenance()
        assertFalse(source.modelUsed)
        source.recordModelChunk("  ")
        assertFalse(source.modelUsed)
    }
    @Test fun fallbackAfterPartialGenerationIsNotModelSuccess() {
        val source = GenerationProvenance()
        source.recordModelChunk("Respuesta")
        assertTrue(source.modelUsed)
        source.recordFallback()
        assertFalse(source.modelUsed)
        source.recordModelChunk("Late callback")
        assertFalse(source.modelUsed)
    }
    @Test fun requestsHaveIndependentProvenance() {
        val first = GenerationProvenance()
        val second = GenerationProvenance()
        first.recordModelChunk("Respuesta")
        second.recordFallback()
        assertTrue(first.modelUsed)
        assertFalse(second.modelUsed)
    }
}
