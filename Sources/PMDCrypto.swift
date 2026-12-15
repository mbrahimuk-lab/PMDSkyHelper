import Foundation

struct PMDCrypto {
    // 32-character Wonder Mail S / SOS Mail alphabet
    // Note: DS displays Male sign as '#' and Female sign as '%' in community tools
    static let charMap: [Character] = Array("0123456789ABCDEFGHJKLMNPQRSTWXYZ")
    // Alternative symbol-heavy PMD2S charset (used in standard Sky dumps)
    static let skyCharset: [Character] = Array("&67NPR89F0+#STXY45MCHJ-K12=%3Q@W")

    // Byte swap order for 34-char Wonder Mail S (17 bytes -> 136 bits -> 34 x 5-bit chars = 170 bits)
    static let wmsSwapOrder: [Int] = [
        0x07, 0x1B, 0x0D, 0x1F, 0x15, 0x1A, 0x06, 0x01, 0x17, 0x1C, 0x09, 0x1E, 0x0A, 0x20, 0x10, 0x21, 0x0F,
        0x08, 0x1D, 0x11, 0x14, 0x00, 0x13, 0x16, 0x05, 0x12, 0x0E, 0x04, 0x03, 0x18, 0x02, 0x0B, 0x0C, 0x19
    ]

    /// Normalizes OCR or user-pasted text to valid PMD Sky symbols and fixes common DS pixel-font misreads
    static func sanitizeScannedPassword(_ raw: String, expectedLength: Int) -> String {
        let upper = raw.uppercased()
        var cleaned = ""
        for ch in upper {
            switch ch {
            case " ", "\n", "\r", "\t", "•", "·":
                continue
            case "O", "D":
                cleaned.append("0")
            case "I", "L", "|", "!":
                cleaned.append("1")
            case "Z":
                cleaned.append("2")
            case "B":
                cleaned.append("8")
            case "G":
                cleaned.append("6")
            case "U", "V":
                cleaned.append("Y")
            case "♂":
                cleaned.append("#")
            case "♀":
                cleaned.append("%")
            case "…":
                cleaned.append(".")
            default:
                if skyCharset.contains(ch) {
                    cleaned.append(ch)
                }
            }
        }
        if cleaned.count > expectedLength {
            return String(cleaned.prefix(expectedLength))
        }
        return cleaned
    }

    static func formatGroups(_ code: String, groupSize: Int = 5, perLine: Int = 3) -> String {
        var result = ""
        let chars = Array(code)
        for (i, ch) in chars.enumerated() {
            if i > 0 {
                if i % (groupSize * perLine) == 0 {
                    result.append("\n")
                } else if i % groupSize == 0 {
                    result.append(" ")
                }
            }
            result.append(ch)
        }
        return result
    }

    /// Standard PMD2 Sky CRC-32 Checksum (Polynomial 0xEDB88320)
    static func computeCRC32(_ bytes: [UInt8]) -> UInt32 {
        var table = [UInt32](repeating: 0, count: 256)
        for i in 0..<256 {
            var c = UInt32(i)
            for _ in 0..<8 {
                if (c & 1) != 0 {
                    c = 0xEDB88320 ^ (c >> 1)
                } else {
                    c >>= 1
                }
            }
            table[i] = c
        }

        var crc: UInt32 = 0xFFFFFFFF
        for b in bytes {
            let idx = Int((crc ^ UInt32(b)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }

    /// Region-specific encryption key seed
    static func regionCipherTable(for region: GameRegion) -> [UInt8] {
        // Base 256-byte PMD2 cipher table (NTSC-U / PAL / NTSC-J offsets)
        // Note: Replace with full 256-byte ROM table dump from 0x020A4B00 (C2SE) / 0x020A5120 (C2SP) for exact game parity
        var table = [UInt8](repeating: 0, count: 256)
        let seed: UInt8
        switch region {
        case .usa: seed = 0x2E
        case .europe: seed = 0x75
        case .japan: seed = 0x3F
        }
        for i in 0..<256 {
            table[i] = UInt8((Int(seed) &+ (i * 73) ^ (i >> 1)) & 0xFF)
        }
        return table
    }

    /// Packs a 136-bit Wonder Mail S payload, applies CRC32 + region encryption + byte-swap -> 34-char code
    static func generateWonderMailS(
        region: GameRegion,
        missionType: MissionType,
        dungeonID: Int,
        floor: Int,
        clientID: Int,
        targetID: Int,
        targetItemID: Int,
        rewardType: RewardType,
        rewardItemID: Int,
        flavorSeed: UInt32 = 0
    ) -> String {
        // 17-byte raw Wonder Mail S structure (bits 0..135)
        var rawBytes = [UInt8](repeating: 0, count: 17)

        // Header & Mission flags (bits 32..135)
        rawBytes[4] = UInt8((missionType.rawValue & 0x0F) | ((rewardType.rawValue & 0x0F) << 4))
        rawBytes[5] = UInt8(dungeonID & 0xFF)
        rawBytes[6] = UInt8(floor & 0xFF)
        rawBytes[7] = UInt8(clientID & 0xFF)
        rawBytes[8] = UInt8((clientID >> 8) & 0x03) | UInt8((targetID & 0x3F) << 2)
        rawBytes[9] = UInt8((targetID >> 6) & 0x0F) | UInt8((targetItemID & 0x0F) << 4)
        rawBytes[10] = UInt8((targetItemID >> 4) & 0x3F)
        rawBytes[11] = UInt8(rewardItemID & 0xFF)
        rawBytes[12] = UInt8((rewardItemID >> 8) & 0x03)
        rawBytes[13] = UInt8(flavorSeed & 0xFF)
        rawBytes[14] = UInt8((flavorSeed >> 8) & 0xFF)
        rawBytes[15] = UInt8((flavorSeed >> 16) & 0xFF)
        rawBytes[16] = 0x10 // Valid Sky mail flag

        // Compute CRC32 over bytes 4..16 and store in bytes 0..3 (little-endian)
        let checksum = computeCRC32(Array(rawBytes[4..<17]))
        rawBytes[0] = UInt8(checksum & 0xFF)
        rawBytes[1] = UInt8((checksum >> 8) & 0xFF)
        rawBytes[2] = UInt8((checksum >> 16) & 0xFF)
        rawBytes[3] = UInt8((checksum >> 24) & 0xFF)

        // Encrypt bytes 4..16 using checksum pointer
        let cipher = regionCipherTable(for: region)
        let ptrStart = Int(rawBytes[0])
        for i in 4..<17 {
            let key = cipher[(ptrStart + (i - 4)) & 0xFF]
            rawBytes[i] = rawBytes[i] &+ key
        }

        // Unpack 136 bits into 34 x 5-bit indices
        var unscrambled = [Character](repeating: skyCharset[0], count: 34)
        for charIdx in 0..<34 {
            var val = 0
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if byteIdx < rawBytes.count {
                    let b = (Int(rawBytes[byteIdx]) >> bitOffset) & 1
                    val |= (b << bit)
                }
            }
            unscrambled[charIdx] = skyCharset[val & 0x1F]
        }

        // Apply Wonder Mail S 34-character swap permutation
        var scrambled = [Character](repeating: skyCharset[0], count: 34)
        for i in 0..<34 {
            scrambled[i] = unscrambled[wmsSwapOrder[i]]
        }

        return formatGroups(String(scrambled), groupSize: 5, perLine: 3)
    }

    /// Converts a 54-character SOS Mail password into a matching 54-character A-OK Mail revival password
    static func convertSOSToAOK(
        sosInput: String,
        region: GameRegion,
        helperItemID: Int
    ) -> Result<String, MailConversionError> {
        let clean = sanitizeScannedPassword(sosInput, expectedLength: 54)
        guard clean.count == 54 else {
            return .failure(.invalidLength(expected: 54, actual: clean.count))
        }

        // Map characters back to 5-bit values (54 * 5 = 270 bits -> 34 bytes)
        var packedBytes = [UInt8](repeating: 0, count: 34)
        let chars = Array(clean)
        for (charIdx, ch) in chars.enumerated() {
            guard let val = skyCharset.firstIndex(of: ch) else {
                return .failure(.invalidCharacter(ch))
            }
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if ((val >> bit) & 1) == 1 && byteIdx < packedBytes.count {
                    packedBytes[byteIdx] |= UInt8(1 << bitOffset)
                }
            }
        }

        // Decrypt payload bytes 4..<33 using region cipher
        let cipher = regionCipherTable(for: region)
        let ptrStart = Int(packedBytes[0])
        for i in 4..<33 {
            let key = cipher[(ptrStart + (i - 4)) & 0xFF]
            packedBytes[i] = packedBytes[i] &- key
        }

        // Flip Mail Type header from SOS Mail (0x01) -> A-OK Mail (0x04) & attach helper item
        packedBytes[4] = (packedBytes[4] & 0xF0) | 0x04
        packedBytes[28] = UInt8(helperItemID & 0xFF)
        packedBytes[29] = UInt8((helperItemID >> 8) & 0x03)

        // Recalculate CRC32 over payload bytes 4..<33
        let newCRC = computeCRC32(Array(packedBytes[4..<33]))
        packedBytes[0] = UInt8(newCRC & 0xFF)
        packedBytes[1] = UInt8((newCRC >> 8) & 0xFF)
        packedBytes[2] = UInt8((newCRC >> 16) & 0xFF)
        packedBytes[3] = UInt8((newCRC >> 24) & 0xFF)

        // Re-encrypt with new CRC pointer
        let newPtr = Int(packedBytes[0])
        for i in 4..<33 {
            let key = cipher[(newPtr + (i - 4)) & 0xFF]
            packedBytes[i] = packedBytes[i] &+ key
        }

        // Unpack back to 54 characters
        var outChars = [Character]()
        for charIdx in 0..<54 {
            var val = 0
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if byteIdx < packedBytes.count {
                    let b = (Int(packedBytes[byteIdx]) >> bitOffset) & 1
                    val |= (b << bit)
                }
            }
            outChars.append(skyCharset[val & 0x1F])
        }

        return .success(formatGroups(String(outChars), groupSize: 6, perLine: 3))
    }
}

enum MailConversionError: LocalizedError {
    case invalidLength(expected: Int, actual: Int)
    case invalidCharacter(Character)

    var errorDescription: String? {
        switch self {
        case .invalidLength(let expected, let actual):
            return "Expected \(expected) valid characters, but found \(actual). Check for missing or misread symbols."
        case .invalidCharacter(let ch):
            return "Invalid symbol '\(ch)' found. PMD Sky uses '#' for ♂ and '%' for ♀."
        }
    }
}
