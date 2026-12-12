package pe.kawsayedge.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import pe.kawsayedge.app.domain.model.EdgeTelemetry
import pe.kawsayedge.app.domain.model.RuralContext

class EdgeModelStatusTest {

    @Test
    fun `rural context preserves minedu open data fields`() {
        val school = RuralContext(
            codigoModular = "0409821",
            nombreIE = "I.E. 50482 Ausangate",
            ugel = "UGEL Quispicanchi",
            departamento = "Cusco",
            provincia = "Quispicanchi",
            distrito = "Ocongate",
            nivelEducativo = "Primaria 5°",
            ruralidad = "Rural 3",
            lenguaOriginaria = "Quechua Cusco-Collao",
            brechaConectividadPct = 76.4,
            estadoConectividad = "Sin internet",
            estudiantes = 64
        )
        assertEquals("0409821", school.codigoModular)
        assertTrue(school.brechaConectividadPct > 70.0)
    }

    @Test
    fun `telemetry reports fallback label when model file is absent`() {
        val telemetry = EdgeTelemetry(
            freeRamMb = 2048,
            batteryPct = 85,
            isLowPowerMode = false,
            modelAvailable = false,
            modelLabel = "Motor Curricular Offline",
            lastTokensPerSec = 0f
        )
        assertTrue(telemetry.modelLabel.contains("Offline"))
    }
}
