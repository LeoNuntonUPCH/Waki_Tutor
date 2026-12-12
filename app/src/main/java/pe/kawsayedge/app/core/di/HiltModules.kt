package pe.kawsayedge.app.core.di

import android.content.Context
import androidx.room.Room
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import pe.kawsayedge.app.data.local.KawsayDatabase
import pe.kawsayedge.app.data.local.dao.ContextoEscolarDao
import pe.kawsayedge.app.data.local.dao.EstudioOfflineDao
import javax.inject.Singleton

/**
 * Solo la base de datos necesita un @Provides.
 * El motor Gemma, la voz, la telemetría, los repositorios y los casos de uso
 * se inyectan con su propio constructor `@Inject` (y los motores son `@Singleton`),
 * así existe una sola instancia del modelo en toda la app.
 */
@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {

    @Provides
    @Singleton
    fun provideDatabase(@ApplicationContext context: Context): KawsayDatabase =
        Room.databaseBuilder(context, KawsayDatabase::class.java, "kawsay_offline.db")
            .createFromAsset("datasets/minedu_brecha_rural.db")
            .fallbackToDestructiveMigration()
            .build()

    @Provides
    fun provideContextoEscolarDao(db: KawsayDatabase): ContextoEscolarDao = db.contextoEscolarDao()

    @Provides
    fun provideEstudioOfflineDao(db: KawsayDatabase): EstudioOfflineDao = db.estudioOfflineDao()
}
