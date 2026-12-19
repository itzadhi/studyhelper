package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class RuleIntegrityTest {

    private val testKey = "studyhelper-test-hmac-secret-256b".toByteArray(Charsets.UTF_8)

    @Test
    fun `signs and verifies valid VPN rules JSON deterministically`() {
        val manager = RuleIntegrityManager(JvmHmacSigner(testKey))
        val payload = """{"quickBlockEnabled":true,"blockedPackages":["com.instagram.android"]}"""

        val tag = manager.sign(payload)
        assertTrue(tag.isNotBlank())
        assertTrue(manager.verify(payload, tag))
    }

    @Test
    fun `rejects tampered payload, modified tag, blank tag, or mismatched key`() {
        val manager = RuleIntegrityManager(JvmHmacSigner(testKey))
        val otherManager = RuleIntegrityManager(
            JvmHmacSigner("another-secret-key-for-mismatch".toByteArray(Charsets.UTF_8)),
        )
        val payload = """{"quickBlockEnabled":true,"blockedPackages":["com.instagram.android"]}"""
        val tag = manager.sign(payload)

        assertFalse(manager.verify("""{"quickBlockEnabled":false,"blockedPackages":[]}""", tag))
        assertFalse(manager.verify(payload, tag.dropLast(2) + "AA"))
        assertFalse(manager.verify(payload, ""))
        assertFalse(manager.verify(payload, "   "))
        assertNotEquals(tag, otherManager.sign(payload))
        assertFalse(otherManager.verify(payload, tag))
    }
}
