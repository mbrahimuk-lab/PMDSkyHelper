import Foundation

enum SkySpeciesID {
    /// Converts an Explorers of Sky internal monster_id (1...552, or +600 for secondary gender)
    /// into its National Pokédex number (1...493), verified against pmdsky-debug enums.h.
    static func toNationalDex(_ raw: Int) -> Int {
        let i = (raw > 600 && raw <= 1154) ? (raw - 600) : raw
        switch i {
        case 1...200: return i
        case 201...228: return 201
        case 229...278: return i - 27
        case 279: return 251
        case 280...378: return i - 28
        case 379...382: return 351
        case 383...384: return 352
        case 385...418: return i - 32
        case 419...421: return 386
        case 422...446: return i - 35
        case 447...449: return 412
        case 450...452: return 413
        case 453...459: return i - 39
        case 460...461: return 421
        case 462...463: return 422
        case 464...465: return 423
        case 466...534: return i - 42
        case 535: return 492
        case 536: return 487
        case 552: return 483
        default: return i
        }
    }
}

struct SkyLivePartyMember: Hashable, Identifiable {
    let slot: Int
    let speciesID: Int
    let level: Int
    let isLeader: Bool
    let isFainted: Bool
    let hp: Int
    let maxHP: Int
    let belly: Int
    let maxBelly: Int

    var id: Int { slot }

    var dexID: Int {
        SkySpeciesID.toNationalDex(speciesID)
    }
}

struct SkyLiveMinimap: Hashable {
    static let width = 56
    static let height = 32
    static let byteCount = (width * height) / 8

    let exploredBits: Data
    let playerX: Int?
    let playerY: Int?
    let stairsX: Int?
    let stairsY: Int?

    func isExplored(x: Int, y: Int) -> Bool {
        guard (0..<Self.width).contains(x), (0..<Self.height).contains(y) else { return false }
        let bitIndex = y * Self.width + x
        let byteIndex = bitIndex >> 3
        guard byteIndex < exploredBits.count else { return false }
        return (exploredBits[exploredBits.startIndex + byteIndex] & (UInt8(1) << (bitIndex & 7))) != 0
    }
}

struct SkyPacket {
    static let pmd1Size = 10
    static let pmd2Size = 288

    let version: Int
    let frame: UInt32
    let dungeon: Int
    let floor: Int
    let party: [SkyLivePartyMember]
    let minimap: SkyLiveMinimap?

    init?(_ data: Data) {
        let bytes = Array(data)
        if bytes.count == Self.pmd1Size && bytes.prefix(4).elementsEqual("PMD1".utf8) {
            let parsedFrame = Self.readU32LE(bytes, offset: 4)
            let parsedDungeon = Int(bytes[8])
            let parsedFloor = Int(bytes[9])
            guard Self.isValidLocation(dungeon: parsedDungeon, floor: parsedFloor) else { return nil }
            version = 1
            frame = parsedFrame
            dungeon = parsedDungeon
            floor = parsedFloor
            party = []
            minimap = nil
            return
        }

        if bytes.count == Self.pmd2Size && bytes.prefix(4).elementsEqual("PMD2".utf8) {
            let parsedFrame = Self.readU32LE(bytes, offset: 4)
            let parsedDungeon = Int(bytes[8])
            let parsedFloor = Int(bytes[9])
            guard Self.isValidLocation(dungeon: parsedDungeon, floor: parsedFloor) else { return nil }

            let flags = bytes[10]
            let partyCount = Int(bytes[11])
            guard partyCount <= 4 else { return nil }

            let rawPX = bytes[12], rawPY = bytes[13]
            let rawSX = bytes[14], rawSY = bytes[15]
            guard (rawPX == 0xFF || rawPX < UInt8(SkyLiveMinimap.width)),
                  (rawPY == 0xFF || rawPY < UInt8(SkyLiveMinimap.height)),
                  (rawSX == 0xFF || rawSX < UInt8(SkyLiveMinimap.width)),
                  (rawSY == 0xFF || rawSY < UInt8(SkyLiveMinimap.height)) else { return nil }

            var members: [SkyLivePartyMember] = []
            if (flags & 0x01) != 0 {
                for slot in 0..<partyCount {
                    let base = 16 + slot * 12
                    let species = Int(Self.readU16LE(bytes, offset: base))
                    let lvl = Int(bytes[base + 2])
                    let mFlags = bytes[base + 3]
                    let hp = Int(Self.readU16LE(bytes, offset: base + 4))
                    let maxHP = Int(Self.readU16LE(bytes, offset: base + 6))
                    let belly = Int(Self.readU16LE(bytes, offset: base + 8))
                    let maxBelly = Int(Self.readU16LE(bytes, offset: base + 10))
                    guard (1...1154).contains(species),
                          lvl <= 100,
                          hp <= 999, maxHP <= 999,
                          belly <= 200, maxBelly <= 200 else { return nil }
                    members.append(
                        SkyLivePartyMember(
                            slot: slot,
                            speciesID: species,
                            level: lvl,
                            isLeader: (mFlags & 0x01) != 0,
                            isFainted: (mFlags & 0x02) != 0 || hp == 0,
                            hp: hp,
                            maxHP: max(maxHP, hp),
                            belly: belly,
                            maxBelly: max(maxBelly, belly)
                        )
                    )
                }
            }

            let parsedMap: SkyLiveMinimap?
            if (flags & 0x02) != 0 {
                let bits = Data(bytes[64..<(64 + SkyLiveMinimap.byteCount)])
                let hasPlayer = rawPX != 0xFF && rawPY != 0xFF
                let stairsVisible = (flags & 0x04) != 0 && rawSX != 0xFF && rawSY != 0xFF
                parsedMap = SkyLiveMinimap(
                    exploredBits: bits,
                    playerX: hasPlayer ? Int(rawPX) : nil,
                    playerY: hasPlayer ? Int(rawPY) : nil,
                    stairsX: stairsVisible ? Int(rawSX) : nil,
                    stairsY: stairsVisible ? Int(rawSY) : nil
                )
            } else {
                parsedMap = nil
            }

            version = 2
            frame = parsedFrame
            dungeon = parsedDungeon
            floor = parsedFloor
            party = members
            minimap = parsedMap
            return
        }

        return nil
    }

    private static func isValidLocation(dungeon: Int, floor: Int) -> Bool {
        (1...212).contains(dungeon) && ![105, 106, 171, 172, 173].contains(dungeon) && (1...99).contains(floor)
    }

    private static func readU16LE(_ bytes: [UInt8], offset: Int) -> UInt16 {
        UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
    }

    private static func readU32LE(_ bytes: [UInt8], offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }
}
