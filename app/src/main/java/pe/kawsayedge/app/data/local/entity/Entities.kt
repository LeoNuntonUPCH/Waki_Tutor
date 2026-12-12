package pe.kawsayedge.app.data.local.entity

import androidx.room.Entity
import androidx.room.Fts4
import androidx.room.PrimaryKey

@Entity(tableName = "colegios_rurales")
data class ColegioRuralEntity(
    @PrimaryKey val codigoModular: String,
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

@Fts4(contentEntity = ColegioRuralEntity::class)
@Entity(tableName = "colegios_rurales_fts")
data class ColegioRuralFtsEntity(
    val nombreIE: String,
    val ugel: String,
    val departamento: String,
    val distrito: String,
    val lenguaOriginaria: String
)

@Entity(tableName = "tutor_sessions")
data class TutorSessionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val codigoModular: String,
    val subject: String,
    val userPrompt: String,
    val assistantResponse: String,
    val tokensUsed: Int,
    val createdAtEpochMs: Long
)

@Entity(tableName = "quizzes")
data class QuizEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val subject: String,
    val gradeLevel: String,
    val question: String,
    val optionsJson: String,
    val correctIndex: Int,
    val explanation: String
)

@Entity(tableName = "summaries")
data class SummaryEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val title: String,
    val originalLengthChars: Int,
    val summaryText: String,
    val glossaryText: String,
    val createdAtEpochMs: Long
)
