package dev.studyhelper.studyhelper.service

import android.accessibilityservice.AccessibilityService
import android.util.Log
import android.view.accessibility.AccessibilityEvent

/**
 * Foreground-package detector & Settings Guard.
 *
 * Privacy invariant: `canRetrieveWindowContent="false"` in XML config.
 * This service ONLY reads `event.packageName` and `event.className` on
 * `TYPE_WINDOW_STATE_CHANGED`. It never reads or stores screen text.
 */
class StudyHelperAccessibilityService : AccessibilityService() {

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.i(TAG, "StudyHelperAccessibilityService connected")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }
        val pkg = event.packageName?.toString() ?: return
        // Milestone 4+ will dispatch foreground package changes to the native blocking engine.
        Log.v(TAG, "Foreground window: $pkg")
    }

    override fun onInterrupt() {
        Log.w(TAG, "StudyHelperAccessibilityService interrupted")
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
    }
}
