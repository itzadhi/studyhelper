package dev.studyhelper.studyhelper.shell

import android.annotation.SuppressLint
import android.content.AttributionSource
import android.os.Binder
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Process
import android.util.Log
import org.lsposed.hiddenapibypass.HiddenApiBypass
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.concurrent.atomic.AtomicLong
import kotlin.system.exitProcess

/**
 * Privileged shell-server entry point launched via `app_process` as shell (UID 2000)
 * or root (UID 0). Delivers its [IStudyHelperShellService] Binder to the main app via
 * [ContentProvider.call()] and enforces strict AIDL caller + argument whitelisting.
 */
object ShellServerMain {
    private const val TAG = "StudyHelperShell"
    private const val AUTHORITY = "dev.studyhelper.studyhelper.shell_provider"
    private const val METHOD_DELIVER_BINDER = "deliverBinder"
    private const val CHECK_INTERVAL_MS = 30_000L

    private var targetPackage = ShellWhitelistValidator.TARGET_PACKAGE
    private var sessionToken = ""
    private var targetAppUid = -1
    private val lastActivityMs = AtomicLong(System.currentTimeMillis())

    @JvmStatic
    fun main(args: Array<String>) {
        for (arg in args) {
            when {
                arg.startsWith("--package=") ->
                    targetPackage = arg.removePrefix("--package=").trim()
                arg.startsWith("--token=") ->
                    sessionToken = arg.removePrefix("--token=").trim()
            }
        }

        if (targetPackage != ShellWhitelistValidator.TARGET_PACKAGE || sessionToken.isEmpty()) {
            System.err.println("Invalid arguments for ShellServerMain")
            exitProcess(2)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            runCatching { HiddenApiBypass.addHiddenApiExemptions("") }
        }

        @Suppress("DEPRECATION")
        Looper.prepareMainLooper()

        targetAppUid = resolveAppUid(targetPackage)
        if (targetAppUid <= 0) {
            System.err.println("Target package $targetPackage not installed")
            exitProcess(3)
        }

        val service = ShellServiceImpl()
        deliverBinderWithRetries(service.asBinder(), attempts = 6)

        val handler = Handler(Looper.getMainLooper())
        val lifecycleCheck = object : Runnable {
            override fun run() {
                if (resolveAppUid(targetPackage) <= 0) {
                    Log.i(TAG, "Target app uninstalled; shell-server exiting.")
                    exitProcess(0)
                }
                handler.postDelayed(this, CHECK_INTERVAL_MS)
            }
        }
        handler.postDelayed(lifecycleCheck, CHECK_INTERVAL_MS)
        Looper.loop()
    }

    private fun deliverBinderWithRetries(binder: IBinder, attempts: Int) {
        for (i in 0 until attempts) {
            if (tryDeliverBinder(binder)) {
                Log.i(TAG, "Delivered shell-server binder to $targetPackage (attempt ${i + 1})")
                return
            }
            Thread.sleep(1500)
        }
        Log.w(TAG, "Could not deliver binder to $targetPackage immediately; staying alive.")
    }

    @SuppressLint("PrivateApi", "DiscouragedPrivateApi")
    private fun tryDeliverBinder(binder: IBinder): Boolean {
        return try {
            val amClass = Class.forName("android.app.ActivityManagerNative")
            val am = amClass.getMethod("getDefault").invoke(null) ?: return false
            val token = Binder()
            val holder = am.javaClass.getMethod(
                "getContentProviderExternal",
                String::class.java,
                Int::class.javaPrimitiveType,
                IBinder::class.java,
                String::class.java,
            ).invoke(am, AUTHORITY, 0, token, TAG) ?: return false

            val providerField = holder.javaClass.getField("provider")
            val provider = providerField.get(holder) ?: return false

            val extras = Bundle().apply {
                putBinder("binder", binder)
                putString("token", sessionToken)
                putInt("uid", Process.myUid())
            }

            callProviderCompat(provider, extras)

            runCatching {
                am.javaClass.getMethod(
                    "removeContentProviderExternalAsUser",
                    String::class.java,
                    IBinder::class.java,
                    Int::class.javaPrimitiveType,
                ).invoke(am, AUTHORITY, token, 0)
            }
            true
        } catch (t: Throwable) {
            Log.w(TAG, "Binder delivery attempt failed: ${t.message}")
            false
        }
    }

    @SuppressLint("PrivateApi")
    private fun callProviderCompat(provider: Any, extras: Bundle) {
        val methods = provider.javaClass.methods.filter { it.name == "call" }
        // Android 12+ (API 31+): call(AttributionSource, String authority, String method, String arg, Bundle extras)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val attrMethod = methods.firstOrNull {
                it.parameterTypes.size == 5 &&
                    it.parameterTypes[0] == AttributionSource::class.java
            }
            if (attrMethod != null) {
                val attrSource = AttributionSource.Builder(Process.myUid())
                    .setPackageName("com.android.shell")
                    .build()
                attrMethod.invoke(provider, attrSource, AUTHORITY, METHOD_DELIVER_BINDER, sessionToken, extras)
                return
            }
        }
        // Android 11 (API 30): call(String callingPkg, String attributionTag, String authority, String method, String arg, Bundle extras)
        val api30 = methods.firstOrNull { it.parameterTypes.size == 6 }
        if (api30 != null) {
            api30.invoke(provider, "com.android.shell", null, AUTHORITY, METHOD_DELIVER_BINDER, sessionToken, extras)
            return
        }
        // Android 10 (API 29): call(String callingPkg, String authority, String method, String arg, Bundle extras)
        val api29 = methods.firstOrNull {
            it.parameterTypes.size == 5 && it.parameterTypes[0] == String::class.java
        }
        if (api29 != null) {
            api29.invoke(provider, "com.android.shell", AUTHORITY, METHOD_DELIVER_BINDER, sessionToken, extras)
            return
        }
        // Android 8-9 (API 26-28): call(String callingPkg, String method, String arg, Bundle extras)
        val api26 = methods.firstOrNull { it.parameterTypes.size == 4 }
        api26?.invoke(provider, "com.android.shell", METHOD_DELIVER_BINDER, sessionToken, extras)
    }

    @SuppressLint("PrivateApi")
    private fun resolveAppUid(packageName: String): Int {
        return try {
            val activityThreadClass = Class.forName("android.app.ActivityThread")
            val pm = activityThreadClass.getMethod("getPackageManager").invoke(null) ?: return -1
            val method = pm.javaClass.methods.firstOrNull {
                it.name == "getPackageUid" && it.parameterTypes.size == 3
            } ?: return -1
            (method.invoke(pm, packageName, 0, 0) as? Int) ?: -1
        } catch (_: Throwable) {
            -1
        }
    }

    private fun runFixedCommand(vararg cmd: String): Pair<Int, String> {
        val proc = ProcessBuilder(*cmd)
            .redirectErrorStream(true)
            .start()
        val output = BufferedReader(InputStreamReader(proc.inputStream)).use { it.readText() }
        val exitCode = proc.waitFor()
        return exitCode to output.trim()
    }

    private class ShellServiceImpl : IStudyHelperShellService.Stub() {
        private fun verifyCaller() {
            val callingUid = Binder.getCallingUid()
            if (!ShellWhitelistValidator.isCallerAllowed(callingUid, targetAppUid)) {
                throw SecurityException("Unauthorized caller UID $callingUid (expected $targetAppUid)")
            }
            lastActivityMs.set(System.currentTimeMillis())
        }

        override fun getUid(): Int {
            verifyCaller()
            return Process.myUid()
        }

        override fun ping(token: String?): Boolean {
            verifyCaller()
            return token == sessionToken
        }

        override fun grantWriteSecureSettings(packageName: String?): Boolean {
            verifyCaller()
            if (!ShellWhitelistValidator.isTargetPackage(packageName)) return false
            val (code, _) = runFixedCommand(
                "pm",
                "grant",
                ShellWhitelistValidator.TARGET_PACKAGE,
                "android.permission.WRITE_SECURE_SETTINGS",
            )
            return code == 0
        }

        override fun setAccessibilityEnabled(
            componentFlatName: String?,
            enabled: Boolean,
        ): Boolean {
            verifyCaller()
            if (!ShellWhitelistValidator.isValidAccessibilityComponent(componentFlatName)) {
                return false
            }
            val current = runFixedCommand(
                "settings",
                "get",
                "secure",
                "enabled_accessibility_services",
            ).second.let { if (it == "null") "" else it }

            val parts = current.split(':')
                .map { it.trim() }
                .filter { it.isNotEmpty() }
                .toMutableSet()

            if (enabled) {
                parts.add(componentFlatName!!)
            } else {
                parts.remove(componentFlatName!!)
            }
            val joined = parts.joinToString(":")
            val (code1, _) = runFixedCommand(
                "settings",
                "put",
                "secure",
                "enabled_accessibility_services",
                joined,
            )
            val (code2, _) = if (enabled) {
                runFixedCommand("settings", "put", "secure", "accessibility_enabled", "1")
            } else {
                0 to ""
            }
            return code1 == 0 && code2 == 0
        }

        override fun getGlobalInt(key: String?, defaultValue: Int): Int {
            verifyCaller()
            if (!ShellWhitelistValidator.isAllowedGlobalKey(key)) {
                throw SecurityException("Key not whitelisted: $key")
            }
            val (code, out) = runFixedCommand("settings", "get", "global", key!!)
            if (code != 0) return defaultValue
            return out.toIntOrNull() ?: defaultValue
        }

        override fun setAdbLockdownState(
            adbEnabled: Int,
            adbWifiEnabled: Int,
            devSettingsEnabled: Int,
        ): Boolean {
            verifyCaller()
            val c1 = runFixedCommand(
                "settings",
                "put",
                "global",
                "adb_enabled",
                if (adbEnabled == 0) "0" else "1",
            ).first
            val c2 = runFixedCommand(
                "settings",
                "put",
                "global",
                "adb_wifi_enabled",
                if (adbWifiEnabled == 0) "0" else "1",
            ).first
            val c3 = runFixedCommand(
                "settings",
                "put",
                "global",
                "development_settings_enabled",
                if (devSettingsEnabled == 0) "0" else "1",
            ).first
            return c1 == 0 && c2 == 0 && c3 == 0
        }

        override fun setAppOpMode(packageName: String?, opName: String?, mode: Int): Boolean {
            verifyCaller()
            if (!ShellWhitelistValidator.isAllowedAppOp(packageName, opName)) return false
            val modeStr = when (mode) {
                0 -> "allow"
                1 -> "ignore"
                else -> "default"
            }
            val (code, _) = runFixedCommand(
                "cmd",
                "appops",
                "set",
                ShellWhitelistValidator.TARGET_PACKAGE,
                opName!!,
                modeStr,
            )
            return code == 0
        }

        override fun forceStopPackage(packageName: String?): Boolean {
            verifyCaller()
            if (!ShellWhitelistValidator.isAllowedForceStopPackage(packageName)) return false
            val (code, _) = runFixedCommand("am", "force-stop", packageName!!)
            return code == 0
        }

        override fun shutdownServer() {
            verifyCaller()
            Log.i(TAG, "shutdownServer requested by $targetPackage")
            Handler(Looper.getMainLooper()).post { exitProcess(0) }
        }
    }
}
