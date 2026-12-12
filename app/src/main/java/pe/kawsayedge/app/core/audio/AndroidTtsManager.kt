package pe.kawsayedge.app.core.audio

import android.content.Context
import android.speech.tts.TextToSpeech
import dagger.hilt.android.qualifiers.ApplicationContext
import java.util.Locale
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Motor de síntesis de voz 100% offline usando Android TextToSpeech nativo.
 */
@Singleton
class AndroidTtsManager @Inject constructor(
    @ApplicationContext context: Context
) {
    private var tts: TextToSpeech? = null
    private var isReady = false

    init {
        tts = TextToSpeech(context) { status ->
            if (status == TextToSpeech.SUCCESS) {
                val peLocale = Locale("es", "PE")
                val res = tts?.setLanguage(peLocale)
                if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
                    tts?.setLanguage(Locale("es", "ES"))
                }
                tts?.setSpeechRate(0.96f)
                tts?.setPitch(1.08f)
                isReady = true
            }
        }
    }

    fun speak(text: String) {
        if (!isReady) return
        val clean = text.replace(Regex("[\\uD83C-\\uDBFF\\uDC00-\\uDFFF]+"), "").trim()
        if (clean.isNotBlank()) {
            tts?.speak(clean, TextToSpeech.QUEUE_FLUSH, null, "kawsay_tts")
        }
    }

    fun stop() {
        tts?.stop()
    }

    fun shutdown() {
        tts?.stop()
        tts?.shutdown()
        tts = null
    }
}
