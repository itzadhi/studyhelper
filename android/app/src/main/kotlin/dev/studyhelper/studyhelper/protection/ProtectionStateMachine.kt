package dev.studyhelper.studyhelper.protection

enum class ProtectionStatus(val raw: Int) {
    UNPROTECTED(0),
    PROTECTED(1),
    REQUESTED(2),
    UNLOCK_WINDOW(3);

    companion object {
        fun ofRaw(raw: Int): ProtectionStatus =
            values().firstOrNull { it.raw == raw } ?: UNPROTECTED
    }
}

data class ProtectionRecord(
    val status: ProtectionStatus,
    val requestStartTrustedMs: Long,
    val unlockWindowStartTrustedMs: Long,
    val coolingOffDurationMs: Long = ProtectionStateMachine.THIRTY_DAYS_MS,
    val unlockWindowDurationMs: Long = ProtectionStateMachine.FORTY_EIGHT_HOURS_MS,
) {
    fun guardsActive(): Boolean =
        status == ProtectionStatus.PROTECTED || status == ProtectionStatus.REQUESTED

    fun requestRemainingMs(trustedElapsedMs: Long): Long {
        if (status != ProtectionStatus.REQUESTED) return 0L
        val elapsed = (trustedElapsedMs - requestStartTrustedMs).coerceAtLeast(0L)
        return (coolingOffDurationMs - elapsed).coerceAtLeast(0L)
    }

    fun unlockWindowRemainingMs(trustedElapsedMs: Long): Long {
        if (status != ProtectionStatus.UNLOCK_WINDOW) return 0L
        val elapsed = (trustedElapsedMs - unlockWindowStartTrustedMs).coerceAtLeast(0L)
        return (unlockWindowDurationMs - elapsed).coerceAtLeast(0L)
    }
}

data class TransitionOutcome(
    val record: ProtectionRecord,
    val enteredUnlockWindow: Boolean = false,
    val autoRelocked: Boolean = false,
)

/**
 * Pure state machine for the 30-day cooling-off unlock flow.
 */
class ProtectionStateMachine {

    fun enableProtection(current: ProtectionRecord): ProtectionRecord {
        return current.copy(
            status = ProtectionStatus.PROTECTED,
            requestStartTrustedMs = 0L,
            unlockWindowStartTrustedMs = 0L,
        )
    }

    fun requestDisable(
        current: ProtectionRecord,
        trustedElapsedMs: Long,
    ): ProtectionRecord {
        if (current.status != ProtectionStatus.PROTECTED) return current
        return current.copy(
            status = ProtectionStatus.REQUESTED,
            requestStartTrustedMs = trustedElapsedMs,
            unlockWindowStartTrustedMs = 0L,
        )
    }

    fun cancelRequest(current: ProtectionRecord): ProtectionRecord {
        if (current.status == ProtectionStatus.UNPROTECTED) return current
        return current.copy(
            status = ProtectionStatus.PROTECTED,
            requestStartTrustedMs = 0L,
            unlockWindowStartTrustedMs = 0L,
        )
    }

    fun evaluate(
        current: ProtectionRecord,
        trustedElapsedMs: Long,
    ): TransitionOutcome {
        return when (current.status) {
            ProtectionStatus.REQUESTED -> {
                if (current.requestRemainingMs(trustedElapsedMs) <= 0L) {
                    TransitionOutcome(
                        record = current.copy(
                            status = ProtectionStatus.UNLOCK_WINDOW,
                            unlockWindowStartTrustedMs = trustedElapsedMs,
                        ),
                        enteredUnlockWindow = true,
                    )
                } else {
                    TransitionOutcome(current)
                }
            }
            ProtectionStatus.UNLOCK_WINDOW -> {
                if (current.unlockWindowRemainingMs(trustedElapsedMs) <= 0L) {
                    TransitionOutcome(
                        record = current.copy(
                            status = ProtectionStatus.PROTECTED,
                            requestStartTrustedMs = 0L,
                            unlockWindowStartTrustedMs = 0L,
                        ),
                        autoRelocked = true,
                    )
                } else {
                    TransitionOutcome(current)
                }
            }
            else -> TransitionOutcome(current)
        }
    }

    fun completeDisable(current: ProtectionRecord): ProtectionRecord {
        if (current.status != ProtectionStatus.UNLOCK_WINDOW) return current
        return current.copy(
            status = ProtectionStatus.UNPROTECTED,
            requestStartTrustedMs = 0L,
            unlockWindowStartTrustedMs = 0L,
        )
    }

    companion object {
        const val THIRTY_DAYS_MS = 30L * 24L * 3600_000L
        const val FORTY_EIGHT_HOURS_MS = 48L * 3600_000L
        const val COMMITMENT_PHRASE = "I COMMIT TO 30 DAYS"
    }
}
