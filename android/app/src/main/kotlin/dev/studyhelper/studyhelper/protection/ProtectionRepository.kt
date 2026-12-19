package dev.studyhelper.studyhelper.protection

import android.content.Context
import android.text.format.DateFormat
import dev.studyhelper.studyhelper.data.EngineStore

class ProtectionRepository(context: Context) {

    private val store = EngineStore.getInstance(context)
    private val clockSource = AndroidClockSource(context)
    private val trustedClock = TrustedClock(clockSource)
    private val stateMachine = ProtectionStateMachine()
    val pinManager = PinManager(context)

    fun verifyPin(pin: String): Boolean = pinManager.verifyPin(pin)

    @Synchronized
    fun loadAndCheckpoint(markTimeChanged: Boolean = false): Pair<ProtectionRecord, TrustedClockSnapshot> {
        val (rec, rawSnap) = readRaw()
        val snap = if (rawSnap.lastCheckpointWallMs == 0L) {
            trustedClock.initialize()
        } else if (markTimeChanged) {
            trustedClock.markTimeChanged(rawSnap)
        } else {
            rawSnap
        }

        val cp = trustedClock.checkpoint(snap)
        if (cp.clockTamperDetected) {
            appendLog("clock", "Wall clock change or reboot jump detected; trusted clock preserved.")
        }
        val outcome = stateMachine.evaluate(rec, cp.snapshot.trustedElapsedMs)
        if (outcome.enteredUnlockWindow) {
            appendLog("tamper", "30-day cooling-off complete. 48-hour unlock window opened.")
        } else if (outcome.autoRelocked) {
            appendLog("tamper", "48-hour unlock window expired. Returned to Protected.")
        }
        writeRaw(outcome.record, cp.snapshot)
        return Pair(outcome.record, cp.snapshot)
    }

    @Synchronized
    fun enableProtection(pin: String): ProtectionRecord {
        pinManager.setPin(pin)
        val (rec, snap) = loadAndCheckpoint()
        val updated = stateMachine.enableProtection(rec)
        writeRaw(updated, snap)
        appendLog("tamper", "Protection Mode enabled (30-day cooling-off active).")
        return updated
    }

    @Synchronized
    fun requestDisable(pin: String, phrase: String): Boolean {
        if (!pinManager.verifyPin(pin)) return false
        if (!phrase.trim().equals(ProtectionStateMachine.COMMITMENT_PHRASE, ignoreCase = true)) {
            return false
        }
        val (rec, snap) = loadAndCheckpoint()
        val updated = stateMachine.requestDisable(rec, snap.trustedElapsedMs)
        writeRaw(updated, snap)
        appendLog("tamper", "30-day disable request filed.")
        return true
    }

    @Synchronized
    fun requestPinReset(phrase: String): Boolean {
        if (!phrase.trim().equals(ProtectionStateMachine.COMMITMENT_PHRASE, ignoreCase = true)) {
            return false
        }
        val (rec, snap) = loadAndCheckpoint()
        val updated = stateMachine.requestDisable(rec, snap.trustedElapsedMs)
        writeRaw(updated, snap)
        appendLog("tamper", "30-day PIN reset & disable request filed.")
        return true
    }

    @Synchronized
    fun cancelRequest(): ProtectionRecord {
        val (rec, snap) = loadAndCheckpoint()
        val updated = stateMachine.cancelRequest(rec)
        writeRaw(updated, snap)
        appendLog("tamper", "Disable request cancelled; protection restored.")
        return updated
    }

    @Synchronized
    fun completeDisable(pin: String): Boolean {
        if (pinManager.hasPin() && !pinManager.verifyPin(pin)) return false
        val (rec, snap) = loadAndCheckpoint()
        if (rec.status != ProtectionStatus.UNLOCK_WINDOW) return false
        val updated = stateMachine.completeDisable(rec)
        writeRaw(updated, snap)
        pinManager.clearPin()
        appendLog("tamper", "Protection disabled during unlock window.")
        return true
    }

    fun appendLog(kind: String, message: String) {
        store.appendAuditLog(kind, message)
    }

    fun getLogs(kind: String, limit: Int = 25): List<String> {
        return store.getAuditLogs(kind, limit).map { entry ->
            val ts = DateFormat.format("MMM d, h:mm a", entry.createdAtMs)
            "$ts — ${entry.message}"
        }
    }

    private fun readRaw(): Pair<ProtectionRecord, TrustedClockSnapshot> {
        return store.getProtectionRaw() ?: Pair(
            ProtectionRecord(ProtectionStatus.UNPROTECTED, 0L, 0L),
            trustedClock.initialize(),
        )
    }

    private fun writeRaw(rec: ProtectionRecord, snap: TrustedClockSnapshot) {
        store.saveProtectionRaw(rec, snap)
    }
}
