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

enum SkyMapBlipKind: Int, Hashable {
    case ally = 0
    case enemy = 1
    case item = 2
    case trap = 3
}

struct SkyMapBlip: Hashable {
    let kind: SkyMapBlipKind
    let x: Int
    let y: Int
    let isVisible: Bool
    let isRare: Bool
    let isShop: Bool
    let detailID: Int

    init(
        kind: SkyMapBlipKind,
        x: Int,
        y: Int,
        isVisible: Bool = true,
        isRare: Bool = false,
        isShop: Bool = false,
        detailID: Int = 0
    ) {
        self.kind = kind
        self.x = x
        self.y = y
        self.isVisible = isVisible
        self.isRare = isRare
        self.isShop = isShop
        self.detailID = detailID
    }
}

enum SkyHiddenStairsType: Int, Hashable {
    case none = 0
    case secretBazaar = 1
    case secretRoom = 2

    var label: String {
        switch self {
        case .none: return ""
        case .secretBazaar: return "Secret Bazaar"
        case .secretRoom: return "Secret Room"
        }
    }
}

enum SkyWeather: Int, Hashable {
    case clear = 0
    case sunny = 1
    case sandstorm = 2
    case cloudy = 3
    case rain = 4
    case hail = 5
    case fog = 6
    case snow = 7

    var label: String {
        switch self {
        case .clear: return "Clear"
        case .sunny: return "Sunny"
        case .sandstorm: return "Sandstorm"
        case .cloudy: return "Cloudy"
        case .rain: return "Rain"
        case .hail: return "Hail"
        case .fog: return "Fog"
        case .snow: return "Snow"
        }
    }

    var symbolName: String {
        switch self {
        case .clear: return "sparkles"
        case .sunny: return "sun.max.fill"
        case .sandstorm: return "wind"
        case .cloudy: return "cloud.fill"
        case .rain: return "cloud.rain.fill"
        case .hail: return "cloud.hail.fill"
        case .fog: return "cloud.fog.fill"
        case .snow: return "snowflake"
        }
    }
}

enum SkyLogColor: Hashable {
    case white
    case cyan       // Ally / team name / move ([CS:C], [CS:K], [CS:Y], [CS:M])
    case yellow     // Wild enemy / highlight ([CS:N], [CS:P], [CS:E], [CS:H])
    case green      // Item / heal ([CS:I], [CS:G])
    case red        // Alert / danger / damage ([CS:R], [CS:A])
    case gold       // Special / dungeon / stairs ([CS:Q], [CS:S], [CS:W])
}

struct SkyLogSegment: Hashable {
    let text: String
    let color: SkyLogColor
}

struct SkyLogMessage: Hashable {
    let rawText: String
    let startsGroup: Bool

    var segments: [SkyLogSegment] {
        Self.parseRichText(rawText)
    }

    var plainText: String {
        segments.map(\.text).joined()
    }

    /// Parses Explorers of Sky inline tags ([CS:X], [CR], [R], [W:..], [M:..], etc.)
    /// into clean colored text runs matching the authentic DS message log box.
    static func parseRichText(_ raw: String) -> [SkyLogSegment] {
        var result: [SkyLogSegment] = []
        var currentColor: SkyLogColor = .white
        var buffer = ""

        func flush() {
            if !buffer.isEmpty {
                result.append(SkyLogSegment(text: buffer, color: currentColor))
                buffer = ""
            }
        }

        let chars = Array(raw)
        var i = 0
        while i < chars.count {
            let ch = chars[i]
            if ch == "[" {
                if let close = chars[(i + 1)...].firstIndex(of: "]") {
                    let tag = String(chars[(i + 1)..<close])
                    if tag == "CR" {
                        flush()
                        currentColor = .white
                    } else if tag.hasPrefix("CS:"), let code = tag.dropFirst(3).first {
                        flush()
                        switch code {
                        case "C", "K", "Y", "B", "F": currentColor = .cyan
                        case "M", "Q", "S", "W":      currentColor = .gold
                        case "G", "I", "V":           currentColor = .green
                        case "N", "P", "E", "H", "X": currentColor = .yellow
                        case "R", "A", "J", "L":      currentColor = .red
                        default:                      currentColor = .cyan
                        }
                    } else if tag == "R" {
                        buffer.append(" ")
                    } else if tag == "M:S0" || tag == "M:S1" {
                        buffer.append("•")
                    }
                    // Other control tags ([W:n], [CLUM_SET:...], [K], [VS:...], etc.) are stripped cleanly
                    i = close + 1
                    continue
                }
            }
            if ch == "\n" || ch == "\r" {
                if !buffer.hasSuffix(" ") && !buffer.isEmpty {
                    buffer.append(" ")
                }
            } else {
                buffer.append(ch)
            }
            i += 1
        }
        flush()
        return result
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
    let trueStairsX: Int?
    let trueStairsY: Int?
    let hiddenStairsType: SkyHiddenStairsType
    let hiddenStairsX: Int?
    let hiddenStairsY: Int?
    let hiddenStairsVisible: Bool
    let hasKecleonShop: Bool
    let hasMonsterHouse: Bool
    let blips: [SkyMapBlip]

    init(
        exploredBits: Data,
        playerX: Int?,
        playerY: Int?,
        stairsX: Int?,
        stairsY: Int?,
        blips: [SkyMapBlip] = [],
        trueStairsX: Int? = nil,
        trueStairsY: Int? = nil,
        hiddenStairsType: SkyHiddenStairsType = .none,
        hiddenStairsX: Int? = nil,
        hiddenStairsY: Int? = nil,
        hiddenStairsVisible: Bool = false,
        hasKecleonShop: Bool = false,
        hasMonsterHouse: Bool = false
    ) {
        self.exploredBits = exploredBits
        self.playerX = playerX
        self.playerY = playerY
        self.stairsX = stairsX
        self.stairsY = stairsY
        self.blips = blips
        self.trueStairsX = trueStairsX
        self.trueStairsY = trueStairsY
        self.hiddenStairsType = hiddenStairsType
        self.hiddenStairsX = hiddenStairsX
        self.hiddenStairsY = hiddenStairsY
        self.hiddenStairsVisible = hiddenStairsVisible
        self.hasKecleonShop = hasKecleonShop
        self.hasMonsterHouse = hasMonsterHouse
    }

    func visibleBlips(xray: Bool) -> [SkyMapBlip] {
        xray ? blips : blips.filter(\.isVisible)
    }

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
    static let pmd3Size = 752
    static let pmd4Size = 944

    let version: Int
    let frame: UInt32
    let dungeon: Int
    let floor: Int
    let party: [SkyLivePartyMember]
    let minimap: SkyLiveMinimap?
    let weather: SkyWeather
    let windTurns: Int?
    let logRingIndex: Int?
    let logSeq: UInt16?
    let logMessages: [SkyLogMessage]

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
            weather = .clear
            windTurns = nil
            logRingIndex = nil
            logSeq = nil
            logMessages = []
            return
        }

        let isV2 = bytes.count == Self.pmd2Size && bytes.prefix(4).elementsEqual("PMD2".utf8)
        let isV3 = bytes.count == Self.pmd3Size && bytes.prefix(4).elementsEqual("PMD3".utf8)
        let isV4 = bytes.count == Self.pmd4Size && bytes.prefix(4).elementsEqual("PMD4".utf8)
        if isV2 || isV3 || isV4 {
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

            var parsedBlips: [SkyMapBlip] = []
            var parsedWeather: SkyWeather = .clear
            var parsedWind: Int? = nil
            var parsedLogIdx: Int? = nil
            var parsedLogSeq: UInt16? = nil
            var parsedLogs: [SkyLogMessage] = []
            var parsedTrueSX: Int? = nil
            var parsedTrueSY: Int? = nil
            var parsedHSType: SkyHiddenStairsType = .none
            var parsedHSX: Int? = nil
            var parsedHSY: Int? = nil
            var parsedHSVis = false
            var parsedKecleonShop = false
            var parsedMonsterHouse = false

            if isV3 {
                parsedWeather = SkyWeather(rawValue: Int(bytes[288])) ?? .clear
                let blipCount = min(Int(bytes[289]), 32)
                for b in 0..<blipCount {
                    let b0 = bytes[304 + b * 2]
                    let b1 = bytes[304 + b * 2 + 1]
                    let kindRaw = Int((b0 >> 6) & 0x03)
                    let bx = Int(b0 & 0x3F)
                    let by = Int(b1)
                    if let kind = SkyMapBlipKind(rawValue: kindRaw),
                       bx < SkyLiveMinimap.width, by < SkyLiveMinimap.height {
                        parsedBlips.append(SkyMapBlip(kind: kind, x: bx, y: by))
                    }
                }

                let logCount = min(Int(bytes[294]), 4)
                let groupMask = bytes[295]
                let rawLogIdx = Int(Self.readU16LE(bytes, offset: 296))
                parsedLogIdx = (rawLogIdx < 10) ? rawLogIdx : nil
                let rawWind = Int(Self.readU16LE(bytes, offset: 298))
                parsedWind = rawWind > 0 ? rawWind : nil

                for slot in 0..<logCount {
                    let start = 368 + slot * 96
                    let slice = bytes[start..<(start + 96)]
                    let nulPos = slice.firstIndex(of: 0) ?? slice.endIndex
                    let strBytes = Data(slice[start..<nulPos])
                    if !strBytes.isEmpty {
                        let decoded = String(data: strBytes, encoding: .windowsCP1252)
                            ?? String(decoding: strBytes, as: UTF8.self)
                        let trimmed = decoded.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            let startsGroup = (groupMask & (UInt8(1) << slot)) != 0
                            parsedLogs.append(SkyLogMessage(rawText: trimmed, startsGroup: startsGroup))
                        }
                    }
                }
            } else if isV4 {
                parsedWeather = SkyWeather(rawValue: Int(bytes[288])) ?? .clear
                let blipCount = min(Int(bytes[289]), 64)
                let flagsExt = bytes[290]
                parsedKecleonShop = (flagsExt & 0x01) != 0
                parsedMonsterHouse = (flagsExt & 0x02) != 0
                let hsTypeRaw = Int((flagsExt >> 2) & 0x03)
                parsedHSVis = (flagsExt & 0x10) != 0
                let rawHSX = bytes[291], rawHSY = bytes[292]
                if hsTypeRaw != 0,
                   let hst = SkyHiddenStairsType(rawValue: hsTypeRaw),
                   rawHSX < UInt8(SkyLiveMinimap.width),
                   rawHSY < UInt8(SkyLiveMinimap.height) {
                    parsedHSType = hst
                    parsedHSX = Int(rawHSX)
                    parsedHSY = Int(rawHSY)
                }
                let rawTSX = bytes[293], rawTSY = bytes[300]
                if rawTSX < UInt8(SkyLiveMinimap.width), rawTSY < UInt8(SkyLiveMinimap.height) {
                    parsedTrueSX = Int(rawTSX)
                    parsedTrueSY = Int(rawTSY)
                }

                for b in 0..<blipCount {
                    let off = 304 + b * 4
                    let b0 = bytes[off]
                    let b1 = bytes[off + 1]
                    let detail = Int(Self.readU16LE(bytes, offset: off + 2))
                    let kindRaw = Int((b0 >> 6) & 0x03)
                    let bx = Int(b0 & 0x3F)
                    let by = Int(b1 & 0x1F)
                    let bFlags = (b1 >> 5) & 0x07
                    if let kind = SkyMapBlipKind(rawValue: kindRaw),
                       bx < SkyLiveMinimap.width, by < SkyLiveMinimap.height {
                        parsedBlips.append(
                            SkyMapBlip(
                                kind: kind,
                                x: bx,
                                y: by,
                                isVisible: (bFlags & 0x01) != 0,
                                isRare: (bFlags & 0x02) != 0,
                                isShop: (bFlags & 0x04) != 0,
                                detailID: detail
                            )
                        )
                    }
                }

                let logCount = min(Int(bytes[294]), 4)
                let groupMask = bytes[295]
                parsedLogSeq = Self.readU16LE(bytes, offset: 296)
                let rawWind = Int(Self.readU16LE(bytes, offset: 298))
                parsedWind = rawWind > 0 ? rawWind : nil

                for slot in 0..<logCount {
                    let start = 560 + slot * 96
                    let slice = bytes[start..<(start + 96)]
                    let nulPos = slice.firstIndex(of: 0) ?? slice.endIndex
                    let strBytes = Data(slice[start..<nulPos])
                    if !strBytes.isEmpty {
                        let decoded = String(data: strBytes, encoding: .windowsCP1252)
                            ?? String(decoding: strBytes, as: UTF8.self)
                        let trimmed = decoded.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            let startsGroup = (groupMask & (UInt8(1) << slot)) != 0
                            parsedLogs.append(SkyLogMessage(rawText: trimmed, startsGroup: startsGroup))
                        }
                    }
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
                    stairsY: stairsVisible ? Int(rawSY) : nil,
                    blips: parsedBlips,
                    trueStairsX: parsedTrueSX,
                    trueStairsY: parsedTrueSY,
                    hiddenStairsType: parsedHSType,
                    hiddenStairsX: parsedHSX,
                    hiddenStairsY: parsedHSY,
                    hiddenStairsVisible: parsedHSVis,
                    hasKecleonShop: parsedKecleonShop,
                    hasMonsterHouse: parsedMonsterHouse
                )
            } else {
                parsedMap = nil
            }

            version = isV4 ? 4 : (isV3 ? 3 : 2)
            frame = parsedFrame
            dungeon = parsedDungeon
            floor = parsedFloor
            party = members
            minimap = parsedMap
            weather = parsedWeather
            windTurns = parsedWind
            logRingIndex = parsedLogIdx
            logSeq = parsedLogSeq
            logMessages = parsedLogs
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
