package pe.kawsayedge.app.data.local.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import kotlinx.coroutines.flow.Flow
import pe.kawsayedge.app.data.local.entity.ColegioRuralEntity
import pe.kawsayedge.app.data.local.entity.QuizEntity
import pe.kawsayedge.app.data.local.entity.SummaryEntity
import pe.kawsayedge.app.data.local.entity.TutorSessionEntity

@Dao
interface ContextoEscolarDao {

    @Query("SELECT DISTINCT departamento FROM colegios_rurales ORDER BY departamento ASC")
    fun observeDepartamentos(): Flow<List<String>>

    @Query("SELECT * FROM colegios_rurales WHERE departamento = :departamento ORDER BY nombreIE ASC")
    fun observeByDepartamento(departamento: String): Flow<List<ColegioRuralEntity>>

    @Query(
        """
        SELECT c.* FROM colegios_rurales c
        JOIN colegios_rurales_fts fts ON c.rowid = fts.docid
        WHERE colegios_rurales_fts MATCH :ftsQuery
        ORDER BY c.nombreIE ASC
        """
    )
    fun searchFts(ftsQuery: String): Flow<List<ColegioRuralEntity>>

    @Query("SELECT * FROM colegios_rurales WHERE codigoModular = :codigo LIMIT 1")
    suspend fun getByCodigoModular(codigo: String): ColegioRuralEntity?
}

@Dao
interface EstudioOfflineDao {

    @Query("SELECT * FROM tutor_sessions WHERE codigoModular = :codigo ORDER BY createdAtEpochMs DESC LIMIT 30")
    fun observeSessions(codigo: String): Flow<List<TutorSessionEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertSession(session: TutorSessionEntity)

    @Query("SELECT * FROM quizzes WHERE subject = :subject ORDER BY id DESC LIMIT 10")
    fun observeQuizzesBySubject(subject: String): Flow<List<QuizEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertQuiz(quiz: QuizEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertQuizzes(quizzes: List<QuizEntity>)

    @Query("SELECT * FROM summaries ORDER BY createdAtEpochMs DESC LIMIT 20")
    fun observeSummaries(): Flow<List<SummaryEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertSummary(summary: SummaryEntity)
}
