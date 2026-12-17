package dev.studyhelper.studyhelper.data

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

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
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // Future migrations will be added here.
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

    companion object {
        private const val DATABASE_NAME = "studyhelper_engine.db"
        private const val DATABASE_VERSION = 1
        private const val TABLE_MONITORED_APPS = "monitored_apps"
    }
}
