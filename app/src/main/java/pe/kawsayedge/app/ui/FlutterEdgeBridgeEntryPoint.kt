package pe.kawsayedge.app.ui

import dagger.hilt.EntryPoint
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import pe.kawsayedge.app.data.ai.GemmaInferenceEngine
import pe.kawsayedge.app.data.ai.ModelStorageManager
import pe.kawsayedge.app.data.repository.RuralContextRepository
import pe.kawsayedge.app.domain.usecase.GenerateTutorResponseUseCase
import pe.kawsayedge.app.domain.usecase.SummarizeReadingUseCase
import pe.kawsayedge.app.core.audio.AndroidTtsManager

@EntryPoint
@InstallIn(SingletonComponent::class)
interface FlutterEdgeBridgeEntryPoint {
    fun schools(): RuralContextRepository
    fun tutor(): GenerateTutorResponseUseCase
    fun reading(): SummarizeReadingUseCase
    fun models(): ModelStorageManager
    fun gemma(): GemmaInferenceEngine
    fun speech(): AndroidTtsManager
}
