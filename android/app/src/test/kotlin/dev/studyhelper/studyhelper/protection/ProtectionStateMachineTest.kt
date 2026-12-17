package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ProtectionStateMachineTest {

    private val sm = ProtectionStateMachine()

    @Test
    fun `full 30-day request transitions to unlock window and auto-relocks after 48h`() {
        var rec = ProtectionRecord(
            status = ProtectionStatus.UNPROTECTED,
            requestStartTrustedMs = 0L,
            unlockWindowStartTrustedMs = 0L,
        )
        rec = sm.enableProtection(rec)
        assertEquals(ProtectionStatus.PROTECTED, rec.status)
        assertTrue(rec.guardsActive())

        // Request at t = 1_000_000ms
        rec = sm.requestDisable(rec, trustedElapsedMs = 1_000_000L)
        assertEquals(ProtectionStatus.REQUESTED, rec.status)
        assertTrue(rec.guardsActive())

        // At 29 days: still REQUESTED
        val day29 = 1_000_000L + 29L * 24 * 3600_000L
        val midOutcome = sm.evaluate(rec, day29)
        assertEquals(ProtectionStatus.REQUESTED, midOutcome.record.status)
        assertFalse(midOutcome.enteredUnlockWindow)

        // At 30 days: enters UNLOCK_WINDOW (guards relaxed)
        val day30 = 1_000_000L + ProtectionStateMachine.THIRTY_DAYS_MS
        val unlockOutcome = sm.evaluate(rec, day30)
        assertEquals(ProtectionStatus.UNLOCK_WINDOW, unlockOutcome.record.status)
        assertTrue(unlockOutcome.enteredUnlockWindow)
        assertFalse(unlockOutcome.record.guardsActive())

        // After 48h without disabling: auto-relocks to PROTECTED
        val expired = day30 + ProtectionStateMachine.FORTY_EIGHT_HOURS_MS
        val relockOutcome = sm.evaluate(unlockOutcome.record, expired)
        assertEquals(ProtectionStatus.PROTECTED, relockOutcome.record.status)
        assertTrue(relockOutcome.autoRelocked)
        assertTrue(relockOutcome.record.guardsActive())
    }

    @Test
    fun `cancel request works instantly from REQUESTED and UNLOCK_WINDOW`() {
        var rec = ProtectionRecord(
            status = ProtectionStatus.PROTECTED,
            requestStartTrustedMs = 0L,
            unlockWindowStartTrustedMs = 0L,
        )
        rec = sm.requestDisable(rec, 500L)
        assertEquals(ProtectionStatus.REQUESTED, rec.status)

        rec = sm.cancelRequest(rec)
        assertEquals(ProtectionStatus.PROTECTED, rec.status)
        assertEquals(0L, rec.requestStartTrustedMs)
    }

    @Test
    fun `completeDisable only succeeds in UNLOCK_WINDOW`() {
        val protectedRec = ProtectionRecord(
            status = ProtectionStatus.PROTECTED,
            requestStartTrustedMs = 0L,
            unlockWindowStartTrustedMs = 0L,
        )
        assertEquals(ProtectionStatus.PROTECTED, sm.completeDisable(protectedRec).status)

        val unlockRec = protectedRec.copy(status = ProtectionStatus.UNLOCK_WINDOW)
        assertEquals(ProtectionStatus.UNPROTECTED, sm.completeDisable(unlockRec).status)
    }
}
