package dev.studyhelper.link

import android.content.Context
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import android.os.Build
import io.github.muntashirakon.adb.AbsAdbConnectionManager
import org.bouncycastle.asn1.x500.X500Name
import org.bouncycastle.cert.jcajce.JcaX509CertificateConverter
import org.bouncycastle.cert.jcajce.JcaX509v3CertificateBuilder
import org.bouncycastle.operator.jcajce.JcaContentSignerBuilder
import java.io.File
import java.math.BigInteger
import java.nio.charset.StandardCharsets
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.PrivateKey
import java.security.SecureRandom
import java.security.cert.Certificate
import java.security.cert.CertificateFactory
import java.security.spec.PKCS8EncodedKeySpec
import java.util.Date
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger

/**
 * Loopback-only ADB connection manager for `studyhelper-link`.
 * Connects EXCLUSIVELY to `127.0.0.1` for Android Wireless Debugging pairing &
 * launching StudyHelper's `ShellServerMain`.
 */
class LoopbackAdbManager private constructor(private val appContext: Context) :
    AbsAdbConnectionManager() {

    private var privateKey: PrivateKey
    private var certificate: Certificate

    init {
        setApi(Build.VERSION.SDK_INT)
        val (k, c) = loadOrCreateKeyPair(appContext)
        privateKey = k
        certificate = c
    }

    override fun getPrivateKey(): PrivateKey = privateKey
    override fun getCertificate(): Certificate = certificate
    override fun getDeviceName(): String = "StudyHelperLink"

    fun pairLoopback(port: Int, pairingCode: String): Boolean {
        return pair(LOOPBACK_HOST, port, pairingCode)
    }

    fun connectAndStartServer(port: Int, apkPath: String, token: String): Boolean {
        if (!connect(LOOPBACK_HOST, port)) return false
        val cmd = "CLASSPATH=$apkPath nohup app_process /system/bin " +
            "--nice-name=studyhelper_shell dev.studyhelper.studyhelper.shell.ShellServerMain " +
            "--package=dev.studyhelper.studyhelper --token=$token >/dev/null 2>&1 &"
        openStream("shell:$cmd").use { stream ->
            stream.openOutputStream().use { out ->
                out.write("\n".toByteArray(StandardCharsets.UTF_8))
                out.flush()
            }
        }
        return true
    }

    fun discoverPort(serviceType: String, timeoutSeconds: Long = 5): Int? {
        val nsd = appContext.getSystemService(Context.NSD_SERVICE) as NsdManager
        val foundPort = AtomicInteger(-1)
        val latch = CountDownLatch(1)

        val listener = object : NsdManager.DiscoveryListener {
            override fun onDiscoveryStarted(regType: String) {}
            override fun onServiceFound(serviceInfo: NsdServiceInfo) {
                @Suppress("DEPRECATION")
                nsd.resolveService(
                    serviceInfo,
                    object : NsdManager.ResolveListener {
                        override fun onResolveFailed(info: NsdServiceInfo, errorCode: Int) {}
                        override fun onServiceResolved(info: NsdServiceInfo) {
                            if (info.port > 0) {
                                foundPort.compareAndSet(-1, info.port)
                                latch.countDown()
                            }
                        }
                    },
                )
            }

            override fun onServiceLost(serviceInfo: NsdServiceInfo) {}
            override fun onDiscoveryStopped(serviceType: String) {}
            override fun onStartDiscoveryFailed(serviceType: String, errorCode: Int) {
                latch.countDown()
            }

            override fun onStopDiscoveryFailed(serviceType: String, errorCode: Int) {}
        }

        return try {
            nsd.discoverServices(serviceType, NsdManager.PROTOCOL_DNS_SD, listener)
            latch.await(timeoutSeconds, TimeUnit.SECONDS)
            runCatching { nsd.stopServiceDiscovery(listener) }
            val port = foundPort.get()
            if (port > 0) port else null
        } catch (_: Throwable) {
            null
        }
    }

    private fun loadOrCreateKeyPair(context: Context): Pair<PrivateKey, Certificate> {
        val keyFile = File(context.filesDir, "adb_key.pk8")
        val certFile = File(context.filesDir, "adb_cert.pem")
        if (keyFile.exists() && certFile.exists()) {
            val privBytes = keyFile.readBytes()
            val priv = KeyFactory.getInstance("RSA").generatePrivate(PKCS8EncodedKeySpec(privBytes))
            val cert = certFile.inputStream().use {
                CertificateFactory.getInstance("X.509").generateCertificate(it)
            }
            return priv to cert
        }
        val gen = KeyPairGenerator.getInstance("RSA")
        gen.initialize(2048)
        val kp = gen.generateKeyPair()
        val now = System.currentTimeMillis()
        val subject = X500Name("CN=StudyHelperLink")
        val builder = JcaX509v3CertificateBuilder(
            subject,
            BigInteger(64, SecureRandom()),
            Date(now - 86_400_000L),
            Date(now + 3650L * 86_400_000L),
            subject,
            kp.public,
        )
        val signer = JcaContentSignerBuilder("SHA256withRSA").build(kp.private)
        val cert = JcaX509CertificateConverter().getCertificate(builder.build(signer))
        keyFile.writeBytes(kp.private.encoded)
        certFile.writeBytes(cert.encoded)
        return kp.private to cert
    }

    companion object {
        const val LOOPBACK_HOST = "127.0.0.1"
        const val SERVICE_PAIRING = "_adb-tls-pairing._tcp."
        const val SERVICE_CONNECT = "_adb-tls-connect._tcp."

        @Volatile
        private var instance: LoopbackAdbManager? = null

        fun getInstance(context: Context): LoopbackAdbManager {
            return instance ?: synchronized(this) {
                instance ?: LoopbackAdbManager(context.applicationContext).also { instance = it }
            }
        }
    }
}
