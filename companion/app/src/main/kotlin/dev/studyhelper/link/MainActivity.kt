package dev.studyhelper.link

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import kotlin.concurrent.thread

class MainActivity : AppCompatActivity() {

    private lateinit var statusView: TextView
    private lateinit var portInput: EditText
    private lateinit var codeInput: EditText
    private var apkPath: String = ""
    private var sessionToken: String = ""

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        apkPath = intent.getStringExtra("apk_path")
            ?: runCatching {
                packageManager.getApplicationInfo("dev.studyhelper.studyhelper", 0).sourceDir
            }.getOrDefault("")
        sessionToken = intent.getStringExtra("token") ?: ""

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 100)
        }

        val prefs = getSharedPreferences("link_prefs", MODE_PRIVATE)
        val paired = prefs.getBoolean("paired", false)

        val root = ScrollView(this)
        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 72, 48, 48)
        }
        root.addView(container)

        val title = TextView(this).apply {
            text = "StudyHelper Link (Loopback ADB)"
            textSize = 22f
        }
        statusView = TextView(this).apply {
            text = if (paired) "Status: Paired (ready to connect)" else "Status: Not paired"
            setPadding(0, 16, 0, 24)
        }
        val notice = TextView(this).apply {
            text = "This companion only connects to 127.0.0.1 (localhost) to start " +
                "StudyHelper's privileged shell-server without a PC."
            setPadding(0, 0, 0, 24)
        }

        val devOptsBtn = Button(this).apply {
            text = "1. Open Developer Options"
            setOnClickListener {
                startActivity(Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS))
            }
        }

        val notifPairBtn = Button(this).apply {
            text = "2a. Pair via Notification (Recommended)"
            setOnClickListener {
                PairingNotificationHelper.showPairingInputNotification(this@MainActivity, apkPath, sessionToken)
                statusView.text = "Notification posted! Open Wireless Debugging -> Pair with code -> reply in notification."
                startActivity(Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS))
            }
        }

        portInput = EditText(this).apply {
            hint = "Pairing Port (optional, auto-discovered if blank)"
        }
        codeInput = EditText(this).apply {
            hint = "6-digit Pairing Code"
        }

        val pairBtn = Button(this).apply {
            text = "2b. Pair Now"
            setOnClickListener {
                val code = codeInput.text.toString().trim()
                val explicitPort = portInput.text.toString().trim().toIntOrNull()
                if (code.length < 6) {
                    statusView.text = "Enter the 6-digit pairing code."
                    return@setOnClickListener
                }
                statusView.text = "Pairing on 127.0.0.1..."
                thread {
                    val mgr = LoopbackAdbManager.getInstance(this@MainActivity)
                    val port = explicitPort ?: mgr.discoverPort(LoopbackAdbManager.SERVICE_PAIRING)
                    val ok = port != null && mgr.pairLoopback(port, code)
                    runOnUiThread {
                        if (ok) {
                            prefs.edit().putBoolean("paired", true).apply()
                            statusView.text = "Status: Paired! Tap 'Connect & Start Shell Server'."
                        } else {
                            statusView.text = "Pairing failed (port=$port). Ensure Wireless Debugging is open."
                        }
                    }
                }
            }
        }

        val startBtn = Button(this).apply {
            text = "3. Connect & Start Shell Server"
            setOnClickListener {
                if (apkPath.isEmpty() || sessionToken.isEmpty()) {
                    statusView.text = "Launch this from StudyHelper -> 30-Day Protection -> Enhanced Setup."
                    return@setOnClickListener
                }
                statusView.text = "Connecting to 127.0.0.1..."
                thread {
                    val mgr = LoopbackAdbManager.getInstance(this@MainActivity)
                    val port = mgr.discoverPort(LoopbackAdbManager.SERVICE_CONNECT)
                    val ok = port != null && mgr.connectAndStartServer(port, apkPath, sessionToken)
                    runOnUiThread {
                        if (ok) {
                            statusView.text = "Status: Shell Server Started! Returning to StudyHelper..."
                            finish()
                        } else {
                            statusView.text = "Could not connect (port=$port). Check Wireless Debugging is enabled."
                        }
                    }
                }
            }
        }

        listOf(title, statusView, notice, devOptsBtn, notifPairBtn, portInput, codeInput, pairBtn, startBtn)
            .forEach { container.addView(it) }

        setContentView(root)
    }
}
