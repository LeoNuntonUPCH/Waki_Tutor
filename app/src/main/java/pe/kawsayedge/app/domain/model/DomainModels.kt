package pe.kawsayedge.app.domain.model

data class RuralContext(
    val codigoModular: String,
    val nombreIE: String,
    val ugel: String,
    val departamento: String,
    val provincia: String,
    val distrito: String,
    val nivelEducativo: String,
    val ruralidad: String,
    val lenguaOriginaria: String,
    val brechaConectividadPct: Double,
    val estadoConectividad: String,
    val estudiantes: Int
)

data class StudentProfile(
    val selectedSchool: RuralContext,
    val preferredGrade: String = selectedSchool.nivelEducativo,
    val useOledPowerSave: Boolean = false
)

data class QuizItem(
    val id: Long = 0,
    val subject: String,
    val gradeLevel: String,
    val question: String,
    val options: List<String>,
    val correctIndex: Int,
    val explanation: String,
    /** Nivel de dificultad: 1 fácil, 2 media, 3 difícil. */
    val difficulty: Int = 1
)

data class ReadingSummary(
    val title: String,
    val summaryBullets: String,
    val glossary: String
)

data class EdgeTelemetry(
    val freeRamMb: Long,
    val batteryPct: Int,
    val isLowPowerMode: Boolean,
    val modelAvailable: Boolean,
    val modelLabel: String,
    val lastTokensPerSec: Float
)
