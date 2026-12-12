package pe.kawsayedge.app.ui

/** Monotonic elapsed time includes device sleep and ignores wall-clock changes. */
class ResumeLoadingPolicy {
    private var backgroundSince: Long? = null

    fun onBackground(elapsedMillis: Long) {
        if (backgroundSince == null) backgroundSince = elapsedMillis
    }

    fun onForeground(elapsedMillis: Long): Boolean {
        val since = backgroundSince ?: return false
        backgroundSince = null
        return elapsedMillis - since >= MIN_BACKGROUND_MILLIS
    }

    companion object {
        const val MIN_BACKGROUND_MILLIS = 5 * 60 * 1000L
    }
}
