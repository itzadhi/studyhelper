package dev.studyhelper.studyhelper.vpn

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class PacketResponderTest {

    @Test
    fun `builds IPv4 TCP RST+ACK for SYN packet and ICMP unreachable for UDP`() {
        // Minimal 40-byte IPv4 TCP SYN packet
        val syn = ByteArray(40)
        syn[0] = 0x45.toByte()
        syn[3] = 40
        syn[9] = PacketResponder.PROTO_TCP.toByte()
        // src 10.215.173.1 -> dst 93.184.216.34
        syn[12] = 10; syn[13] = 215.toByte(); syn[14] = 173.toByte(); syn[15] = 1
        syn[16] = 93; syn[17] = 184.toByte(); syn[18] = 216.toByte(); syn[19] = 34
        // srcPort 12345, dstPort 443
        syn[20] = 0x30; syn[21] = 0x39
        syn[22] = 0x01; syn[23] = 0xBB.toByte()
        syn[32] = 0x50
        syn[33] = 0x02 // SYN

        val reply = PacketResponder.buildFastFailReply(syn, syn.size)
        assertNotNull(reply)
        assertEquals(40, reply!!.size)
        assertEquals(0x14, reply[33].toInt() and 0xFF) // RST | ACK
        // Swapped dst IP == original src 10.215.173.1
        assertEquals(10, reply[16].toInt() and 0xFF)

        // Minimal 28-byte IPv4 UDP packet
        val udp = ByteArray(28)
        udp[0] = 0x45.toByte()
        udp[3] = 28
        udp[9] = PacketResponder.PROTO_UDP.toByte()
        udp[12] = 10; udp[13] = 215.toByte(); udp[14] = 173.toByte(); udp[15] = 1
        udp[16] = 8; udp[17] = 8; udp[18] = 8; udp[19] = 8
        val udpReply = PacketResponder.buildFastFailReply(udp, udp.size)
        assertNotNull(udpReply)
        assertEquals(PacketResponder.PROTO_ICMPV4, udpReply!![9].toInt() and 0xFF)
        assertEquals(3, udpReply[20].toInt() and 0xFF) // Dest Unreachable
        assertEquals(3, udpReply[21].toInt() and 0xFF) // Port Unreachable
    }

    @Test
    fun `builds IPv6 TCP RST+ACK for SYN packet and ignores malformed packets`() {
        val syn6 = ByteArray(60)
        syn6[0] = 0x60
        syn6[5] = 20
        syn6[6] = PacketResponder.PROTO_TCP.toByte()
        syn6[8] = 0xFD.toByte()
        syn6[24] = 0x20; syn6[25] = 0x01
        syn6[52] = 0x50
        syn6[53] = 0x02 // SYN

        val reply = PacketResponder.buildFastFailReply(syn6, syn6.size)
        assertNotNull(reply)
        assertEquals(60, reply!!.size)
        assertEquals(0x14, reply[53].toInt() and 0xFF)
        assertTrue((reply[24].toInt() and 0xFF) == 0xFD)

        assertNull(PacketResponder.buildFastFailReply(ByteArray(10), 10))
    }
}
