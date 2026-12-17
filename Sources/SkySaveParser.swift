import Foundation

struct SkySavedPartyMember: Hashable, Identifiable {
    let slot: Int
    let speciesID: Int
    let level: Int
    let iq: Int
    let currentHP: Int
    let maxHP: Int
    let nickname: String

    var id: Int { slot }

    var dexID: Int {
        if speciesID > 600 && speciesID <= 1154 {
            return speciesID - 600
        }
        return speciesID
    }
}

struct SkySaveSummary: Hashable {
    let primaryChecksumValid: Bool
    let backupChecksumValid: Bool
    let usedBackupBlock: Bool
    let teamName: String
    let heldMoney: Int
    let storedMoney: Int
    let adventures: Int
    let explorerRankPoints: Int
    let activeParty: [SkySavedPartyMember]

    var checksumStatusLabel: String {
        if primaryChecksumValid && backupChecksumValid { return "Primary & Backup Valid" }
        if primaryChecksumValid { return "Primary Valid (Backup Differs)" }
        if backupChecksumValid { return "Backup Valid (Primary Invalid)" }
        return "Checksum Mismatch"
    }
}

enum SkySaveParser {
    static let expectedSize = 0x20000
    static let primaryStart = 0x00000
    static let primaryEnd   = 0x0B65C
    static let backupStart  = 0x0C800
    static let backupEnd    = 0x17E5C

    static func readU32LE(_ bytes: [UInt8], at offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    static func calculateChecksum(_ bytes: [UInt8], start: Int, end: Int) -> UInt32 {
        var sum: UInt32 = 0
        var offset = start + 4
        while offset + 4 <= end {
            sum &+= readU32LE(bytes, at: offset)
            offset += 4
        }
        return sum
    }

    static func readBitsLE(_ bytes: [UInt8], bitOffset: Int, bitLength: Int) -> UInt32 {
        var result: UInt32 = 0
        for i in 0..<bitLength {
            let bitIdx = bitOffset + i
            let byteIdx = bitIdx >> 3
            guard byteIdx < bytes.count else { break }
            if (bytes[byteIdx] & (UInt8(1) << (bitIdx & 7))) != 0 {
                result |= (UInt32(1) << i)
            }
        }
        return result
    }

    static func readPMDString(_ bytes: [UInt8], bitOffset: Int, byteLength: Int = 10) -> String {
        var raw: [UInt8] = []
        raw.reserveCapacity(byteLength)
        for i in 0..<byteLength {
            let b = UInt8(readBitsLE(bytes, bitOffset: bitOffset + i * 8, bitLength: 8))
            if b == 0 { break }
            raw.append(b)
        }
        return String(bytes: raw, encoding: .isoLatin1)?
            .trimmingCharacters(in: .controlCharacters.union(.whitespaces)) ?? ""
    }

    static func parse(_ data: Data) -> SkySaveSummary? {
        guard data.count >= expectedSize else { return nil }
        let bytes = Array(data.prefix(expectedSize))

        let pStored = readU32LE(bytes, at: primaryStart)
        let pCalc   = calculateChecksum(bytes, start: primaryStart, end: primaryEnd)
        let bStored = readU32LE(bytes, at: backupStart)
        let bCalc   = calculateChecksum(bytes, start: backupStart, end: backupEnd)

        let pValid = (pStored == pCalc)
        let bValid = (bStored == bCalc)
        let useBackup = (!pValid && bValid)
        let baseByte = useBackup ? backupStart : primaryStart
        let baseBit = baseByte * 8

        let teamName = readPMDString(bytes, bitOffset: baseBit + 0x994E * 8, byteLength: 10)
        let heldMoney = Int(readBitsLE(bytes, bitOffset: baseBit + 0x990C * 8 + 6, bitLength: 24))
        let storedMoney = Int(readBitsLE(bytes, bitOffset: baseBit + 0x9915 * 8 + 6, bitLength: 24))
        let adventures = Int(Int32(bitPattern: readU32LE(bytes, at: baseByte + 0x8B70)))
        let rankPoints = Int(readU32LE(bytes, at: baseByte + 0x9958))

        let activeBaseBit = baseBit + 0x83D9 * 8 + 1
        let strideBits = 546
        var party: [SkySavedPartyMember] = []
        for slot in 0..<4 {
            let pBit = activeBaseBit + slot * strideBits
            let valid = readBitsLE(bytes, bitOffset: pBit, bitLength: 1) != 0
            if !valid { continue }
            let level = Int(readBitsLE(bytes, bitOffset: pBit + 5, bitLength: 7))
            let iq = Int(readBitsLE(bytes, bitOffset: pBit + 28, bitLength: 10))
            let speciesID = Int(readBitsLE(bytes, bitOffset: pBit + 70, bitLength: 11))
            let currentHP = Int(readBitsLE(bytes, bitOffset: pBit + 81, bitLength: 10))
            let maxHP = Int(readBitsLE(bytes, bitOffset: pBit + 91, bitLength: 10))
            let nick = readPMDString(bytes, bitOffset: pBit + 466, byteLength: 10)
            guard (1...1154).contains(speciesID) else { continue }
            party.append(
                SkySavedPartyMember(
                    slot: slot,
                    speciesID: speciesID,
                    level: level,
                    iq: iq,
                    currentHP: currentHP,
                    maxHP: max(maxHP, currentHP),
                    nickname: nick
                )
            )
        }

        return SkySaveSummary(
            primaryChecksumValid: pValid,
            backupChecksumValid: bValid,
            usedBackupBlock: useBackup,
            teamName: teamName.isEmpty ? "Unnamed Team" : teamName,
            heldMoney: heldMoney,
            storedMoney: storedMoney,
            adventures: max(adventures, 0),
            explorerRankPoints: rankPoints,
            activeParty: party
        )
    }
}
