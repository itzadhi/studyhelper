package dev.studyhelper.studyhelper.vpn

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import java.security.MessageDigest
import javax.crypto.KeyGenerator
import javax.crypto.Mac
import javax.crypto.SecretKey

/**
 * Keystore-backed HMAC-SHA256 integrity helper for stored VPN rules.
 * Never logs or exposes the key.
 */
object VpnRulesIntegrity {

    private const val KEY_ALIAS = "studyhelper_vpn_rules_hmac_v1"
    private const val KEYSTORE_PROVIDER = "AndroidKeyStore"

    fun sign(payload: String): String {
        val key = getOrCreateKey() ?: return ""
        return runCatching {
            val mac = Mac.getInstance("HmacSHA256")
            mac.init(key)
            val digest = mac.doFinal(payload.toByteArray(Charsets.UTF_8))
            Base64.encodeToString(digest, Base64.NO_WRAP)
        }.getOrDefault("")
    }

    fun verify(payload: String, expectedTag: String): Boolean {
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
}
