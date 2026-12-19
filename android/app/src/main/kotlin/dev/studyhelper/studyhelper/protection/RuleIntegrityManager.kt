package dev.studyhelper.studyhelper.protection

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.security.KeyStore
import java.security.MessageDigest
import java.util.Base64
import javax.crypto.KeyGenerator
import javax.crypto.Mac
import javax.crypto.SecretKey
import javax.crypto.spec.SecretKeySpec

/**
 * Pure HMAC signing/verification abstraction so JVM unit tests can inject
 * [JvmHmacSigner] while production uses [AndroidKeystoreHmacSigner].
 */
interface HmacSigner {
    fun sign(payload: String): String
    fun verify(payload: String, expectedTag: String): Boolean
}

/**
 * Deterministic pure-JVM HMAC-SHA256 signer for unit testing.
 */
class JvmHmacSigner(private val secretBytes: ByteArray) : HmacSigner {

    override fun sign(payload: String): String {
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(secretBytes, "HmacSHA256"))
        val digest = mac.doFinal(payload.toByteArray(Charsets.UTF_8))
        return Base64.getEncoder().encodeToString(digest)
    }

    override fun verify(payload: String, expectedTag: String): Boolean {
        if (expectedTag.isBlank()) return false
        val actual = sign(payload)
        if (actual.isBlank()) return false
        return MessageDigest.isEqual(
            actual.toByteArray(Charsets.UTF_8),
            expectedTag.toByteArray(Charsets.UTF_8),
        )
    }
}

/**
 * Android Keystore backed HMAC-SHA256 signer using hardware/TEE-protected key
 * `studyhelper_vpn_hmac_key`. Never logs or exposes key material.
 */
class AndroidKeystoreHmacSigner : HmacSigner {

    override fun sign(payload: String): String {
        val key = getOrCreateKey() ?: return ""
        return runCatching {
            val mac = Mac.getInstance("HmacSHA256")
            mac.init(key)
            val digest = mac.doFinal(payload.toByteArray(Charsets.UTF_8))
            android.util.Base64.encodeToString(digest, android.util.Base64.NO_WRAP)
        }.getOrDefault("")
    }

    override fun verify(payload: String, expectedTag: String): Boolean {
        if (expectedTag.isBlank()) return false
        val actual = sign(payload)
        if (actual.isBlank()) return false
        return MessageDigest.isEqual(
            actual.toByteArray(Charsets.UTF_8),
            expectedTag.toByteArray(Charsets.UTF_8),
        )
    }

    private fun getOrCreateKey(): SecretKey? {
        return runCatching {
            val ks = KeyStore.getInstance(KEYSTORE_PROVIDER).apply { load(null) }
            val existing = ks.getKey(KEY_ALIAS, null) as? SecretKey
            if (existing != null) return@runCatching existing

            val keyGen = KeyGenerator.getInstance(
                KeyProperties.KEY_ALGORITHM_HMAC_SHA256,
                KEYSTORE_PROVIDER,
            )
            keyGen.init(
                KeyGenParameterSpec.Builder(
                    KEY_ALIAS,
                    KeyProperties.PURPOSE_SIGN or KeyProperties.PURPOSE_VERIFY,
                ).build(),
            )
            keyGen.generateKey()
        }.getOrNull()
    }

    companion object {
        const val KEY_ALIAS = "studyhelper_vpn_hmac_key"
        private const val KEYSTORE_PROVIDER = "AndroidKeyStore"
    }
}

/**
 * Signs and verifies stored VPN rules JSON using an HMAC-SHA256 tag so
 * manual SQLite tampering is detected cleanly.
 */
class RuleIntegrityManager(
    private val signer: HmacSigner = AndroidKeystoreHmacSigner(),
) {
    fun sign(payload: String): String = signer.sign(payload)

    fun verify(payload: String, expectedTag: String): Boolean = signer.verify(payload, expectedTag)
}
