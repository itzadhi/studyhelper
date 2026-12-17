package dev.studyhelper.studyhelper.data

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.os.SystemClock

/**
 * Lightweight native SQLite store for the Kotlin engine so monitoring/blocking
 * state survives UI process death and reboots without needing Flutter running.
 */
class EngineDatabaseHelper(context: Context) : SQLiteOpenHelper(
    context.applicationContext,
    DATABASE_NAME,
    null,
    DATABASE_VERSION,
) {
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_MONITORED_APPS (
                package_name TEXT PRIMARY KEY,
                added_at INTEGER NOT NULL
            )
            """.trimIndent(),
        )
        createEngineStateTable(db)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 2) {
            createEngineStateTable(db)
        }
        if (oldVersion < 3) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN focus_until_elapsed_ms INTEGER NOT NULL DEFAULT 0",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN focus_duration_minutes INTEGER NOT NULL DEFAULT 25",
            )
        }
    }

    private fun createEngineStateTable(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_ENGINE_STATE (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                anti_doom_enabled INTEGER NOT NULL DEFAULT 0,
                usage_minutes INTEGER NOT NULL DEFAULT 5,
                block_minutes INTEGER NOT NULL DEFAULT 5,
                cooldown_until_elapsed_ms INTEGER NOT NULL DEFAULT 0,
                cooldown_package TEXT,
                focus_until_elapsed_ms INTEGER NOT NULL DEFAULT 0,
                focus_duration_minutes INTEGER NOT NULL DEFAULT 25
            )
            """.trimIndent(),
        )
        db.execSQL(
            "INSERT OR IGNORE INTO $TABLE_ENGINE_STATE (id) VALUES (1)",
        )
    }

    fun getMonitoredPackages(): Set<String> {
        val result = linkedSetOf<String>()
        readableDatabase.rawQuery(
            "SELECT package_name FROM $TABLE_MONITORED_APPS ORDER BY added_at ASC",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                result.add(cursor.getString(0))
            }
        }
        return result
    }

    fun setAppMonitored(packageName: String, monitored: Boolean) {
        val db = writableDatabase
        if (monitored) {
            val values = ContentValues().apply {
                put("package_name", packageName)
                put("added_at", System.currentTimeMillis())
            }
            db.insertWithOnConflict(
                TABLE_MONITORED_APPS,
                null,
                values,
                SQLiteDatabase.CONFLICT_REPLACE,
            )
        } else {
            db.delete(TABLE_MONITORED_APPS, "package_name = ?", arrayOf(packageName))
        }
    }

    fun setMonitoredPackages(packages: List<String>) {
        val db = writableDatabase
        db.beginTransaction()
        try {
            db.delete(TABLE_MONITORED_APPS, null, null)
            val now = System.currentTimeMillis()
            for ((index, pkg) in packages.withIndex()) {
                val values = ContentValues().apply {
                    put("package_name", pkg)
                    put("added_at", now + index)
                }
                db.insertWithOnConflict(
                    TABLE_MONITORED_APPS,
                    null,
                    values,
                    SQLiteDatabase.CONFLICT_REPLACE,
                )
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }

    data class AntiDoomState(
        val enabled: Boolean,
        val usageMinutes: Int,
        val blockMinutes: Int,
        val cooldownUntilElapsedMs: Long,
        val cooldownPackage: String?,
    ) {
        fun cooldownRemainingSeconds(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Long {
            val remainingMs = cooldownUntilElapsedMs - nowElapsedMs
            return if (remainingMs > 0L) (remainingMs + 999L) / 1000L else 0L
        }
    }

    fun getAntiDoomState(): AntiDoomState {
        readableDatabase.rawQuery(
            """
            SELECT anti_doom_enabled, usage_minutes, block_minutes,
                   cooldown_until_elapsed_ms, cooldown_package
            FROM $TABLE_ENGINE_STATE WHERE id = 1
            """.trimIndent(),
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return AntiDoomState(
                    enabled = cursor.getInt(0) == 1,
                    usageMinutes = cursor.getInt(1).coerceAtLeast(1),
                    blockMinutes = cursor.getInt(2).coerceAtLeast(1),
                    cooldownUntilElapsedMs = cursor.getLong(3),
                    cooldownPackage = cursor.getString(4),
                )
            }
        }
        return AntiDoomState(false, 5, 5, 0L, null)
    }

    fun setAntiDoomConfig(enabled: Boolean, usageMinutes: Int, blockMinutes: Int) {
        val values = ContentValues().apply {
            put("anti_doom_enabled", if (enabled) 1 else 0)
            put("usage_minutes", usageMinutes.coerceIn(1, 120))
            put("block_minutes", blockMinutes.coerceIn(1, 120))
            if (!enabled) {
                put("cooldown_until_elapsed_ms", 0L)
                putNull("cooldown_package")
            }
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun setCooldownUntil(elapsedMs: Long, packageName: String?) {
        val values = ContentValues().apply {
            put("cooldown_until_elapsed_ms", elapsedMs)
            if (packageName != null) {
                put("cooldown_package", packageName)
            } else {
                putNull("cooldown_package")
            }
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    data class FocusState(
        val durationMinutes: Int,
        val focusUntilElapsedMs: Long,
    ) {
        fun remainingSeconds(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Long {
            val remainingMs = focusUntilElapsedMs - nowElapsedMs
            return if (remainingMs > 0L) (remainingMs + 999L) / 1000L else 0L
        }

        fun isActive(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Boolean {
            return remainingSeconds(nowElapsedMs) > 0L
        }
    }

    fun getFocusState(): FocusState {
        readableDatabase.rawQuery(
            "SELECT focus_duration_minutes, focus_until_elapsed_ms FROM $TABLE_ENGINE_STATE WHERE id = 1",
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return FocusState(
                    durationMinutes = cursor.getInt(0).coerceAtLeast(1),
                    focusUntilElapsedMs = cursor.getLong(1),
                )
            }
        }
        return FocusState(25, 0L)
    }

    fun startFocusSession(durationMinutes: Int) {
        val clamped = durationMinutes.coerceIn(1, 240)
        val until = SystemClock.elapsedRealtime() + clamped * 60_000L
        val values = ContentValues().apply {
            put("focus_duration_minutes", clamped)
            put("focus_until_elapsed_ms", until)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun stopFocusSession() {
        val values = ContentValues().apply {
            put("focus_until_elapsed_ms", 0L)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    companion object {
        private const val DATABASE_NAME = "studyhelper_engine.db"
        private const val DATABASE_VERSION = 3
        private const val TABLE_MONITORED_APPS = "monitored_apps"
        private const val TABLE_ENGINE_STATE = "engine_state"
    }
}
