package dev.studyhelper.studyhelper.shell

import android.content.ComponentName
import android.content.Context
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.os.IBinder
import android.util.Log
import dev.studyhelper.studyhelper.BuildConfig
import rikka.shizuku.Shizuku
import java.util.concurrent.atomic.AtomicReference

interface PrivilegedBackend {
    val kind: BackendKind
    fun isAvailable(): Boolean
    fun getUid(): Int
    fun grantWriteSecureSettings(): Boolean
    fun setAccessibilityEnabled(componentFlatName: String, enabled: Boolean): Boolean
    fun getGlobalInt(key: String, defaultValue: Int): Int
    fun setAdbLockdownState(adbEnabled: Int, adbWifiEnabled: Int, devSettingsEnabled: Int): Boolean
    fun setAppOpMode(opName: String, mode: Int): Boolean
    fun forceStopPackage(packageName: String): Boolean
    fun shutdownServer()
}

object NoBackend : PrivilegedBackend {
    override val kind: BackendKind = BackendKind.NONE
    override fun isAvailable(): Boolean = false
    override fun getUid(): Int = -1
    override fun grantWriteSecureSettings(): Boolean = false
    override fun setAccessibilityEnabled(componentFlatName: String, enabled: Boolean): Boolean = false
    override fun getGlobalInt(key: String, defaultValue: Int): Int = defaultValue
    override fun setAdbLockdownState(adbEnabled: Int, adbWifiEnabled: Int, devSettingsEnabled: Int): Boolean = false
    override fun setAppOpMode(opName: String, mode: Int): Boolean = false
    override fun forceStopPackage(packageName: String): Boolean = false
    override fun shutdownServer() {}
}

/**
 * Default backend backed by StudyHelper's own `shell-server` dex entry point,
 * delivered via [StudyHelperShellProvider].
 */
object BuiltInBackend : PrivilegedBackend {
    private const val TAG = "StudyHelperBuiltIn"
    private val serviceRef = AtomicReference<IStudyHelperShellService?>(null)

    override val kind: BackendKind = BackendKind.BUILT_IN

    fun attachBinder(binder: IBinder) {
        val iface = IStudyHelperShellService.Stub.asInterface(binder)
        runCatching {
            binder.linkToDeath({ serviceRef.set(null) }, 0)
        }
        serviceRef.set(iface)
        Log.i(TAG, "Attached built-in shell-server binder")
    }

    fun clearBinder() {
        serviceRef.set(null)
    }

    override fun isAvailable(): Boolean {
        val svc = serviceRef.get() ?: return false
        return svc.asBinder().isBinderAlive && svc.asBinder().pingBinder()
    }

    override fun getUid(): Int = runSafe(-1) { it.uid }

    override fun grantWriteSecureSettings(): Boolean =
        runSafe(false) { it.grantWriteSecureSettings(ShellWhitelistValidator.TARGET_PACKAGE) }

    override fun setAccessibilityEnabled(componentFlatName: String, enabled: Boolean): Boolean =
        runSafe(false) { it.setAccessibilityEnabled(componentFlatName, enabled) }

    override fun getGlobalInt(key: String, defaultValue: Int): Int =
        runSafe(defaultValue) { it.getGlobalInt(key, defaultValue) }

    override fun setAdbLockdownState(
        adbEnabled: Int,
        adbWifiEnabled: Int,
        devSettingsEnabled: Int,
    ): Boolean = runSafe(false) {
        it.setAdbLockdownState(adbEnabled, adbWifiEnabled, devSettingsEnabled)
    }

    override fun setAppOpMode(opName: String, mode: Int): Boolean =
        runSafe(false) { it.setAppOpMode(ShellWhitelistValidator.TARGET_PACKAGE, opName, mode) }

    override fun forceStopPackage(packageName: String): Boolean =
        runSafe(false) { it.forceStopPackage(packageName) }

    override fun shutdownServer() {
        val svc = serviceRef.getAndSet(null) ?: return
        runCatching { svc.shutdownServer() }
    }

    private inline fun <T> runSafe(fallback: T, block: (IStudyHelperShellService) -> T): T {
        val svc = serviceRef.get() ?: return fallback
        return try {
            block(svc)
        } catch (t: Throwable) {
            Log.w(TAG, "Built-in shell call failed: ${t.message}")
            if (!svc.asBinder().isBinderAlive) serviceRef.compareAndSet(svc, null)
            fallback
        }
    }
}

/**
 * Optional fallback using an external Shizuku installation via `Shizuku-API`
 * (`UserService`), active only when [BuiltInBackend] is not running.
 */
object ExternalShizukuBackend : PrivilegedBackend {
    private const val TAG = "StudyHelperShizuku"
    private val serviceRef = AtomicReference<IStudyHelperShellService?>(null)
    @Volatile
    private var bindRequested = false

    override val kind: BackendKind = BackendKind.EXTERNAL_SHIZUKU

    fun ensureBound(context: Context) {
        if (!hasPermission()) return
        if (isAvailable() || bindRequested) return
        bindRequested = true
        val args = Shizuku.UserServiceArgs(
            ComponentName(context.packageName, ShizukuUserService::class.java.name),
        )
            .daemon(false)
            .processNameSuffix("shizuku_worker")
            .debuggable(BuildConfig.DEBUG)
            .version(BuildConfig.VERSION_CODE)
        runCatching {
            Shizuku.bindUserService(args, object : ServiceConnection {
                override fun onServiceConnected(name: ComponentName?, service: IBinder?) {
                    bindRequested = false
                    if (service != null) {
                        serviceRef.set(IStudyHelperShellService.Stub.asInterface(service))
                        Log.i(TAG, "Connected to external Shizuku UserService")
                    }
                }

                override fun onServiceDisconnected(name: ComponentName?) {
                    bindRequested = false
                    serviceRef.set(null)
                }
            })
        }.onFailure {
            bindRequested = false
            Log.w(TAG, "Failed to bind Shizuku UserService: ${it.message}")
        }
    }

    fun hasPermission(): Boolean {
        return try {
            Shizuku.pingBinder() &&
                Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
        } catch (_: Throwable) {
            false
        }
    }

    override fun isAvailable(): Boolean {
        val svc = serviceRef.get() ?: return false
        return svc.asBinder().isBinderAlive && svc.asBinder().pingBinder()
    }

    override fun getUid(): Int = runSafe(-1) { it.uid }

    override fun grantWriteSecureSettings(): Boolean =
        runSafe(false) { it.grantWriteSecureSettings(ShellWhitelistValidator.TARGET_PACKAGE) }

    override fun setAccessibilityEnabled(componentFlatName: String, enabled: Boolean): Boolean =
        runSafe(false) { it.setAccessibilityEnabled(componentFlatName, enabled) }

    override fun getGlobalInt(key: String, defaultValue: Int): Int =
        runSafe(defaultValue) { it.getGlobalInt(key, defaultValue) }

    override fun setAdbLockdownState(
        adbEnabled: Int,
        adbWifiEnabled: Int,
        devSettingsEnabled: Int,
    ): Boolean = runSafe(false) {
        it.setAdbLockdownState(adbEnabled, adbWifiEnabled, devSettingsEnabled)
    }

    override fun setAppOpMode(opName: String, mode: Int): Boolean =
        runSafe(false) { it.setAppOpMode(ShellWhitelistValidator.TARGET_PACKAGE, opName, mode) }

    override fun forceStopPackage(packageName: String): Boolean =
        runSafe(false) { it.forceStopPackage(packageName) }

    override fun shutdownServer() {
        serviceRef.set(null)
    }

    private inline fun <T> runSafe(fallback: T, block: (IStudyHelperShellService) -> T): T {
        val svc = serviceRef.get() ?: return fallback
        return try {
            block(svc)
        } catch (_: Throwable) {
            fallback
        }
    }
}
