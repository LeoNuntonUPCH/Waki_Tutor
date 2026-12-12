package pe.kawsayedge.app.data.local

import androidx.room.Database
import androidx.room.RoomDatabase
import pe.kawsayedge.app.data.local.dao.ContextoEscolarDao
import pe.kawsayedge.app.data.local.dao.EstudioOfflineDao
import pe.kawsayedge.app.data.local.entity.ColegioRuralEntity
import pe.kawsayedge.app.data.local.entity.ColegioRuralFtsEntity
import pe.kawsayedge.app.data.local.entity.QuizEntity
import pe.kawsayedge.app.data.local.entity.SummaryEntity
import pe.kawsayedge.app.data.local.entity.TutorSessionEntity

@Database(
    entities = [
        ColegioRuralEntity::class,
        ColegioRuralFtsEntity::class,
        TutorSessionEntity::class,
        QuizEntity::class,
        SummaryEntity::class
    ],
    version = 1,
    exportSchema = false
)
abstract class KawsayDatabase : RoomDatabase() {
    abstract fun contextoEscolarDao(): ContextoEscolarDao
    abstract fun estudioOfflineDao(): EstudioOfflineDao
}
