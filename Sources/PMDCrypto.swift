import Foundation

struct PMDCrypto {
    // PMD2 Sky 32-character password alphabet ('#' = Male ♂, '%' = Female ♀)
    static let skyCharset: [Character] = Array("&67NPR89F0+#STXY45MCHJ-K12=%3Q@W")

    // Display symbols matching the 3DS touch keyboard
    static let displayCharset: [Character] = Array("&67NPR89F0+♂STXY45MCHJ-K12=%3Q@W")

    // Public-domain WMSParser tables (lorcan2440/PMD2-Sky-Wonder-Mail-S-Generator, wm.js).
    static let euOrder = [0x0E, 0x04, 0x03, 0x18, 0x09, 0x1E, 0x0A, 0x20, 0x10, 0x21, 0x14, 0x00, 0x13, 0x16, 0x05, 0x12,
        0x06, 0x01, 0x17, 0x1C, 0x07, 0x1B, 0x0D, 0x1F, 0x15, 0x1A, 0x02, 0x0B, 0x0C, 0x19, 0x0F, 0x08,
        0x1D, 0x11]
    static let naOrder = [0x07, 0x1B, 0x0D, 0x1F, 0x15, 0x1A, 0x06, 0x01, 0x17, 0x1C, 0x09, 0x1E, 0x0A, 0x20, 0x10, 0x21,
        0x0F, 0x08, 0x1D, 0x11, 0x14, 0x00, 0x13, 0x16, 0x05, 0x12, 0x0E, 0x04, 0x03, 0x18, 0x02, 0x0B,
        0x0C, 0x19]
    static let skyKey: [UInt8] = [0x2E, 0x75, 0x3F, 0x99, 0x09, 0x6C, 0xBC, 0x61, 0x7C, 0x2A, 0x96, 0x4A, 0xF4, 0x6D, 0x29, 0xFA,
        0x90, 0x14, 0x9D, 0x33, 0x6F, 0xCB, 0x49, 0x3C, 0x48, 0x80, 0x7B, 0x46, 0x67, 0x01, 0x17, 0x59,
        0xB8, 0xFA, 0x70, 0xC0, 0x44, 0x78, 0x48, 0xFB, 0x26, 0x80, 0x81, 0xFC, 0xFD, 0x61, 0x70, 0xC7,
        0xFE, 0xA8, 0x70, 0x28, 0x6C, 0x9C, 0x07, 0xA4, 0xCB, 0x3F, 0x70, 0xA3, 0x8C, 0xD6, 0xFF, 0xB0,
        0x7A, 0x3A, 0x35, 0x54, 0xE9, 0x9A, 0x3B, 0x61, 0x16, 0x41, 0xE9, 0xA3, 0x90, 0xA3, 0xE9, 0xEE,
        0x0E, 0xFA, 0xDC, 0x9B, 0xD6, 0xFB, 0x24, 0xB5, 0x41, 0x9A, 0x20, 0xBA, 0xB3, 0x51, 0x7A, 0x36,
        0x3E, 0x60, 0x0E, 0x3D, 0x02, 0xB0, 0x34, 0x57, 0x69, 0x81, 0xEB, 0x67, 0xF3, 0xEB, 0x8C, 0x47,
        0x93, 0xCE, 0x2A, 0xAF, 0x35, 0xF4, 0x74, 0x87, 0x50, 0x2C, 0x39, 0x68, 0xBB, 0x47, 0x1A, 0x02,
        0xA3, 0x93, 0x64, 0x2E, 0x8C, 0xAD, 0xB1, 0xC4, 0x61, 0x04, 0x5F, 0xBD, 0x59, 0x21, 0x1C, 0xE7,
        0x0E, 0x29, 0x26, 0x97, 0x70, 0xA9, 0xCD, 0x18, 0xA3, 0x7B, 0x74, 0x70, 0x96, 0xDE, 0xA6, 0x72,
        0xDD, 0x13, 0x93, 0xAA, 0x90, 0x6C, 0xA7, 0xB5, 0x76, 0x2F, 0xA8, 0x7A, 0xC8, 0x81, 0x06, 0xBB,
        0x85, 0x75, 0x11, 0x0C, 0xD2, 0xD1, 0xC9, 0xF8, 0x81, 0x70, 0xEE, 0xC8, 0x71, 0x53, 0x3D, 0xAF,
        0x76, 0xCB, 0x0D, 0xC1, 0x56, 0x28, 0xE8, 0x3C, 0x61, 0x64, 0x4B, 0xB8, 0xEF, 0x3B, 0x41, 0x09,
        0x72, 0x07, 0x50, 0xAD, 0xF3, 0x2E, 0x5C, 0x43, 0xFF, 0xC3, 0xB3, 0x32, 0x7A, 0x3E, 0x9C, 0xA3,
        0xC2, 0xAB, 0x10, 0x60, 0x99, 0xFB, 0x08, 0x8A, 0x90, 0x57, 0x8A, 0x7F, 0x61, 0x90, 0x21, 0x88,
        0x55, 0xE8, 0xFC, 0x4B, 0x0D, 0x4A, 0x7A, 0x48, 0xC9, 0xB0, 0xC7, 0xA6, 0xD0, 0x04, 0x7E, 0x05]
    // The National Dex and EoS species tables diverge after Unown.
    static let mailSpecies: [Int: Int] = [1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10, 12: 12, 16: 16, 25: 25, 26: 26, 37: 37, 38: 38, 39: 39, 40: 40, 52: 52, 54: 54, 58: 58, 59: 59, 63: 63, 65: 65, 66: 66, 74: 74, 92: 92, 94: 94, 104: 104, 113: 113, 115: 115, 123: 123, 131: 131, 132: 132, 133: 133, 134: 134, 135: 135, 136: 136, 143: 143, 144: 144, 145: 145, 146: 146, 147: 147, 149: 149, 150: 150, 151: 151, 152: 152, 155: 155, 158: 158, 172: 172, 175: 175, 179: 179, 183: 183, 196: 196, 197: 197, 212: 223, 214: 241, 215: 242, 216: 243, 228: 255, 231: 258, 243: 270, 244: 271, 245: 272, 246: 273, 248: 275, 249: 276, 250: 277, 251: 278, 252: 280, 255: 283, 258: 286, 261: 289, 280: 308, 282: 310, 300: 328, 302: 330, 303: 331, 304: 332, 309: 337, 328: 356, 330: 358, 333: 361, 355: 387, 359: 391, 361: 393, 371: 403, 373: 405, 374: 406, 376: 408, 377: 409, 378: 410, 379: 411, 380: 412, 381: 413, 382: 414, 383: 415, 384: 416, 385: 417, 386: 418, 387: 422, 390: 425, 393: 428, 396: 431, 403: 438, 405: 440, 418: 457, 427: 469, 443: 485, 445: 487, 446: 488, 447: 489, 448: 490, 453: 495, 461: 503, 470: 512, 471: 513, 475: 517, 477: 519, 478: 520, 479: 521, 480: 522, 481: 523, 482: 524, 483: 525, 484: 526, 485: 527, 486: 528, 487: 529, 488: 530, 489: 531, 490: 532, 491: 533, 492: 534]

    static func cryptMail(_ bytes: inout [UInt8], decrypt: Bool) {
        let start = Int(bytes[0])
        let reset = 8 + start / 16 + start % 16
        var offset = 0
        for index in 4..<21 {
            if offset == reset { offset = 0 }
            let key = skyKey[(start + (start.isMultiple(of: 2) ? -offset : offset)) & 255]
            bytes[index] = decrypt ? bytes[index] &- key : bytes[index] &+ key
            offset += 1
        }
    }

    static let sosSwapOrder: [Int] = [
        0x0E, 0x04, 0x09, 0x18, 0x2B, 0x23, 0x03, 0x2F, 0x1B, 0x15, 0x27, 0x0B, 0x31, 0x0F, 0x1D, 0x34, 0x21, 0x02,
        0x26, 0x30, 0x13, 0x29, 0x07, 0x1F, 0x19, 0x2D, 0x05, 0x22, 0x11, 0x33, 0x0C, 0x25, 0x16, 0x35, 0x00, 0x2A,
        0x14, 0x2E, 0x08, 0x20, 0x12, 0x32, 0x0A, 0x24, 0x17, 0x2C, 0x01, 0x1E, 0x10, 0x28, 0x06, 0x1C, 0x0D, 0x1A
    ]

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
            default:
                if skyCharset.contains(ch) {
                    cleaned.append(ch)
                }
            }
        }
        return cleaned.count > expectedLength ? String(cleaned.prefix(expectedLength)) : cleaned
    }

    static func toDisplaySymbols(_ raw: String) -> String {
        raw.replacingOccurrences(of: "#", with: "♂").replacingOccurrences(of: "%", with: "♀")
    }

    static func stripFormatting(_ text: String) -> String {
        text.filter { !$0.isWhitespace }
    }

    static func formatGroups(_ code: String, groupSize: Int = 5, perLine: Int = 3) -> String {
        var result = ""
        for (i, ch) in Array(code).enumerated() {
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

    static func computeCRC32(_ bytes: [UInt8]) -> UInt32 {
        var table = [UInt32](repeating: 0, count: 256)
        for i in 0..<256 {
            var c = UInt32(i)
            for _ in 0..<8 {
                c = (c & 1) != 0 ? (0xEDB88320 ^ (c >> 1)) : (c >> 1)
            }
            table[i] = c
        }
        var crc: UInt32 = 0xFFFFFFFF
        for b in bytes {
            crc = table[Int((crc ^ UInt32(b)) & 0xFF)] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }

    static func regionHeaderByte(for region: GameRegion) -> UInt8 {
        switch region {
        case .usa: return 0x10
        case .europe: return 0x11
        case .japan: return 0x12
        }
    }

    static let customROMTable: [UInt8] = [0x5C, 0xDA, 0x09, 0x02, 0x01, 0x00, 0x02, 0x00, 0x8C, 0x01, 0x00, 0x00, 0x08, 0x00, 0x00, 0x00, 0x74, 0xDA, 0x09, 0x02, 0x01, 0x00, 0x02, 0x00, 0x8D, 0x01, 0x00, 0x00, 0x08, 0x00, 0x00, 0x00, 0x40, 0xDC, 0x09, 0x02, 0x01, 0x00, 0x02, 0x00, 0x8E, 0x01, 0x00, 0x00, 0x08, 0x00, 0x00, 0x00, 0x5C, 0xDC, 0x09, 0x02, 0x01, 0x00, 0x02, 0x00, 0x8F, 0x01, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00, 0xB0, 0xDC, 0x09, 0x02, 0x01, 0x00, 0x04, 0x00, 0x97, 0x01, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0xC8, 0xD8, 0x09, 0x02, 0x01, 0x00, 0x04, 0x00, 0xB7, 0x01, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x68, 0xD9, 0x09, 0x02, 0x01, 0x00, 0x04, 0x00, 0xD7, 0x01, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x1C, 0xDA, 0x09, 0x02, 0x01, 0x00, 0x04, 0x00, 0xF7, 0x01, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x34, 0xDB, 0x09, 0x02, 0x01, 0x00, 0x04, 0x00, 0x17, 0x02, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0xBC, 0xDA, 0x09, 0x02, 0x01, 0x00, 0x04, 0x00, 0x37, 0x02, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0xD4, 0xDA, 0x09, 0x02, 0x01, 0x00, 0x05, 0x00, 0x57, 0x02, 0x00, 0x00, 0x40, 0x01, 0x00, 0x00, 0xE8, 0xDC, 0x09, 0x02, 0x01, 0x00, 0x05, 0x00, 0x7F, 0x02, 0x00, 0x00, 0x40, 0x01, 0x00, 0x00, 0x58, 0xDD, 0x09, 0x02, 0x03, 0x00, 0x05, 0x00, 0x02, 0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x6C, 0xD7, 0x09, 0x02, 0x07, 0x00, 0x02, 0x00, 0x08, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00, 0x88, 0xD5, 0x09, 0x02, 0x07, 0x00, 0x02, 0x00, 0x14, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00, 0x64, 0xD5, 0x09, 0x02, 0x07, 0x00, 0x02, 0x00, 0x20, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00]

    static func cipherTable() -> [UInt8] {
        if customROMTable.count == 256 {
            return customROMTable
        }
        var fallback = [UInt8](repeating: 0, count: 256)
        for i in 0..<256 {
            fallback[i] = UInt8((0x2E &+ (i * 73) ^ (i >> 1)) & 0xFF)
        }
        return fallback
    }

    /// Validates whether a scanned 54-char SOS Mail passes the game's CRC-32 checksum (used for Camera OCR auto-lock)
    static func isValidSOSChecksum(_ sosInput: String) -> Bool {
        let clean = sanitizeScannedPassword(sosInput, expectedLength: 54)
        guard clean.count == 54 else { return false }

        let scrambledChars = Array(clean)
        var unscrambledChars = [Character](repeating: skyCharset[0], count: 54)
        for i in 0..<54 {
            unscrambledChars[sosSwapOrder[i]] = scrambledChars[i]
        }

        var packedBytes = [UInt8](repeating: 0, count: 34)
        for (charIdx, ch) in unscrambledChars.enumerated() {
            guard let val = skyCharset.firstIndex(of: ch) else { return false }
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if ((val >> bit) & 1) == 1 && byteIdx < packedBytes.count {
                    packedBytes[byteIdx] |= UInt8(1 << bitOffset)
                }
            }
        }

        let storedCRC = UInt32(packedBytes[0])
            | (UInt32(packedBytes[1]) << 8)
            | (UInt32(packedBytes[2]) << 16)
            | (UInt32(packedBytes[3]) << 24)

        let cipher = cipherTable()
        let ptrStart = Int(packedBytes[0])
        for i in 4..<33 {
            packedBytes[i] = packedBytes[i] &- cipher[(ptrStart + (i - 4)) & 0xFF]
        }

        let computedCRC = computeCRC32(Array(packedBytes[4..<33]))
        return storedCRC == computedCRC
    }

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
        guard region != .japan, let client = mailSpecies[clientID],
              let target = mailSpecies[targetID], (1...99).contains(floor),
              (1...255).contains(dungeonID) else { return "" }
        let type = missionType.rawValue
        let recipient = [0,3,4,5,6,7].contains(type) ? client : target
        let reward = rewardType.rawValue
        let prize = reward >= 5 ? client : (reward == 0 ? 109 : rewardItemID)
        let item = [4,6,7,9].contains(type) ? targetItemID : 109
        var bytes = [UInt8](repeating: 0, count: 22)
        var cursor = 32
        func put(_ value: Int, _ width: Int) {
            for bit in 0..<width {
                bytes[cursor / 8] |= UInt8((value >> bit) & 1) << (cursor % 8)
                cursor += 1
            }
        }
        put(4,4); put(type,4); put(0,4)
        put(type == 10 ? 81 : client,11); put(recipient,11); put(0,11)
        put(item,10); put(reward,4); put(prize,11)
        put(0,12); put(Int(flavorSeed),24); put(dungeonID,8); put(floor,8)
        put(0,8); put(0,8)
        let crc = computeCRC32(Array(bytes[4..<21]))
        for i in 0..<4 { bytes[i] = UInt8(truncatingIfNeeded: crc >> (8*i)) }
        cryptMail(&bytes, decrypt: false)
        let order = region == .europe ? euOrder : naOrder
        var chars = Array(repeating: Character(" "), count: 34)
        for i in 0..<34 {
            let start = 5*i
            let word = Int(bytes[start/8]) | (Int(bytes[start/8+1]) << 8)
            chars[order[i]] = skyCharset[(word >> (start%8)) & 31]
        }
        func row(_ i: Int) -> String {
            let left = String(chars[i..<(i+5)])
            let middle = String(chars[(i+5)..<(i+12)])
            let right = String(chars[(i+12)..<(i+17)])
            return "\(left) \(middle) \(right)"
        }
        return row(0) + "\n" + row(17)
    }

    static func convertSOSToAOK(
        sosInput: String,
        region: GameRegion,
        helperItemID: Int
    ) -> Result<String, MailConversionError> {
        let clean = sanitizeScannedPassword(sosInput, expectedLength: 54)
        guard clean.count == 54 else {
            return .failure(.invalidLength(expected: 54, actual: clean.count))
        }

        let scrambledChars = Array(clean)
        var unscrambledChars = [Character](repeating: skyCharset[0], count: 54)
        for i in 0..<54 {
            unscrambledChars[sosSwapOrder[i]] = scrambledChars[i]
        }

        var packedBytes = [UInt8](repeating: 0, count: 34)
        for (charIdx, ch) in unscrambledChars.enumerated() {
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

        let cipher = cipherTable()
        let ptrStart = Int(packedBytes[0])
        for i in 4..<33 {
            packedBytes[i] = packedBytes[i] &- cipher[(ptrStart + (i - 4)) & 0xFF]
        }

        // Convert SOS Mail -> A-OK Mail (0x04) & attach helper item
        packedBytes[4] = (packedBytes[4] & 0xF0) | 0x04
        packedBytes[28] = UInt8(helperItemID & 0xFF)
        packedBytes[29] = UInt8((helperItemID >> 8) & 0x03)

        let newCRC = computeCRC32(Array(packedBytes[4..<33]))
        packedBytes[0] = UInt8(newCRC & 0xFF)
        packedBytes[1] = UInt8((newCRC >> 8) & 0xFF)
        packedBytes[2] = UInt8((newCRC >> 16) & 0xFF)
        packedBytes[3] = UInt8((newCRC >> 24) & 0xFF)

        let newPtr = Int(packedBytes[0])
        for i in 4..<33 {
            packedBytes[i] = packedBytes[i] &+ cipher[(newPtr + (i - 4)) & 0xFF]
        }

        var outUnscrambled = [Character]()
        for charIdx in 0..<54 {
            var val = 0
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if byteIdx < packedBytes.count {
                    val |= (((Int(packedBytes[byteIdx]) >> bitOffset) & 1) << bit)
                }
            }
            outUnscrambled.append(skyCharset[val & 0x1F])
        }

        var outScrambled = [Character](repeating: skyCharset[0], count: 54)
        for i in 0..<54 {
            outScrambled[i] = outUnscrambled[sosSwapOrder[i]]
        }

        let displayStr = toDisplaySymbols(String(outScrambled))
        return .success(formatGroups(displayStr, groupSize: 6, perLine: 3))
    }
}

enum MailConversionError: LocalizedError {
    case invalidLength(expected: Int, actual: Int)
    case invalidCharacter(Character)
    case badMail

    var errorDescription: String? {
        switch self {
        case .invalidLength(let expected, let actual):
            return "Expected \(expected) valid characters, but found \(actual). Check for missing or misread symbols."
        case .badMail: return "Invalid Sky checksum or region. Check all 34 characters."
        case .invalidCharacter(let ch):
            return "Invalid symbol '\(ch)' found."
        }
    }
}

struct DecodedWonderMail {
    let region: String
    let missionType: String
    let dungeonName: String
    let floor: Int
    let clientName: String
    let targetName: String
    let rewardType: String
    let rewardItemName: String
    let checksumValid: Bool
}

extension PMDCrypto {
    static func decodeWonderMailS(_ input: String) -> Result<DecodedWonderMail, MailConversionError> {
        let clean = sanitizeScannedPassword(input, expectedLength: 34)
        guard clean.count == 34 else {
            return .failure(.invalidLength(expected: 34, actual: clean.count))
        }

        let scrambled = Array(clean)
        for region in [GameRegion.europe, .usa] {
            let order = region == .europe ? euOrder : naOrder
            var bytes = [UInt8](repeating: 0, count: 22)
            for i in 0..<34 {
                guard let v = skyCharset.firstIndex(of: scrambled[order[i]]) else { return .failure(.badMail) }
                for bit in 0..<5 {
                    let p = 5*i + bit
                    bytes[p/8] |= UInt8((v >> bit) & 1) << (p%8)
                }
            }
            cryptMail(&bytes, decrypt: true)
            func read(_ start: Int, _ count: Int) -> Int {
                var result = 0
                for n in 0..<count {
                    let p = start+n
                    result |= ((Int(bytes[p/8]) >> (p%8)) & 1) << n
                }
                return result
            }
            guard read(32,4) == 4, UInt32(read(0,32)) == computeCRC32(Array(bytes[4..<21])) else { continue }
            let mTypeRaw = read(36,4), rTypeRaw = read(87,4)
            let dungeonID = read(138,8), floor = read(146,8)
            let clientID = read(44,11), targetID = read(55,11), rewardItemID = read(91,11)
            let regionLabel = region.displayName
            func species(_ id: Int) -> String {
                PMDGameData.pokemon.first { mailSpecies[$0.id] == id }?.name ?? "Species #\(id)"
            }
        let mTitle = MissionType(rawValue: mTypeRaw)?.title ?? "Mission #\(mTypeRaw)"
        let rTitle = RewardType(rawValue: rTypeRaw)?.title ?? "Reward #\(rTypeRaw)"
        let dName = PMDGameData.dungeons.first(where: { $0.id == dungeonID })?.name ?? "Dungeon #\(dungeonID)"
        let cName = species(clientID)
        let tName = species(targetID)
        let itemName = PMDGameData.items.first(where: { $0.id == rewardItemID })?.name ?? "Item #\(rewardItemID)"

        return .success(DecodedWonderMail(
            region: regionLabel,
            missionType: mTitle,
            dungeonName: dName,
            floor: floor,
            clientName: cName,
            targetName: tName,
            rewardType: rTitle,
            rewardItemName: itemName,
            checksumValid: true
        ))
        }
        return .failure(.badMail)
    }
}
