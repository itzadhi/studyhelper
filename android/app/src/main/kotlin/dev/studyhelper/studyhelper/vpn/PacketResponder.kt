package dev.studyhelper.studyhelper.vpn

/**
 * Minimal, zero-storage IPv4/IPv6 header inspector & fast-fail responder.
 *
 * Reads ONLY the outer IP/transport header bytes needed to:
 * 1. Identify protocol (TCP / UDP / other) for fast-fail responses.
 * 2. Answer TCP SYN with RST+ACK and UDP with ICMP Port Unreachable so blocked
 *    apps fail immediately instead of draining battery with retry loops.
 *
 * Never logs, inspects payloads, or stores destination IPs/domains.
 */
object PacketResponder {

    const val PROTO_ICMPV4 = 1
    const val PROTO_TCP = 6
    const val PROTO_UDP = 17
    const val PROTO_ICMPV6 = 58

    data class PacketMeta(
        val ipVersion: Int,
        val protocol: Int,
        val isTcpSyn: Boolean,
    )

    fun inspectHeader(packet: ByteArray, length: Int): PacketMeta? {
        if (length < 20) return null
        val version = (packet[0].toInt() ushr 4) and 0x0F
        return when (version) {
            4 -> {
                val ihl = (packet[0].toInt() and 0x0F) * 4
                if (ihl < 20 || length < ihl) return null
                val proto = packet[9].toInt() and 0xFF
                val isSyn = proto == PROTO_TCP && length >= ihl + 14 &&
                    (packet[ihl + 13].toInt() and 0x12) == 0x02 // SYN=1, ACK=0
                PacketMeta(4, proto, isSyn)
            }
            6 -> {
                if (length < 40) return null
                val proto = packet[6].toInt() and 0xFF
                val isSyn = proto == PROTO_TCP && length >= 40 + 14 &&
                    (packet[40 + 13].toInt() and 0x12) == 0x02
                PacketMeta(6, proto, isSyn)
            }
            else -> null
        }
    }

    fun buildFastFailReply(packet: ByteArray, length: Int): ByteArray? {
        val meta = inspectHeader(packet, length) ?: return null
        return when (meta.ipVersion) {
            4 -> when {
                meta.isTcpSyn -> buildIpv4TcpRstAck(packet, length)
                meta.protocol == PROTO_UDP -> buildIpv4IcmpPortUnreachable(packet, length)
                else -> null
            }
            6 -> when {
                meta.isTcpSyn -> buildIpv6TcpRstAck(packet, length)
                meta.protocol == PROTO_UDP -> buildIpv6IcmpPortUnreachable(packet, length)
                else -> null
            }
            else -> null
        }
    }

    private fun buildIpv4TcpRstAck(packet: ByteArray, length: Int): ByteArray? {
        val ihl = (packet[0].toInt() and 0x0F) * 4
        if (length < ihl + 20) return null

        val out = ByteArray(40)
        // IPv4 header
        out[0] = 0x45.toByte()
        out[1] = 0x00
        writeShort(out, 2, 40)
        out[6] = 0x40 // DF
        out[8] = 64 // TTL
        out[9] = PROTO_TCP.toByte()
        // Swap src (12..15) and dst (16..19)
        System.arraycopy(packet, 16, out, 12, 4)
        System.arraycopy(packet, 12, out, 16, 4)
        writeShort(out, 10, ipv4HeaderChecksum(out, 20))

        // TCP header at offset 20
        // Swap srcPort (ihl..ihl+1) and dstPort (ihl+2..ihl+3)
        System.arraycopy(packet, ihl + 2, out, 20, 2)
        System.arraycopy(packet, ihl, out, 22, 2)
        val seq = readInt(packet, ihl + 4)
        // seq = 0, ack = clientSeq + 1
        writeInt(out, 24, 0)
        writeInt(out, 28, seq + 1)
        out[32] = 0x50 // data offset = 5 (20 bytes)
        out[33] = 0x14 // RST | ACK
        writeShort(out, 34, 0) // window
        val tcpCsum = tcpIpv4Checksum(out, 20, 20)
        writeShort(out, 36, tcpCsum)
        return out
    }

    private fun buildIpv4IcmpPortUnreachable(packet: ByteArray, length: Int): ByteArray? {
        val ihl = (packet[0].toInt() and 0x0F) * 4
        val quotedLen = minOf(length, ihl + 8)
        if (quotedLen < ihl + 8) return null

        val totalLen = 20 + 8 + quotedLen
        val out = ByteArray(totalLen)
        out[0] = 0x45.toByte()
        writeShort(out, 2, totalLen)
        out[6] = 0x40
        out[8] = 64
        out[9] = PROTO_ICMPV4.toByte()
        System.arraycopy(packet, 16, out, 12, 4)
        System.arraycopy(packet, 12, out, 16, 4)
        writeShort(out, 10, ipv4HeaderChecksum(out, 20))

        // ICMP Type 3 (Dest Unreachable), Code 3 (Port Unreachable)
        out[20] = 3
        out[21] = 3
        System.arraycopy(packet, 0, out, 28, quotedLen)
        writeShort(out, 22, onesComplementSum(out, 20, 8 + quotedLen))
        return out
    }

    private fun buildIpv6TcpRstAck(packet: ByteArray, length: Int): ByteArray? {
        if (length < 60) return null
        val out = ByteArray(60)
        out[0] = 0x60
        writeShort(out, 4, 20) // payload length
        out[6] = PROTO_TCP.toByte()
        out[7] = 64 // hop limit
        System.arraycopy(packet, 24, out, 8, 16) // src = original dst
        System.arraycopy(packet, 8, out, 24, 16) // dst = original src

        System.arraycopy(packet, 42, out, 40, 2) // srcPort
        System.arraycopy(packet, 40, out, 42, 2) // dstPort
        val seq = readInt(packet, 44)
        writeInt(out, 48, seq + 1)
        out[52] = 0x50
        out[53] = 0x14 // RST | ACK
        val csum = ipv6UpperChecksum(out, PROTO_TCP, 40, 20)
        writeShort(out, 56, csum)
        return out
    }

    private fun buildIpv6IcmpPortUnreachable(packet: ByteArray, length: Int): ByteArray? {
        if (length < 48) return null
        val quotedLen = minOf(length, 48)
        val icmpLen = 8 + quotedLen
        val out = ByteArray(40 + icmpLen)
        out[0] = 0x60
        writeShort(out, 4, icmpLen)
        out[6] = PROTO_ICMPV6.toByte()
        out[7] = 64
        System.arraycopy(packet, 24, out, 8, 16)
        System.arraycopy(packet, 8, out, 24, 16)

        out[40] = 1 // ICMPv6 Dest Unreachable
        out[41] = 4 // Port Unreachable
        System.arraycopy(packet, 0, out, 48, quotedLen)
        val csum = ipv6UpperChecksum(out, PROTO_ICMPV6, 40, icmpLen)
        writeShort(out, 42, csum)
        return out
    }

    private fun ipv4HeaderChecksum(buf: ByteArray, len: Int): Int =
        onesComplementSum(buf, 0, len)

    private fun tcpIpv4Checksum(buf: ByteArray, tcpOffset: Int, tcpLen: Int): Int {
        var sum = 0
        // Pseudo-header: src (12..15), dst (16..19), proto, tcpLen
        for (i in 12 until 20 step 2) {
            sum += ((buf[i].toInt() and 0xFF) shl 8) or (buf[i + 1].toInt() and 0xFF)
        }
        sum += PROTO_TCP
        sum += tcpLen
        return finishChecksum(sum, buf, tcpOffset, tcpLen)
    }

    private fun ipv6UpperChecksum(
        buf: ByteArray,
        nextHeader: Int,
        upperOffset: Int,
        upperLen: Int,
    ): Int {
        var sum = 0
        for (i in 8 until 40 step 2) {
            sum += ((buf[i].toInt() and 0xFF) shl 8) or (buf[i + 1].toInt() and 0xFF)
        }
        sum += (upperLen ushr 16) and 0xFFFF
        sum += upperLen and 0xFFFF
        sum += nextHeader
        return finishChecksum(sum, buf, upperOffset, upperLen)
    }

    private fun onesComplementSum(buf: ByteArray, offset: Int, len: Int): Int =
        finishChecksum(0, buf, offset, len)

    private fun finishChecksum(initial: Int, buf: ByteArray, offset: Int, len: Int): Int {
        var sum = initial
        var i = offset
        val end = offset + len
        while (i + 1 < end) {
            sum += ((buf[i].toInt() and 0xFF) shl 8) or (buf[i + 1].toInt() and 0xFF)
            i += 2
        }
        if (i < end) {
            sum += (buf[i].toInt() and 0xFF) shl 8
        }
        while ((sum ushr 16) != 0) {
            sum = (sum and 0xFFFF) + (sum ushr 16)
        }
        return sum.inv() and 0xFFFF
    }

    private fun writeShort(buf: ByteArray, offset: Int, value: Int) {
        buf[offset] = ((value ushr 8) and 0xFF).toByte()
        buf[offset + 1] = (value and 0xFF).toByte()
    }

    private fun readInt(buf: ByteArray, offset: Int): Int {
        return ((buf[offset].toInt() and 0xFF) shl 24) or
            ((buf[offset + 1].toInt() and 0xFF) shl 16) or
            ((buf[offset + 2].toInt() and 0xFF) shl 8) or
            (buf[offset + 3].toInt() and 0xFF)
    }

    private fun writeInt(buf: ByteArray, offset: Int, value: Int) {
        buf[offset] = ((value ushr 24) and 0xFF).toByte()
        buf[offset + 1] = ((value ushr 16) and 0xFF).toByte()
        buf[offset + 2] = ((value ushr 8) and 0xFF).toByte()
        buf[offset + 3] = (value and 0xFF).toByte()
    }
}
