import Foundation

struct PMDCrypto {
    // PMD2 Sky 32-character password alphabet ('#' = Male ♂, '%' = Female ♀)
    static let skyCharset: [Character] = Array("&67NPR89F0+#STXY45MCHJ-K12=%3Q@W")

    // Display symbols matching the 3DS touch keyboard
    static let displayCharset: [Character] = Array("&67NPR89F0+♂STXY45MCHJ-K12=%3Q@W")

    static let wmsSwapOrder: [Int] = [
        0x07, 0x1B, 0x0D, 0x1F, 0x15, 0x1A, 0x06, 0x01, 0x17, 0x1C, 0x09, 0x1E, 0x0A, 0x20, 0x10, 0x21, 0x0F,
        0x08, 0x1D, 0x11, 0x14, 0x00, 0x13, 0x16, 0x05, 0x12, 0x0E, 0x04, 0x03, 0x18, 0x02, 0x0B, 0x0C, 0x19
    ]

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
        var rawBytes = [UInt8](repeating: 0, count: 17)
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
        rawBytes[16] = regionHeaderByte(for: region)

        let checksum = computeCRC32(Array(rawBytes[4..<17]))
        rawBytes[0] = UInt8(checksum & 0xFF)
        rawBytes[1] = UInt8((checksum >> 8) & 0xFF)
        rawBytes[2] = UInt8((checksum >> 16) & 0xFF)
        rawBytes[3] = UInt8((checksum >> 24) & 0xFF)

        let cipher = cipherTable()
        let ptrStart = Int(rawBytes[0])
        for i in 4..<17 {
            rawBytes[i] = rawBytes[i] &+ cipher[(ptrStart + (i - 4)) & 0xFF]
        }

        var unscrambled = [Character](repeating: skyCharset[0], count: 34)
        for charIdx in 0..<34 {
            var val = 0
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if byteIdx < rawBytes.count {
                    val |= (((Int(rawBytes[byteIdx]) >> bitOffset) & 1) << bit)
                }
            }
            unscrambled[charIdx] = skyCharset[val & 0x1F]
        }

        var scrambled = [Character](repeating: skyCharset[0], count: 34)
        for i in 0..<34 {
            scrambled[i] = unscrambled[wmsSwapOrder[i]]
        }

        let displayStr = toDisplaySymbols(String(scrambled))
        return formatGroups(displayStr, groupSize: 5, perLine: 3)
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

    var errorDescription: String? {
        switch self {
        case .invalidLength(let expected, let actual):
            return "Expected \(expected) valid characters, but found \(actual). Check for missing or misread symbols."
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
        var unscrambled = [Character](repeating: skyCharset[0], count: 34)
        for i in 0..<34 {
            unscrambled[wmsSwapOrder[i]] = scrambled[i]
        }

        var rawBytes = [UInt8](repeating: 0, count: 17)
        for (charIdx, ch) in unscrambled.enumerated() {
            guard let val = skyCharset.firstIndex(of: ch) else {
                return .failure(.invalidCharacter(ch))
            }
            for bit in 0..<5 {
                let bitPos = charIdx * 5 + bit
                let byteIdx = bitPos / 8
                let bitOffset = bitPos % 8
                if ((val >> bit) & 1) == 1 && byteIdx < rawBytes.count {
                    rawBytes[byteIdx] |= UInt8(1 << bitOffset)
                }
            }
        }

        let storedCRC = UInt32(rawBytes[0])
            | (UInt32(rawBytes[1]) << 8)
            | (UInt32(rawBytes[2]) << 16)
            | (UInt32(rawBytes[3]) << 24)

        let cipher = cipherTable()
        let ptrStart = Int(rawBytes[0])
        for i in 4..<17 {
            rawBytes[i] = rawBytes[i] &- cipher[(ptrStart + (i - 4)) & 0xFF]
        }

        let validCRC = storedCRC == computeCRC32(Array(rawBytes[4..<17]))

        let mTypeRaw = Int(rawBytes[4] & 0x0F)
        let rTypeRaw = Int((rawBytes[4] >> 4) & 0x0F)
        let dungeonID = Int(rawBytes[5])
        let floor = Int(rawBytes[6])
        let clientID = Int(rawBytes[7]) | ((Int(rawBytes[8]) & 0x03) << 8)
        let targetID = ((Int(rawBytes[8]) >> 2) & 0x3F) | ((Int(rawBytes[9]) & 0x0F) << 6)
        let rewardItemID = Int(rawBytes[11]) | ((Int(rawBytes[12]) & 0x03) << 8)

        let regionLabel: String
        switch rawBytes[16] {
        case 0x10: regionLabel = "USA / AU (C2SE)"
        case 0x11: regionLabel = "Europe (C2SP)"
        case 0x12: regionLabel = "Japan (C2SJ)"
        default:   regionLabel = String(format: "Unknown (0x%02X)", rawBytes[16])
        }

        let mTitle = MissionType(rawValue: mTypeRaw)?.title ?? "Mission #\(mTypeRaw)"
        let rTitle = RewardType(rawValue: rTypeRaw)?.title ?? "Reward #\(rTypeRaw)"
        let dName = PMDGameData.dungeons.first(where: { $0.id == dungeonID })?.name ?? "Dungeon #\(dungeonID)"
        let cName = PMDWikiDatabase.pokemonName(for: clientID)
        let tName = PMDWikiDatabase.pokemonName(for: targetID)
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
            checksumValid: validCRC
        ))
    }
}
