package dev.studyhelper.studyhelper.protection

import android.content.ContentValues
import android.content.Context
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper

class ProtectionRepository(context: Context) {

    private val dbHelper = EngineDatabaseHelper(context)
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
        val values = ContentValues().apply {
            put("kind", kind)
            put("message", message)
            put("created_at_ms", System.currentTimeMillis())
        }
        dbHelper.writableDatabase.insert("protection_logs", null, values)
    }

    fun getLogs(kind: String, limit: Int = 25): List<String> {
        val list = ArrayList<String>()
        dbHelper.readableDatabase.rawQuery(
            "SELECT message, created_at_ms FROM protection_logs WHERE kind = ? ORDER BY id DESC LIMIT ?",
            arrayOf(kind, limit.toString()),
        ).use { c ->
            while (c.moveToNext()) {
                val msg = c.getString(0)
                val ts = android.text.format.DateFormat.format("MMM d, h:mm a", c.getLong(1))
                list.add("$ts — $msg")
            }
        }
        return list
    }

    private fun readRaw(): Pair<ProtectionRecord, TrustedClockSnapshot> {
        dbHelper.readableDatabase.rawQuery(
            """
            SELECT status, request_start_trusted_ms, unlock_window_start_trusted_ms,
                   trusted_elapsed_ms, last_checkpoint_elapsed_ms, last_checkpoint_wall_ms,
                   last_boot_count, saw_time_change
            FROM protection_state WHERE id = 1
            """.trimIndent(),
            null,
        ).use { c ->
            if (c.moveToFirst()) {
                val rec = ProtectionRecord(
                    status = ProtectionStatus.ofRaw(c.getInt(0)),
                    requestStartTrustedMs = c.getLong(1),
                    unlockWindowStartTrustedMs = c.getLong(2),
                )
                val snap = TrustedClockSnapshot(
                    trustedElapsedMs = c.getLong(3),
                    lastCheckpointElapsedMs = c.getLong(4),
                    lastCheckpointWallMs = c.getLong(5),
                    lastBootCount = c.getInt(6),
                    sawTimeChangeBroadcast = c.getInt(7) == 1,
                )
                return Pair(rec, snap)
            }
        }
        return Pair(
            ProtectionRecord(ProtectionStatus.UNPROTECTED, 0L, 0L),
            trustedClock.initialize(),
        )
    }

    private fun writeRaw(rec: ProtectionRecord, snap: TrustedClockSnapshot) {
        val values = ContentValues().apply {
            put("status", rec.status.raw)
            put("request_start_trusted_ms", rec.requestStartTrustedMs)
            put("unlock_window_start_trusted_ms", rec.unlockWindowStartTrustedMs)
            put("trusted_elapsed_ms", snap.trustedElapsedMs)
            put("last_checkpoint_elapsed_ms", snap.lastCheckpointElapsedMs)
            put("last_checkpoint_wall_ms", snap.lastCheckpointWallMs)
            put("last_boot_count", snap.lastBootCount)
            put("saw_time_change", if (snap.sawTimeChangeBroadcast) 1 else 0)
        }
        dbHelper.writableDatabase.update("protection_state", values, "id = 1", null)
    }
}
