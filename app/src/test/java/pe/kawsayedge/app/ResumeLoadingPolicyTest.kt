package pe.kawsayedge.app

import org.junit.Assert.*
import org.junit.Test
import pe.kawsayedge.app.ui.ResumeLoadingPolicy

class ResumeLoadingPolicyTest {
    @Test fun quickSwitchesDoNotShowLoading() {
        for (duration in listOf(5000L, 10000L, 299999L)) {
            val policy = ResumeLoadingPolicy()
            policy.onBackground(100L)
            assertFalse(policy.onForeground(100L + duration))
        }
    }
    @Test fun longSuspensionShowsLoadingOnce() {
        val policy = ResumeLoadingPolicy()
        policy.onBackground(100L)
        assertTrue(policy.onForeground(300100L))
        assertFalse(policy.onForeground(300200L))
    }
    @Test fun coldLaunchUsesItsOwnSplash() {
        assertFalse(ResumeLoadingPolicy().onForeground(900000L))
    }
    @Test fun shortAbsencesAreNotAccumulated() {
        val policy = ResumeLoadingPolicy()
        repeat(60) {
            val start = it * 12000L
            policy.onBackground(start)
            assertFalse(policy.onForeground(start + 10000L))
        }
    }
}
