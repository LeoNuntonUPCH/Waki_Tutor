package pe.kawsayedge.app.data.learning

import android.content.Context
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import pe.kawsayedge.app.domain.route.StudyRoute
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import javax.inject.Inject
import javax.inject.Singleton

/** Avance de la Ruta por grado: cuántas paradas se aprobaron y cuántas estrellas tiene cada una. */
data class GradeProgress(
    val completed: Int = 0,
    val stars: Map<Int, Int> = emptyMap()
) {
    val totalStars: Int get() = stars.values.sum()
}

/** Resumen global del registro y avance del estudiante (100% offline en el dispositivo). */
data class StudentProgressSummary(
    val studentName: String = "",
    val totalCompletedStops: Int = 0,
    val totalStopsAllGrades: Int = 6 * StudyRoute.nodesFor(1).size,
    val totalStars: Int = 0,
    val maxStarsAllGrades: Int = 6 * StudyRoute.nodesFor(1).size * 3,
    val totalCorrectAnswers: Int = 0,
    val totalAnsweredQuestions: Int = 0,
    val completedLessonsCount: Int = 0,
    val bonusChallengesWon: Int = 0,
    val studyStreakDays: Int = 0,
    val lastStudyDate: String = ""
) {
    val accuracyPercent: Int
        get() = if (totalAnsweredQuestions <= 0) 0
        else ((totalCorrectAnswers * 100f) / totalAnsweredQuestions).toInt().coerceIn(0, 100)
}

@Singleton
class RouteProgressStore @Inject constructor(
    @ApplicationContext context: Context
) {
    private val prefs = context.getSharedPreferences("kawsay_ruta", Context.MODE_PRIVATE)
    private val _progress = MutableStateFlow((1..6).associateWith { read(it) })
    val progress: StateFlow<Map<Int, GradeProgress>> = _progress.asStateFlow()

    private val _summary = MutableStateFlow(buildSummary(_progress.value))
    val summary: StateFlow<StudentProgressSummary> = _summary.asStateFlow()

    var lastGrade: Int?
        get() = prefs.getInt("last_grade", 0).takeIf { it in 1..6 }
        set(value) { prefs.edit().putInt("last_grade", value ?: 0).apply() }

    fun setStudentName(name: String) {
        val clean = name.trim().take(40)
        prefs.edit().putString(KEY_STUDENT_NAME, clean).apply()
        refreshSummary()
    }

    /** Registra cada respuesta contestada en Retos para el seguimiento de precisión y racha diaria. */
    fun recordQuizAnswer(isCorrect: Boolean) {
        val answered = prefs.getInt(KEY_TOTAL_ANSWERED, 0) + 1
        val correct = prefs.getInt(KEY_TOTAL_CORRECT, 0) + if (isCorrect) 1 else 0
        val (streak, today) = computeUpdatedStreak()
        prefs.edit()
            .putInt(KEY_TOTAL_ANSWERED, answered)
            .putInt(KEY_TOTAL_CORRECT, correct)
            .putInt(KEY_STREAK_DAYS, streak)
            .putString(KEY_LAST_STUDY_DATE, today)
            .apply()
        refreshSummary()
    }

    /** Guarda el resultado de una parada. Solo avanza la ruta si se aprobó la parada actual. */
    fun saveResult(
        grade: Int,
        nodeIndex: Int,
        stars: Int,
        passed: Boolean,
        correctInLesson: Int = 0,
        totalInLesson: Int = 0
    ) {
        val maxNodes = StudyRoute.nodesFor(grade).size
        val current = _progress.value[grade] ?: GradeProgress()
        val bestStars = maxOf(current.stars[nodeIndex] ?: 0, stars)
        val newStars = if (bestStars > 0) current.stars + (nodeIndex to bestStars) else current.stars
        val newCompleted = if (passed && nodeIndex == current.completed) {
            (current.completed + 1).coerceAtMost(maxNodes)
        } else {
            current.completed.coerceAtMost(maxNodes)
        }
        val updated = GradeProgress(newCompleted, newStars)

        val answered = prefs.getInt(KEY_TOTAL_ANSWERED, 0) + totalInLesson.coerceAtLeast(0)
        val correct = prefs.getInt(KEY_TOTAL_CORRECT, 0) + correctInLesson.coerceAtLeast(0)
        val lessons = prefs.getInt(KEY_COMPLETED_LESSONS, 0) + if (passed) 1 else 0
        val (streak, today) = computeUpdatedStreak()

        prefs.edit()
            .putInt("g${grade}_completed", updated.completed)
            .putString("g${grade}_stars", updated.stars.entries.joinToString(",") { "${it.key}:${it.value}" })
            .putInt(KEY_TOTAL_ANSWERED, answered)
            .putInt(KEY_TOTAL_CORRECT, correct)
            .putInt(KEY_COMPLETED_LESSONS, lessons)
            .putInt(KEY_STREAK_DAYS, streak)
            .putString(KEY_LAST_STUDY_DATE, today)
            .apply()
        _progress.value = _progress.value + (grade to updated)
        refreshSummary()
    }

    /** Registra un "Nuevo Reto" (fuera de la ruta) sin alterar el índice lineal de paradas. */
    fun recordBonusChallenge(passed: Boolean, correctInLesson: Int, totalInLesson: Int) {
        val answered = prefs.getInt(KEY_TOTAL_ANSWERED, 0) + totalInLesson.coerceAtLeast(0)
        val correct = prefs.getInt(KEY_TOTAL_CORRECT, 0) + correctInLesson.coerceAtLeast(0)
        val bonusWon = prefs.getInt(KEY_BONUS_WON, 0) + if (passed) 1 else 0
        val (streak, today) = computeUpdatedStreak()
        prefs.edit()
            .putInt(KEY_TOTAL_ANSWERED, answered)
            .putInt(KEY_TOTAL_CORRECT, correct)
            .putInt(KEY_BONUS_WON, bonusWon)
            .putInt(KEY_STREAK_DAYS, streak)
            .putString(KEY_LAST_STUDY_DATE, today)
            .apply()
        refreshSummary()
    }

    fun reset(grade: Int) {
        prefs.edit().remove("g${grade}_completed").remove("g${grade}_stars").apply()
        _progress.value = _progress.value + (grade to GradeProgress())
        refreshSummary()
    }

    fun resetAllProgress() {
        val editor = prefs.edit()
        for (g in 1..6) {
            editor.remove("g${g}_completed").remove("g${g}_stars")
        }
        editor.remove(KEY_TOTAL_ANSWERED)
            .remove(KEY_TOTAL_CORRECT)
            .remove(KEY_COMPLETED_LESSONS)
            .remove(KEY_BONUS_WON)
            .remove(KEY_STREAK_DAYS)
            .remove(KEY_LAST_STUDY_DATE)
            .apply()
        _progress.value = (1..6).associateWith { GradeProgress() }
        refreshSummary()
    }

    private fun refreshSummary() {
        _summary.value = buildSummary(_progress.value)
    }

    private fun buildSummary(map: Map<Int, GradeProgress>): StudentProgressSummary {
        val stopsPerGrade = StudyRoute.nodesFor(1).size
        return StudentProgressSummary(
            studentName = prefs.getString(KEY_STUDENT_NAME, "").orEmpty(),
            totalCompletedStops = map.values.sumOf { it.completed.coerceAtMost(stopsPerGrade) },
            totalStopsAllGrades = 6 * stopsPerGrade,
            totalStars = map.values.sumOf { it.totalStars },
            maxStarsAllGrades = 6 * stopsPerGrade * 3,
            totalCorrectAnswers = prefs.getInt(KEY_TOTAL_CORRECT, 0),
            totalAnsweredQuestions = prefs.getInt(KEY_TOTAL_ANSWERED, 0),
            completedLessonsCount = prefs.getInt(KEY_COMPLETED_LESSONS, 0),
            bonusChallengesWon = prefs.getInt(KEY_BONUS_WON, 0),
            studyStreakDays = prefs.getInt(KEY_STREAK_DAYS, 0),
            lastStudyDate = prefs.getString(KEY_LAST_STUDY_DATE, "").orEmpty()
        )
    }

    private fun computeUpdatedStreak(): Pair<Int, String> {
        val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US)
        val cal = Calendar.getInstance()
        val today = fmt.format(cal.time)
        val lastDate = prefs.getString(KEY_LAST_STUDY_DATE, "").orEmpty()
        val currentStreak = prefs.getInt(KEY_STREAK_DAYS, 0)
        if (lastDate == today) return currentStreak.coerceAtLeast(1) to today
        cal.add(Calendar.DAY_OF_YEAR, -1)
        val yesterday = fmt.format(cal.time)
        val nextStreak = if (lastDate == yesterday) currentStreak + 1 else 1
        return nextStreak to today
    }

    private fun read(grade: Int): GradeProgress {
        val stars = prefs.getString("g${grade}_stars", "").orEmpty()
            .split(',')
            .mapNotNull { pair ->
                val (k, v) = pair.split(':').takeIf { it.size == 2 } ?: return@mapNotNull null
                val key = k.toIntOrNull() ?: return@mapNotNull null
                val value = v.toIntOrNull() ?: return@mapNotNull null
                key to value
            }.toMap()
        return GradeProgress(prefs.getInt("g${grade}_completed", 0), stars)
    }

    private companion object {
        const val KEY_STUDENT_NAME = "student_name"
        const val KEY_TOTAL_ANSWERED = "total_answered"
        const val KEY_TOTAL_CORRECT = "total_correct"
        const val KEY_COMPLETED_LESSONS = "completed_lessons"
        const val KEY_BONUS_WON = "bonus_challenges_won"
        const val KEY_STREAK_DAYS = "study_streak_days"
        const val KEY_LAST_STUDY_DATE = "last_study_date"
    }
}
