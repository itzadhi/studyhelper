package dev.studyhelper.studyhelper.shell

import android.content.ContentProvider
import android.content.ContentValues
import android.database.Cursor
import android.net.Uri
import android.os.Binder
import android.os.Bundle
import android.os.Process
import android.util.Log
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.service.EngineForegroundService

/**
 * Receives the [IStudyHelperShellService] Binder from `ShellServerMain` via
 * `ContentProvider.call()` (same delivery mechanism as Shizuku).
 * Strictly verifies caller UID (shell 2000, root 0, or self) and session token.
 */
class StudyHelperShellProvider : ContentProvider() {
    override fun onCreate(): Boolean = true

    override fun call(method: String, arg: String?, extras: Bundle?): Bundle? {
        val ctx = context ?: return null
        if (method != METHOD_DELIVER_BINDER || extras == null) return null

        val callingUid = Binder.getCallingUid()
        val allowedUid = callingUid == Process.SHELL_UID ||
            callingUid == 0 ||
            callingUid == Process.myUid()
        if (!allowedUid) {
            Log.w(TAG, "Rejected binder delivery from unauthorized UID $callingUid")
            return null
        }

        val manager = PrivilegedBackendManager(ctx, EngineDatabaseHelper(ctx))
        val expectedToken = manager.getOrCreateSessionToken()
        val suppliedToken = extras.getString("token") ?: arg
        if (suppliedToken.isNullOrEmpty() || suppliedToken != expectedToken) {
            Log.w(TAG, "Rejected binder delivery with mismatched session token")
            return null
        }

        val binder = extras.getBinder("binder") ?: return null
        BuiltInBackend.attachBinder(binder)
        manager.logPrivilegedCall("deliverBinder", "Built-in shell-server connected (uid=$callingUid)", BackendKind.BUILT_IN)
        EngineForegroundService.sync(ctx)

        return Bundle().apply { putBoolean("accepted", true) }
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? = null

    override fun getType(uri: Uri): String? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int = 0
    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ): Int = 0

    companion object {
        private const val TAG = "StudyHelperShellProv"
        const val METHOD_DELIVER_BINDER = "deliverBinder"
    }
}
