package dev.studyhelper.studyhelper.apps

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import dev.studyhelper.studyhelper.bridge.AppInfo
import java.io.ByteArrayOutputStream

class InstalledAppsRepository(private val context: Context) {

    fun loadLaunchableApps(
        monitoredPackages: Set<String>,
        includeIcons: Boolean,
    ): List<AppInfo> {
        val pm = context.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(
                launcherIntent,
                PackageManager.ResolveInfoFlags.of(0),
            )
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(launcherIntent, 0)
        }

        val seen = HashSet<String>()
        val apps = ArrayList<AppInfo>(resolveInfos.size)

        for (info in resolveInfos) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == context.packageName || !seen.add(pkg)) {
                continue
            }
            val label = info.loadLabel(pm)?.toString()?.trim().takeUnless { it.isNullOrEmpty() } ?: pkg
            val iconBytes = if (includeIcons) {
                drawableToPngBytes(info.loadIcon(pm))
            } else {
                null
            }
            apps.add(
                AppInfo(
                    packageName = pkg,
                    appName = label,
                    isMonitored = monitoredPackages.contains(pkg),
                    iconBytes = iconBytes,
                ),
            )
        }

        apps.sortWith(
            compareByDescending<AppInfo> { it.isMonitored }
                .thenBy(String.CASE_INSENSITIVE_ORDER) { it.appName },
        )
        return apps
    }

    private fun drawableToPngBytes(drawable: Drawable?): ByteArray? {
        if (drawable == null) return null
        val size = 96
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, size, size, true)
        } else {
            Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888).also { bmp ->
                val canvas = Canvas(bmp)
                drawable.setBounds(0, 0, canvas.width, canvas.height)
                drawable.draw(canvas)
            }
        }
        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
            stream.toByteArray()
        }
    }
}
