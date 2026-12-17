import SwiftUI
import UIKit
import Network
import Darwin

private enum LocalNetworkAddress {
    static func wifiIPv4() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        var fallback: String?
        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let current = ptr {
            let interface = current.pointee
            let flags = Int32(interface.ifa_flags)
            let isUp = (flags & IFF_UP) != 0
            let isLoopback = (flags & IFF_LOOPBACK) != 0
            if isUp && !isLoopback,
               let addr = interface.ifa_addr,
               addr.pointee.sa_family == UInt8(AF_INET) {
                var hostBuffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                let result = getnameinfo(
                    addr,
                    socklen_t(addr.pointee.sa_len),
                    &hostBuffer,
                    socklen_t(hostBuffer.count),
                    nil,
                    0,
                    NI_NUMERICHOST
                )
                if result == 0 {
                    let ip = String(cString: hostBuffer)
                    let name = String(cString: interface.ifa_name)
                    if name == "en0" {
                        return ip
                    }
                    if name.hasPrefix("en") && fallback == nil {
                        fallback = ip
                    }
                }
            }
            ptr = interface.ifa_next
        }
        return fallback
    }
}

private enum Gen4TypeChart {
    private static let superEffective: [String: Set<String>] = [
        "Normal": [],
        "Fire": ["Grass", "Ice", "Bug", "Steel"],
        "Water": ["Fire", "Ground", "Rock"],
        "Electric": ["Water", "Flying"],
        "Grass": ["Water", "Ground", "Rock"],
        "Ice": ["Grass", "Ground", "Flying", "Dragon"],
        "Fighting": ["Normal", "Ice", "Rock", "Dark", "Steel"],
        "Poison": ["Grass"],
        "Ground": ["Fire", "Electric", "Poison", "Rock", "Steel"],
        "Flying": ["Grass", "Fighting", "Bug"],
        "Psychic": ["Fighting", "Poison"],
        "Bug": ["Grass", "Psychic", "Dark"],
        "Rock": ["Fire", "Ice", "Flying", "Bug"],
        "Ghost": ["Psychic", "Ghost"],
        "Dragon": ["Dragon"],
        "Dark": ["Psychic", "Ghost"],
        "Steel": ["Ice", "Rock"]
    ]

    private static let notVeryEffective: [String: Set<String>] = [
        "Normal": ["Rock", "Steel"],
        "Fire": ["Fire", "Water", "Rock", "Dragon"],
        "Water": ["Water", "Grass", "Dragon"],
        "Electric": ["Electric", "Grass", "Dragon"],
        "Grass": ["Fire", "Grass", "Poison", "Flying", "Bug", "Dragon", "Steel"],
        "Ice": ["Fire", "Water", "Ice", "Steel"],
        "Fighting": ["Poison", "Flying", "Psychic", "Bug"],
        "Poison": ["Poison", "Ground", "Rock", "Ghost"],
        "Ground": ["Grass", "Bug"],
        "Flying": ["Electric", "Rock", "Steel"],
        "Psychic": ["Psychic", "Steel"],
        "Bug": ["Fire", "Fighting", "Poison", "Flying", "Ghost", "Steel"],
        "Rock": ["Fighting", "Ground", "Steel"],
        "Ghost": ["Dark", "Steel"],
        "Dragon": ["Steel"],
        "Dark": ["Fighting", "Dark", "Steel"],
        "Steel": ["Fire", "Water", "Electric", "Steel"]
    ]

    private static let immune: [String: Set<String>] = [
        "Normal": ["Ghost"],
        "Electric": ["Ground"],
        "Fighting": ["Ghost"],
        "Poison": ["Steel"],
        "Ground": ["Flying"],
        "Psychic": ["Dark"],
        "Ghost": ["Normal"]
    ]

    static func multiplier(attackType: String, defenderTypes: [String]) -> Double {
        var total = 1.0
        for def in defenderTypes {
            if immune[attackType]?.contains(def) == true {
                return 0.0
            } else if superEffective[attackType]?.contains(def) == true {
                total *= 2.0
            } else if notVeryEffective[attackType]?.contains(def) == true {
                total *= 0.5
            }
        }
        return total
    }

    static func bestAttackMultiplier(attackerTypes: [String], defenderTypes: [String]) -> Double {
        attackerTypes.map { multiplier(attackType: $0, defenderTypes: defenderTypes) }.max() ?? 1.0
    }
}

private struct LiveLogEntry: Identifiable, Hashable {
    let id: Int
    let message: SkyLogMessage
}

private final class SkyReceiver: ObservableObject {
    @Published var status = "Off"
    @Published var active = false
    @Published var packet: SkyPacket?
    @Published var lastSnapshot: SkyPacket?
    @Published var logHistory: [LiveLogEntry] = []
    private var listener: NWListener?
    private var peer: NWConnection?
    private var expiry: DispatchWorkItem?
    private var nextLogID = 1
    private var lastLogWindow: [String] = []
    private var lastLogSeq: UInt16?
    private var lastDungeonFloor: (Int, Int)?

    var displayPacket: SkyPacket? { packet ?? lastSnapshot }
    var isLiveSignal: Bool { packet != nil }

    func clearLog() {
        logHistory.removeAll()
        lastLogWindow.removeAll()
        lastLogSeq = nil
    }

    func start() {
        guard listener == nil else { return }
        do {
            let parameters = NWParameters.udp
            parameters.requiredInterfaceType = .wifi
            let server = try NWListener(using: parameters, on: 49520)
            listener = server
            active = true
            status = "Starting…"
            UIApplication.shared.isIdleTimerDisabled = true
            server.stateUpdateHandler = { [weak self, weak server] state in
                guard let self, let server, self.listener === server else { return }
                switch state {
                case .ready: self.status = "Waiting for data"
                case .waiting: self.status = "Check Wi-Fi and Local Network access"
                case .failed(let error): self.stop(error.localizedDescription)
                default: break
                }
            }
            server.newConnectionHandler = { [weak self, weak server] connection in
                guard let self, let server, self.listener === server, self.peer == nil else {
                    connection.cancel()
                    return
                }
                self.peer = connection
                connection.start(queue: .main)
                self.scheduleExpiry()
                self.receive(connection)
            }
            server.start(queue: .main)
        } catch { stop(error.localizedDescription) }
    }

    private func ingestPacket(_ next: SkyPacket) {
        let floorChanged = (lastDungeonFloor?.0 != next.dungeon || lastDungeonFloor?.1 != next.floor)
        if floorChanged {
            let info = PMDGameData.dungeons.first { $0.id == next.dungeon }
            let dName = info?.name ?? "Dungeon #\(next.dungeon)"
            let floorText = next.dungeon == 1 ? "B\(next.floor)F" : "\(next.floor)F"
            let banner = SkyLogMessage(rawText: "[CS:Q]Entered \(dName) \(floorText).[CR]", startsGroup: true)
            appendLog(banner)
            lastDungeonFloor = (next.dungeon, next.floor)
            if next.logSeq == nil {
                // Legacy PMD3 fallback: snapshot current ring window on floor change so stale
                // messages from the previous floor never replay after going down stairs.
                lastLogWindow = next.logMessages.map(\.rawText)
                return
            }
        }

        if let seq = next.logSeq {
            // PMD4 per-floor monotonic sequence deduplication (zero floor-bleed, preserves repeats)
            if let prevSeq = lastLogSeq {
                let delta = Int(seq &- prevSeq)
                if delta > 0 && delta < 32768 {
                    let count = min(delta, next.logMessages.count)
                    for msg in next.logMessages.suffix(count) {
                        appendLog(msg)
                    }
                    lastLogSeq = seq
                } else if delta >= 32768 {
                    // 3DS restarted / sequence wrapped back
                    lastLogSeq = seq
                }
            } else {
                lastLogSeq = seq
                for msg in next.logMessages {
                    appendLog(msg)
                }
            }
            return
        }

        if !next.logMessages.isEmpty {
            let incoming = next.logMessages.map(\.rawText)
            if incoming != lastLogWindow {
                var overlap = 0
                let maxCheck = min(lastLogWindow.count, incoming.count)
                if maxCheck > 0 {
                    for k in stride(from: maxCheck, through: 1, by: -1) {
                        if Array(lastLogWindow.suffix(k)) == Array(incoming.prefix(k)) {
                            overlap = k
                            break
                        }
                    }
                }
                for msg in next.logMessages.dropFirst(overlap) {
                    if logHistory.last?.message.rawText != msg.rawText {
                        appendLog(msg)
                    }
                }
                lastLogWindow = incoming
            }
        }
    }

    private func appendLog(_ msg: SkyLogMessage) {
        logHistory.append(LiveLogEntry(id: nextLogID, message: msg))
        nextLogID += 1
        if logHistory.count > 40 {
            logHistory.removeFirst(logHistory.count - 40)
        }
    }

    private func receive(_ connection: NWConnection) {
        connection.receiveMessage { [weak self, weak connection] data, _, _, error in
            guard let self, let connection, self.peer === connection else { return }
            guard error == nil else { self.disconnect(); return }
            if let data, let next = SkyPacket(data) {
                let delta = next.frame &- (self.packet?.frame ?? (next.frame &- 1))
                if delta > 0 && delta < 0x80000000 {
                    self.packet = next
                    self.lastSnapshot = next
                    self.ingestPacket(next)
                    self.status = "Receiving"
                    self.scheduleExpiry()
                }
            } else if self.packet == nil {
                self.disconnect()
                return
            }
            self.receive(connection)
        }
    }

    private func scheduleExpiry() {
        expiry?.cancel()
        let task = DispatchWorkItem { [weak self] in self?.disconnect() }
        expiry = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: task)
    }

    private func disconnect() {
        expiry?.cancel()
        peer?.cancel()
        peer = nil
        packet = nil
        status = "Waiting for data"
    }

    func stop(_ message: String = "Off") {
        disconnect()
        lastSnapshot = nil
        lastLogSeq = nil
        lastLogWindow.removeAll()
        lastDungeonFloor = nil
        listener?.cancel()
        listener = nil
        active = false
        status = message
        UIApplication.shared.isIdleTimerDisabled = false
    }
}

private enum LiveSignalBadge {
    case live
    case lastSeen
    case preview

    var label: String {
        switch self {
        case .live: return "LIVE"
        case .lastSeen: return "LAST"
        case .preview: return "PREVIEW"
        }
    }

    var color: Color {
        switch self {
        case .live: return .green
        case .lastSeen: return .orange
        case .preview: return .purple
        }
    }
}

private struct FloorEncounterItem: Identifiable {
    let id: String
    let displayName: String
    let floorSpan: String
    let dexEntry: BundledPokemonEntry?
}

private struct RecommendedBagItem: Identifiable {
    let id: String
    let name: String
    let spriteKey: String
    let reason: String
}

private struct FloorTacticalSummary {
    let bestLeadText: String?
    let threatText: String?
}

private struct SkyLiveContext {
    let dungeonID: Int
    let floor: Int
    let name: String
    let maxFloor: Int?
    let isDescending: Bool
    let encounters: [FloorEncounterItem]
    let wikiDungeon: WikiDungeonEntry?
    let wikiBoss: WikiBossEntry?
    let recommendedItems: [RecommendedBagItem]

    var floorLabel: String {
        isDescending ? "B\(floor)F" : "\(floor)F"
    }

    var maxFloorLabel: String? {
        guard let maxFloor else { return nil }
        return isDescending ? "B\(maxFloor)F" : "\(maxFloor)F"
    }

    private static let subSectionMap: [String: (parent: String, prefix: String)] = [
        "Upper Steam Cave": ("Steam Cave", "UP"),
        "Far Amp Plains": ("Amp Plains", "I"),
        "Quicksand Pit": ("Quicksand Cave", "DP"),
        "Deep Sealed Ruin": ("Sealed Ruin", "I"),
        "Lower Brine Cave": ("Brine Cave", "DP"),
        "Hidden Highland": ("Hidden Land", "I"),
        "Temporal Spire": ("Temporal Tower", "UP"),
        "Lower Crevice Cave": ("Crevice Cave", "DP"),
        "Deep Miracle Sea": ("Miracle Sea", "DP"),
        "Deep Spacial Rift": ("Spacial Rift", "DP"),
        "Deep Dark Crater": ("Dark Crater", "DP")
    ]

    private static let pokedexByLowerName: [String: BundledPokemonEntry] = {
        var map: [String: BundledPokemonEntry] = [:]
        for p in PMDWikiDatabase.pokedex {
            map[p.name.lowercased()] = p
        }
        return map
    }()

    static func resolve(dungeonID: Int, floor: Int) -> SkyLiveContext {
        let info = PMDGameData.dungeons.first { $0.id == dungeonID }
        let dungeonName = info?.name ?? "Dungeon #\(dungeonID)"
        let mapped = subSectionMap[dungeonName]
        let encKey = mapped?.parent ?? dungeonName
        let sectionPrefix = mapped?.prefix

        let floorList = PMDWikiDatabase.encounters[encKey]
        let isDescending: Bool = {
            if let rows = floorList?.rows {
                for row in rows where row.count >= 2 {
                    if row[1].contains("B1") || row[1].contains("B2") || row[1].contains("B3") {
                        return true
                    }
                }
            }
            return dungeonID == 1
        }()

        var matchedEncounters: [FloorEncounterItem] = []
        if let rows = floorList?.rows {
            var seen: Set<String> = []
            for row in rows where row.count >= 2 {
                let speciesLabel = row[0]
                let rangeText = row[1]
                if matchesFloor(rangeText, floor: floor, sectionPrefix: sectionPrefix) {
                    let baseName = speciesLabel
                        .split(separator: "(")
                        .first
                        .map { String($0).trimmingCharacters(in: .whitespaces) } ?? speciesLabel
                    let key = speciesLabel.lowercased()
                    if seen.insert(key).inserted {
                        let dex = pokedexByLowerName[baseName.lowercased()]
                        matchedEncounters.append(
                            FloorEncounterItem(
                                id: "\(dungeonID)-\(floor)-\(key)",
                                displayName: speciesLabel,
                                floorSpan: rangeText,
                                dexEntry: dex
                            )
                        )
                    }
                }
            }
        }

        let wikiDungeon: WikiDungeonEntry? = {
            if let exact = PMDWikiDatabase.dungeons.first(where: { $0.name.caseInsensitiveCompare(dungeonName) == .orderedSame }) {
                return exact
            }
            if let parent = mapped?.parent,
               let parentEntry = PMDWikiDatabase.dungeons.first(where: { $0.name.caseInsensitiveCompare(parent) == .orderedSame }) {
                return parentEntry
            }
            if dungeonName.hasPrefix("Zero Isle") {
                return PMDWikiDatabase.dungeons.first { $0.name.hasPrefix("Zero Isle") }
            }
            return nil
        }()

        let wikiBoss: WikiBossEntry? = {
            guard let bossName = wikiDungeon?.boss, !bossName.isEmpty, bossName != "None" else { return nil }
            return PMDWikiDatabase.bosses.first {
                $0.name.localizedCaseInsensitiveContains(bossName) ||
                bossName.localizedCaseInsensitiveContains($0.name) ||
                $0.location.localizedCaseInsensitiveContains(encKey)
            }
        }()

        let items = buildRecommendedItems(
            name: dungeonName,
            floor: floor,
            maxFloor: info?.maxFloor,
            wikiDungeon: wikiDungeon,
            encounters: matchedEncounters
        )

        return SkyLiveContext(
            dungeonID: dungeonID,
            floor: floor,
            name: dungeonName,
            maxFloor: info?.maxFloor,
            isDescending: isDescending,
            encounters: matchedEncounters,
            wikiDungeon: wikiDungeon,
            wikiBoss: wikiBoss,
            recommendedItems: items
        )
    }

    func tacticalSummary(for party: [BundledPokemonEntry]) -> FloorTacticalSummary? {
        let wildDex = encounters.compactMap(\.dexEntry)
        guard !party.isEmpty, !wildDex.isEmpty else { return nil }

        var bestMember: BundledPokemonEntry?
        var bestHits = 0
        for member in party {
            let hits = wildDex.filter { Gen4TypeChart.bestAttackMultiplier(attackerTypes: member.types, defenderTypes: $0.types) > 1.0 }.count
            if hits > bestHits {
                bestHits = hits
                bestMember = member
            }
        }

        var riskyMember: BundledPokemonEntry?
        var worstThreats = 0
        var threateningTypes: Set<String> = []
        for member in party {
            var count = 0
            var typesForMember: Set<String> = []
            for wild in wildDex {
                for wt in wild.types {
                    if Gen4TypeChart.multiplier(attackType: wt, defenderTypes: member.types) > 1.0 {
                        count += 1
                        typesForMember.insert(wt)
                        break
                    }
                }
            }
            if count > worstThreats {
                worstThreats = count
                riskyMember = member
                threateningTypes = typesForMember
            }
        }

        let bestLeadText: String? = bestMember.map {
            "\($0.name) (\($0.types.joined(separator: "/"))) hits \(bestHits)/\(wildDex.count) wild super-effectively"
        }

        let threatText: String? = riskyMember.map {
            let typeList = threateningTypes.sorted().prefix(2).joined(separator: "/")
            return "Watch out: \(typeList) threatens \($0.name) (\(worstThreats)/\(wildDex.count) wild)"
        }

        if bestLeadText == nil && threatText == nil { return nil }
        return FloorTacticalSummary(bestLeadText: bestLeadText, threatText: threatText)
    }

    private static func buildRecommendedItems(
        name: String,
        floor: Int,
        maxFloor: Int?,
        wikiDungeon: WikiDungeonEntry?,
        encounters: [FloorEncounterItem]
    ) -> [RecommendedBagItem] {
        var list: [RecommendedBagItem] = [
            RecommendedBagItem(id: "reviver", name: "Reviver Seed", spriteKey: "reviver_seed", reason: "Safety net"),
            RecommendedBagItem(id: "oran", name: "Oran Berry", spriteKey: "oran_berry", reason: "+100 HP")
        ]

        let lower = name.lowercased()
        let hasBoss = (wikiDungeon?.boss).map { !$0.isEmpty && $0 != "None" } ?? false
        let nearEnd = maxFloor.map { floor >= max($0 - 1, 1) } ?? false
        let hasSlab = encounters.contains { enc in
            guard let id = enc.dexEntry?.id else { return false }
            return PMDWikiDatabase.secretSlabIDs.contains(id)
        }

        if hasSlab {
            list.append(RecommendedBagItem(id: "slab", name: "Secret Slab", spriteKey: "secret_slab", reason: "Legend spawn"))
        }

        if lower.contains("mystifying") || lower.contains("aegis") || lower.contains("dark crater") || lower.contains("sky peak") {
            list.append(RecommendedBagItem(id: "foehold", name: "Foe-Hold Orb", spriteKey: "foe-hold_orb", reason: "Crowd control"))
        }

        if hasBoss && (nearEnd || lower.contains("temporal") || lower.contains("crater") || lower.contains("spacial")) {
            list.append(RecommendedBagItem(id: "sleep", name: "Sleep Seed", spriteKey: "sleep_seed", reason: "Boss lockdown"))
            list.append(RecommendedBagItem(id: "vile", name: "Vile Seed", spriteKey: "vile_seed", reason: "Drop boss Def"))
        }

        if lower.contains("temporal") || lower.contains("crater") || lower.contains("zero isle") || lower.contains("spacial") || floor >= 10 {
            list.append(RecommendedBagItem(id: "pure", name: "Pure Seed", spriteKey: "pure_seed", reason: "Warp to stairs"))
            list.append(RecommendedBagItem(id: "elixir", name: "Max Elixir", spriteKey: "max_elixir", reason: "Restore PP"))
        } else {
            list.append(RecommendedBagItem(id: "apple", name: "Apple", spriteKey: "apple", reason: "+50 Belly"))
            list.append(RecommendedBagItem(id: "escape", name: "Escape Orb", spriteKey: "escape_orb", reason: "Safe exit"))
        }

        return Array(list.prefix(6))
    }

    private static func matchesFloor(_ rangeText: String, floor: Int, sectionPrefix: String?) -> Bool {
        let tokens = rangeText.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        for rawToken in tokens {
            let upper = rawToken.uppercased()
            let tokenPrefix: String?
            if upper.hasPrefix("DP") {
                tokenPrefix = "DP"
            } else if upper.hasPrefix("UP") {
                tokenPrefix = "UP"
            } else if upper.hasPrefix("I") {
                tokenPrefix = "I"
            } else {
                tokenPrefix = nil
            }
            guard tokenPrefix == sectionPrefix else { continue }

            let cleaned: String
            if let tokenPrefix {
                cleaned = String(upper.dropFirst(tokenPrefix.count))
            } else {
                cleaned = upper
            }

            let bounds = cleaned.split(separator: "-")
            if bounds.count == 1 {
                if let single = Int(bounds[0].filter(\.isNumber)), single == floor {
                    return true
                }
            } else if bounds.count >= 2 {
                if let start = Int(bounds[0].filter(\.isNumber)),
                   let end = Int(bounds[1].filter(\.isNumber)),
                   (min(start, end)...max(start, end)).contains(floor) {
                    return true
                }
            }
        }
        return false
    }
}

private struct DungeonBiomePalette {
    let backdrop: Color
    let floorTile: Color
    let roomOutline: Color
    let corridor: Color
    let accent: Color

    static func forDungeon(name: String, id: Int) -> DungeonBiomePalette {
        let lower = name.lowercased()
        if lower.contains("crater") || lower.contains("volcano") || lower.contains("steam") || lower.contains("magma") {
            return DungeonBiomePalette(
                backdrop: Color(red: 0.14, green: 0.05, blue: 0.05),
                floorTile: Color(red: 0.72, green: 0.28, blue: 0.16),
                roomOutline: Color(red: 1.0, green: 0.62, blue: 0.30),
                corridor: Color(red: 0.52, green: 0.20, blue: 0.14),
                accent: Color(red: 1.0, green: 0.72, blue: 0.25)
            )
        }
        if lower.contains("forest") || lower.contains("woods") || lower.contains("jungle") || lower.contains("meadow") || lower.contains("sky peak") {
            return DungeonBiomePalette(
                backdrop: Color(red: 0.04, green: 0.12, blue: 0.08),
                floorTile: Color(red: 0.18, green: 0.56, blue: 0.36),
                roomOutline: Color(red: 0.52, green: 0.94, blue: 0.66),
                corridor: Color(red: 0.14, green: 0.42, blue: 0.28),
                accent: Color(red: 0.76, green: 0.96, blue: 0.44)
            )
        }
        if lower.contains("crystal") || lower.contains("blizzard") || lower.contains("crevice") || lower.contains("ice") || lower.contains("avalanche") {
            return DungeonBiomePalette(
                backdrop: Color(red: 0.05, green: 0.10, blue: 0.20),
                floorTile: Color(red: 0.24, green: 0.64, blue: 0.86),
                roomOutline: Color(red: 0.72, green: 0.95, blue: 1.0),
                corridor: Color(red: 0.18, green: 0.46, blue: 0.68),
                accent: Color(red: 0.64, green: 0.94, blue: 1.0)
            )
        }
        if lower.contains("temporal") || lower.contains("spacial") || lower.contains("hidden") || lower.contains("nightmare") || lower.contains("dark hill") {
            return DungeonBiomePalette(
                backdrop: Color(red: 0.08, green: 0.05, blue: 0.18),
                floorTile: Color(red: 0.38, green: 0.28, blue: 0.74),
                roomOutline: Color(red: 0.78, green: 0.70, blue: 1.0),
                corridor: Color(red: 0.28, green: 0.20, blue: 0.56),
                accent: Color(red: 0.98, green: 0.82, blue: 0.36)
            )
        }
        if lower.contains("beach") || lower.contains("sea") || lower.contains("brine") || lower.contains("waterfall") || lower.contains("coast") || lower.contains("marine") || id == 1 {
            return DungeonBiomePalette(
                backdrop: Color(red: 0.03, green: 0.09, blue: 0.19),
                floorTile: Color(red: 0.14, green: 0.48, blue: 0.76),
                roomOutline: Color(red: 0.45, green: 0.88, blue: 0.98),
                corridor: Color(red: 0.11, green: 0.36, blue: 0.58),
                accent: Color(red: 0.36, green: 0.92, blue: 0.98)
            )
        }
        return DungeonBiomePalette(
            backdrop: Color(red: 0.04, green: 0.08, blue: 0.16),
            floorTile: Color(red: 0.20, green: 0.48, blue: 0.78),
            roomOutline: Color(red: 0.55, green: 0.84, blue: 1.0),
            corridor: Color(red: 0.16, green: 0.36, blue: 0.60),
            accent: Color(red: 0.98, green: 0.80, blue: 0.28)
        )
    }
}

/* Authentic Explorers of Sky navy dialog chrome + rich color-coded text */
private enum ExplorersChrome {
    static let windowFill = LinearGradient(
        colors: [
            Color(red: 0.05, green: 0.11, blue: 0.25),
            Color(red: 0.08, green: 0.18, blue: 0.39)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    static let mapBackdrop = Color(red: 0.03, green: 0.07, blue: 0.15)
    static let outerBorder = Color(red: 0.44, green: 0.78, blue: 1.00)
    static let innerBorder = Color(red: 0.80, green: 0.93, blue: 1.00)
    static let goldAccent  = Color(red: 1.00, green: 0.84, blue: 0.36)
    static let hpGreen     = Color(red: 0.22, green: 0.92, blue: 0.44)
    static let hpYellow    = Color(red: 1.00, green: 0.84, blue: 0.24)
    static let hpRed       = Color(red: 1.00, green: 0.32, blue: 0.30)
    static let mapFloor    = Color(red: 0.22, green: 0.66, blue: 0.96)
    static let mapEdge     = Color(red: 0.56, green: 0.88, blue: 1.00)

    static func color(for token: SkyLogColor) -> Color {
        switch token {
        case .white:  return .white
        case .cyan:   return Color(red: 0.44, green: 0.92, blue: 1.00)
        case .yellow: return Color(red: 1.00, green: 0.90, blue: 0.36)
        case .green:  return Color(red: 0.42, green: 0.98, blue: 0.58)
        case .red:    return Color(red: 1.00, green: 0.44, blue: 0.44)
        case .gold:   return Color(red: 1.00, green: 0.82, blue: 0.40)
        }
    }

    static func styledText(for message: SkyLogMessage) -> Text {
        let segs = message.segments
        if segs.isEmpty { return Text("") }
        return segs.reduce(Text("")) { acc, seg in
            acc + Text(seg.text).foregroundColor(color(for: seg.color))
        }
    }
}

private enum SkyWikiEntityResolver {
    private static let builtInRareItemNames: [Int: String] = [
        16: "Mobile Scarf",
        24: "X-Ray Specs",
        30: "Tight Belt",
        53: "Friend Bow",
        57: "Golden Mask",
        58: "Amber Tear",
        66: "Miracle Chest",
        67: "Wonder Chest",
        71: "Sitrus Berry",
        73: "Reviver Seed",
        75: "Doom Seed",
        77: "Life Seed",
        88: "Ginseng",
        89: "Joy Seed",
        93: "Golden Seed",
        95: "Pure Seed",
        96: "Violent Seed",
        100: "Protein",
        101: "Calcium",
        102: "Iron",
        103: "Nectar",
        108: "Zinc",
        119: "White Gummi",
        120: "Red Gummi",
        121: "Blue Gummi",
        122: "Grass Gummi",
        123: "Yellow Gummi",
        124: "Clear Gummi",
        125: "Orange Gummi",
        126: "Pink Gummi",
        127: "Brown Gummi",
        128: "Sky Gummi",
        129: "Gold Gummi",
        130: "Green Gummi",
        131: "Gray Gummi",
        132: "Purple Gummi",
        133: "Royal Gummi",
        134: "Black Gummi",
        135: "Silver Gummi",
        136: "Wonder Gummi",
        173: "Mystery Part",
        174: "Secret Slab",
        180: "Sky Gift",
        182: "Key",
        186: "Lost Loot",
        362: "Link Box"
    ]

    private static let staticTerms: [(lower: String, canonical: String)] = {
        var seen: [String: String] = [:]
        func add(_ name: String) {
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.count >= 3 else { return }
            let key = trimmed.lowercased()
            if seen[key] == nil { seen[key] = trimmed }
        }
        for d in PMDWikiDatabase.dungeons { add(d.name) }
        for b in PMDWikiDatabase.bosses { add(b.name) }
        for i in PMDWikiDatabase.items { add(i.name) }
        for p in PMDWikiDatabase.pokedex { add(p.name) }
        return seen.map { ($0.key, $0.value) }.sorted { $0.lower.count > $1.lower.count }
    }()

    private static var cachedImportCount: Int = -1
    private static var cachedAllTerms: [(lower: String, canonical: String)] = []

    private static func allTerms() -> [(lower: String, canonical: String)] {
        let imported = SkyItemLibrary.shared.entries
        if imported.count == cachedImportCount && !cachedAllTerms.isEmpty {
            return cachedAllTerms
        }
        var seen: [String: String] = [:]
        for item in staticTerms { seen[item.lower] = item.canonical }
        for entry in imported {
            let trimmed = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.count >= 3 else { continue }
            let key = trimmed.lowercased()
            if seen[key] == nil { seen[key] = trimmed }
        }
        cachedImportCount = imported.count
        cachedAllTerms = seen.map { ($0.key, $0.value) }.sorted { $0.lower.count > $1.lower.count }
        return cachedAllTerms
    }

    static func resolveTarget(named query: String) -> WikiArticleTarget? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return nil }
        if let target = PMDWikiDatabase.resolveArticle(named: q) {
            return target
        }
        if let imported = SkyItemLibrary.shared.entries.first(where: { $0.name.caseInsensitiveCompare(q) == .orderedSame }) {
            return .item(imported)
        }
        return nil
    }

    static func resolveItem(itemID: Int) -> (name: String, target: WikiArticleTarget?) {
        if let imported = SkyItemLibrary.shared.entries.first(where: { $0.id == "sky-\(itemID)" }) {
            return (imported.name, .item(imported))
        }
        if let name = builtInRareItemNames[itemID] {
            return (name, resolveTarget(named: name))
        }
        if (188...254).contains(itemID) {
            return ("TM #\(itemID - 187)", nil)
        }
        if (364...399).contains(itemID) {
            return ("Treasure Box", nil)
        }
        if (146...165).contains(itemID) {
            return ("Evolution Item", nil)
        }
        if itemID >= 444 {
            return ("Exclusive Item #\(itemID)", nil)
        }
        return ("Item #\(itemID)", nil)
    }

    static func resolveSpecies(speciesID: Int) -> (name: String, target: WikiArticleTarget?) {
        let dex = SkySpeciesID.toNationalDex(speciesID)
        if let poke = PMDWikiDatabase.pokedex.first(where: { $0.id == dex }) {
            return (poke.name, .pokemon(poke))
        }
        return ("Pokémon #\(dex)", nil)
    }

    static func wikiURL(for query: String) -> URL? {
        var comps = URLComponents()
        comps.scheme = "pmdwiki"
        comps.host = "article"
        comps.queryItems = [URLQueryItem(name: "q", value: query)]
        return comps.url
    }

    static func query(from url: URL) -> String? {
        guard url.scheme == "pmdwiki" else { return nil }
        return URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first(where: { $0.name == "q" })?
            .value
    }

    private static func isWordChar(_ ch: Character) -> Bool {
        ch.isLetter || ch.isNumber
    }

    static func linkedAttributedText(for message: SkyLogMessage) -> AttributedString {
        let terms = allTerms()
        var out = AttributedString()
        for seg in message.segments {
            let baseColor = ExplorersChrome.color(for: seg.color)
            let raw = seg.text
            let lower = raw.lowercased()
            let chars = Array(raw)
            let lowerChars = Array(lower)
            var cursor = 0
            var plainBuf = ""

            func flushPlain() {
                if !plainBuf.isEmpty {
                    var part = AttributedString(plainBuf)
                    part.foregroundColor = baseColor
                    out.append(part)
                    plainBuf = ""
                }
            }

            while cursor < chars.count {
                let prevIsWord = cursor > 0 && isWordChar(chars[cursor - 1])
                var matchedCanonical: String? = nil
                var matchedLen = 0

                if !prevIsWord && isWordChar(chars[cursor]) {
                    let remaining = lowerChars.count - cursor
                    for term in terms {
                        let tLen = term.lower.count
                        if tLen > remaining { continue }
                        let tChars = Array(term.lower)
                        if tChars[0] != lowerChars[cursor] { continue }
                        let end = cursor + tLen
                        if end < lowerChars.count && isWordChar(lowerChars[end]) { continue }
                        var eq = true
                        for k in 1..<tLen {
                            if lowerChars[cursor + k] != tChars[k] {
                                eq = false
                                break
                            }
                        }
                        if eq {
                            matchedCanonical = term.canonical
                            matchedLen = tLen
                            break
                        }
                    }
                }

                if let canonical = matchedCanonical, let url = wikiURL(for: canonical) {
                    flushPlain()
                    let matchedSlice = String(chars[cursor..<(cursor + matchedLen)])
                    var linkPart = AttributedString(matchedSlice)
                    linkPart.foregroundColor = (seg.color == .white)
                        ? Color(red: 0.72, green: 0.94, blue: 1.0)
                        : baseColor
                    linkPart.underlineStyle = .single
                    linkPart.link = url
                    out.append(linkPart)
                    cursor += matchedLen
                } else {
                    plainBuf.append(chars[cursor])
                    cursor += 1
                }
            }
            flushPlain()
        }
        return out
    }
}

private struct ExplorersWindowModifier: ViewModifier {
    var cornerRadius: CGFloat = 10
    func body(content: Content) -> some View {
        content
            .background(ExplorersChrome.windowFill, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(ExplorersChrome.outerBorder.opacity(0.9), lineWidth: 2.0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: max(cornerRadius - 2.5, 4))
                    .stroke(ExplorersChrome.innerBorder.opacity(0.45), lineWidth: 0.9)
                    .padding(2.5)
            )
            .shadow(color: Color.black.opacity(0.45), radius: 6, x: 0, y: 3)
    }
}

private extension View {
    func explorersWindow(cornerRadius: CGFloat = 10) -> some View {
        modifier(ExplorersWindowModifier(cornerRadius: cornerRadius))
    }
}

private struct ExplorersHPBar: View {
    let hp: Int
    let maxHP: Int
    var height: CGFloat = 7

    var body: some View {
        let ratio = maxHP > 0 ? min(max(Double(hp) / Double(maxHP), 0), 1) : 0
        let fill: Color = ratio > 0.5 ? ExplorersChrome.hpGreen : (ratio > 0.25 ? ExplorersChrome.hpYellow : ExplorersChrome.hpRed)
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.black.opacity(0.72))
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [fill, fill.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: max(geo.size.width * CGFloat(ratio), hp > 0 ? 2 : 0))
                    .padding(1)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.white.opacity(0.55), lineWidth: 0.8)
            )
        }
        .frame(height: height)
    }
}

private struct ExplorersMessageLogBox: View {
    let entries: [LiveLogEntry]
    let isPreview: Bool
    let onClear: () -> Void
    let onOpenWiki: (WikiArticleTarget) -> Void

    private static let previewEntries: [LiveLogEntry] = [
        LiveLogEntry(id: -1, message: SkyLogMessage(rawText: "[CS:Q]Entered Beach Cave B3F.[CR]", startsGroup: true)),
        LiveLogEntry(id: -2, message: SkyLogMessage(rawText: "[CS:C]Shinx[CR] used [CS:M]Spark[CR]!", startsGroup: true)),
        LiveLogEntry(id: -3, message: SkyLogMessage(rawText: "[CS:N]Krabby[CR] took 42 damage! It's super effective!", startsGroup: false)),
        LiveLogEntry(id: -4, message: SkyLogMessage(rawText: "[CS:C]Skitty[CR] picked up the [CS:I]Golden Seed[CR] and [CS:I]Oran Berry[CR].", startsGroup: true))
    ]

    var body: some View {
        let shown = entries.isEmpty && isPreview ? Self.previewEntries : entries
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "text.bubble.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(ExplorersChrome.goldAccent)
                Text("MESSAGE LOG")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundColor(ExplorersChrome.goldAccent)
                if !shown.isEmpty {
                    Text("· Tap names for Wiki")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(ExplorersChrome.outerBorder.opacity(0.85))
                }
                Spacer()
                if !entries.isEmpty {
                    Text("\(entries.count)")
                        .font(.system(size: 9, weight: .bold).monospacedDigit())
                        .foregroundColor(.white.opacity(0.7))
                    Button("Clear", action: onClear)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(ExplorersChrome.outerBorder)
                        .buttonStyle(.plain)
                } else if isPreview {
                    Text("Sample DS log")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(.white.opacity(0.65))
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 7)
            .padding(.bottom, 5)

            Rectangle()
                .fill(ExplorersChrome.outerBorder.opacity(0.35))
                .frame(height: 1)
                .padding(.horizontal, 6)

            if shown.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.caption2)
                        .foregroundColor(ExplorersChrome.outerBorder.opacity(0.75))
                    Text("Waiting for live dungeon messages from 3DS…")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity, minHeight: 84, alignment: .center)
                .padding(.horizontal, 10)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: true) {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            ForEach(shown) { item in
                                if item.message.startsGroup && item.id != shown.first?.id {
                                    Rectangle()
                                        .fill(ExplorersChrome.outerBorder.opacity(0.28))
                                        .frame(height: 1)
                                        .padding(.vertical, 2)
                                }
                                Text(SkyWikiEntityResolver.linkedAttributedText(for: item.message))
                                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                                    .tint(ExplorersChrome.goldAccent)
                                    .shadow(color: .black.opacity(0.85), radius: 0.8, x: 0.8, y: 1)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .id(item.id)
                            }
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                    }
                    .frame(height: 126)
                    .environment(\.openURL, OpenURLAction { url in
                        if let q = SkyWikiEntityResolver.query(from: url),
                           let target = SkyWikiEntityResolver.resolveTarget(named: q) {
                            onOpenWiki(target)
                            return .handled
                        }
                        return .systemAction
                    })
                    .onChange(of: shown.last?.id) { lastID in
                        if let lastID {
                            withAnimation(.easeOut(duration: 0.18)) {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                }
            }
        }
        .explorersWindow(cornerRadius: 10)
    }
}

private enum ExplorersMapRenderer {
    static func makePreviewMap(dungeonID: Int, floor: Int) -> SkyLiveMinimap {
        var bits = [UInt8](repeating: 0, count: SkyLiveMinimap.byteCount)
        func setRect(x0: Int, y0: Int, x1: Int, y1: Int) {
            for y in y0...y1 {
                for x in x0...x1 {
                    let idx = y * SkyLiveMinimap.width + x
                    bits[idx >> 3] |= (UInt8(1) << (idx & 7))
                }
            }
        }
        // Three explored rooms + hallways
        setRect(x0: 7, y0: 6, x1: 18, y1: 15)
        setRect(x0: 18, y0: 10, x1: 27, y1: 11)
        setRect(x0: 27, y0: 8, x1: 37, y1: 18)
        setRect(x0: 13, y0: 15, x1: 14, y1: 22)
        setRect(x0: 10, y0: 21, x1: 22, y1: 26)
        let shift = (dungeonID + floor) % 3
        let blips: [SkyMapBlip] = [
            SkyMapBlip(kind: .ally, x: 11 + shift, y: 11, isVisible: true, detailID: 300),
            SkyMapBlip(kind: .enemy, x: 31, y: 12, isVisible: true, detailID: 98),
            SkyMapBlip(kind: .enemy, x: 18, y: 24, isVisible: true, detailID: 422),
            SkyMapBlip(kind: .enemy, x: 46, y: 9, isVisible: false, detailID: 222),
            SkyMapBlip(kind: .enemy, x: 44, y: 22, isVisible: false, detailID: 140),
            SkyMapBlip(kind: .item, x: 29, y: 15, isVisible: true, isRare: false, detailID: 70),
            SkyMapBlip(kind: .item, x: 15, y: 23, isVisible: true, isRare: true, detailID: 93),
            SkyMapBlip(kind: .item, x: 48, y: 14, isVisible: false, isRare: true, detailID: 73),
            SkyMapBlip(kind: .trap, x: 34, y: 16, isVisible: true, detailID: 1)
        ]
        return SkyLiveMinimap(
            exploredBits: Data(bits),
            playerX: 12 + shift,
            playerY: 10,
            stairsX: nil,
            stairsY: nil,
            blips: blips,
            trueStairsX: 47,
            trueStairsY: 24,
            hiddenStairsType: .secretBazaar,
            hiddenStairsX: 43,
            hiddenStairsY: 12,
            hiddenStairsVisible: false,
            hasKecleonShop: true,
            hasMonsterHouse: false
        )
    }

    static func sparklePath(center: CGPoint, outer: CGFloat, inner: CGFloat) -> Path {
        var p = Path()
        for i in 0..<8 {
            let angle = CGFloat(i) * (.pi / 4.0) - (.pi / 2.0)
            let rad = (i % 2 == 0) ? outer : inner
            let pt = CGPoint(x: center.x + cos(angle) * rad, y: center.y + sin(angle) * rad)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }

    static func drawLiveMinimap(
        gc: GraphicsContext,
        size: CGSize,
        map: SkyLiveMinimap,
        xray: Bool,
        pulse: Double,
        padTop: CGFloat = 28,
        padBottom: CGFloat = 28
    ) {
        let padX: CGFloat = 10
        let usableW = max(size.width - padX * 2, 56)
        let usableH = max(size.height - padTop - padBottom, 32)
        let cell = min(usableW / CGFloat(SkyLiveMinimap.width), usableH / CGFloat(SkyLiveMinimap.height))
        let mapW = cell * CGFloat(SkyLiveMinimap.width)
        let mapH = cell * CGFloat(SkyLiveMinimap.height)
        let originX = (size.width - mapW) * 0.5
        let originY = padTop + (usableH - mapH) * 0.5

        // Frame border (subtle cyan, glowing violet-gold tint when X-Ray Specs active)
        let frameRect = CGRect(x: originX - 2, y: originY - 2, width: mapW + 4, height: mapH + 4)
        gc.stroke(
            Path(roundedRect: frameRect, cornerRadius: 3),
            with: .color(xray ? ExplorersChrome.goldAccent.opacity(0.42) : ExplorersChrome.outerBorder.opacity(0.20)),
            lineWidth: xray ? 1.1 : 0.8
        )

        // Authentic Explorers of Sky explored cyan rooms & corridors with crisp wall edges
        for y in 0..<SkyLiveMinimap.height {
            for x in 0..<SkyLiveMinimap.width {
                if map.isExplored(x: x, y: y) {
                    let rx = originX + CGFloat(x) * cell
                    let ry = originY + CGFloat(y) * cell
                    let rect = CGRect(x: rx, y: ry, width: cell + 0.25, height: cell + 0.25)
                    gc.fill(Path(rect), with: .color(ExplorersChrome.mapFloor.opacity(0.72)))

                    let edgeStroke = ExplorersChrome.mapEdge.opacity(0.95)
                    if !map.isExplored(x: x, y: y - 1) {
                        gc.fill(Path(CGRect(x: rx, y: ry, width: cell + 0.25, height: 1.0)), with: .color(edgeStroke))
                    }
                    if !map.isExplored(x: x, y: y + 1) {
                        gc.fill(Path(CGRect(x: rx, y: ry + cell - 0.8, width: cell + 0.25, height: 1.0)), with: .color(edgeStroke))
                    }
                    if !map.isExplored(x: x - 1, y: y) {
                        gc.fill(Path(CGRect(x: rx, y: ry, width: 1.0, height: cell + 0.25)), with: .color(edgeStroke))
                    }
                    if !map.isExplored(x: x + 1, y: y) {
                        gc.fill(Path(CGRect(x: rx + cell - 0.8, y: ry, width: 1.0, height: cell + 0.25)), with: .color(edgeStroke))
                    }
                }
            }
        }

        // Regular Stairs (discovered, or unvisited revealed via X-Ray Specs)
        if let sx = map.stairsX, let sy = map.stairsY {
            let sSize = max(cell * 1.45, 6.5)
            let cx = originX + (CGFloat(sx) + 0.5) * cell
            let cy = originY + (CGFloat(sy) + 0.5) * cell
            let sRect = CGRect(x: cx - sSize * 0.5, y: cy - sSize * 0.5, width: sSize, height: sSize)
            gc.fill(Path(sRect), with: .color(Color(red: 0.05, green: 0.20, blue: 0.45)))
            gc.stroke(Path(sRect), with: .color(Color.cyan), lineWidth: 1.8)
        } else if xray, let tsx = map.trueStairsX, let tsy = map.trueStairsY {
            let sSize = max(cell * 1.55, 7.0)
            let cx = originX + (CGFloat(tsx) + 0.5) * cell
            let cy = originY + (CGFloat(tsy) + 0.5) * cell
            let halo = sSize * CGFloat(1.0 + 0.55 * pulse)
            let hRect = CGRect(x: cx - halo * 0.5, y: cy - halo * 0.5, width: halo, height: halo)
            gc.stroke(Path(hRect), with: .color(Color.cyan.opacity(0.25 + 0.55 * (1.0 - pulse))), lineWidth: 1.2)
            let sRect = CGRect(x: cx - sSize * 0.5, y: cy - sSize * 0.5, width: sSize, height: sSize)
            gc.fill(Path(sRect), with: .color(Color.cyan.opacity(0.22)))
            gc.stroke(Path(sRect), with: .color(Color.cyan), style: StrokeStyle(lineWidth: 1.6, dash: [2.5, 1.5]))
        }

        // Sparkling Secret Stairs (Secret Bazaar / Secret Room)
        if map.hiddenStairsType != .none,
           (xray || map.hiddenStairsVisible),
           let hx = map.hiddenStairsX,
           let hy = map.hiddenStairsY {
            let cx = originX + (CGFloat(hx) + 0.5) * cell
            let cy = originY + (CGFloat(hy) + 0.5) * cell
            let center = CGPoint(x: cx, y: cy)
            let haloR = max(cell * 1.6, 7.5) * CGFloat(0.85 + 0.55 * pulse)
            let haloRect = CGRect(x: cx - haloR, y: cy - haloR, width: haloR * 2, height: haloR * 2)
            gc.fill(Path(ellipseIn: haloRect), with: .color(Color(red: 0.92, green: 0.45, blue: 1.0).opacity(0.22 + 0.25 * (1.0 - pulse))))
            gc.stroke(Path(ellipseIn: haloRect), with: .color(ExplorersChrome.goldAccent.opacity(0.35 + 0.65 * pulse)), lineWidth: 1.3)

            let starOuter = max(cell * 1.35, 6.2) * CGFloat(0.85 + 0.25 * pulse)
            let starInner = starOuter * 0.36
            let star = sparklePath(center: center, outer: starOuter, inner: starInner)
            gc.fill(star, with: .color(pulse > 0.5 ? ExplorersChrome.goldAccent : Color(red: 0.95, green: 0.62, blue: 1.0)))
            gc.stroke(star, with: .color(.white), lineWidth: 0.9)
        }

        // Blips (filtered by visibility unless X-Ray Specs is ON)
        let activeBlips = map.visibleBlips(xray: xray)
        for blip in activeBlips {
            let cx = originX + (CGFloat(blip.x) + 0.5) * cell
            let cy = originY + (CGFloat(blip.y) + 0.5) * cell
            let center = CGPoint(x: cx, y: cy)

            switch blip.kind {
            case .trap:
                let r = max(cell * 0.52, 2.3)
                var xp = Path()
                xp.move(to: CGPoint(x: cx - r, y: cy - r))
                xp.addLine(to: CGPoint(x: cx + r, y: cy + r))
                xp.move(to: CGPoint(x: cx + r, y: cy - r))
                xp.addLine(to: CGPoint(x: cx - r, y: cy + r))
                let alpha = blip.isVisible ? 0.95 : 0.45
                gc.stroke(xp, with: .color(Color(red: 1.0, green: 0.45, blue: 0.95).opacity(alpha)), lineWidth: 1.2)

            case .item:
                if blip.isRare || blip.isShop {
                    // Sparkling / blinking rare item star + golden/emerald pulse halo!
                    let haloR = max(cell * 1.25, 5.5) * CGFloat(0.85 + 0.55 * pulse)
                    let haloRect = CGRect(x: cx - haloR, y: cy - haloR, width: haloR * 2, height: haloR * 2)
                    let auraColor = blip.isShop ? Color(red: 0.30, green: 1.0, blue: 0.62) : ExplorersChrome.goldAccent
                    gc.fill(Path(ellipseIn: haloRect), with: .color(auraColor.opacity(0.18 + 0.25 * (1.0 - pulse))))
                    gc.stroke(Path(ellipseIn: haloRect), with: .color(auraColor.opacity(0.35 + 0.65 * pulse)), lineWidth: 1.1)

                    let outer = max(cell * 1.05, 4.8) * CGFloat(0.85 + 0.25 * pulse)
                    let star = sparklePath(center: center, outer: outer, inner: outer * 0.35)
                    gc.fill(star, with: .color(pulse > 0.45 ? .white : auraColor))
                    gc.stroke(star, with: .color(auraColor), lineWidth: 0.9)
                } else {
                    let r = max(cell * 0.52, 2.3)
                    if blip.isVisible {
                        let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                        gc.fill(Path(ellipseIn: rect), with: .color(.cyan))
                    } else {
                        // Unexplored X-Ray item diamond
                        var d = Path()
                        d.move(to: CGPoint(x: cx, y: cy - r * 1.15))
                        d.addLine(to: CGPoint(x: cx + r * 1.15, y: cy))
                        d.addLine(to: CGPoint(x: cx, y: cy + r * 1.15))
                        d.addLine(to: CGPoint(x: cx - r * 1.15, y: cy))
                        d.closeSubpath()
                        gc.fill(d, with: .color(Color.cyan.opacity(0.85)))
                        gc.stroke(d, with: .color(.white.opacity(0.75)), lineWidth: 0.6)
                    }
                }

            case .ally:
                let r = max(cell * 0.65, 2.8)
                let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                gc.fill(Path(ellipseIn: rect), with: .color(ExplorersChrome.hpYellow))
                gc.stroke(Path(ellipseIn: rect), with: .color(.black.opacity(0.8)), lineWidth: 0.7)

            case .enemy:
                let r = max(cell * 0.68, 3.0)
                if !blip.isVisible {
                    // X-Ray unexplored foe sonar ring
                    let ringR = r * CGFloat(1.35 + 0.35 * pulse)
                    let ringRect = CGRect(x: cx - ringR, y: cy - ringR, width: ringR * 2, height: ringR * 2)
                    gc.stroke(Path(ellipseIn: ringRect), with: .color(ExplorersChrome.hpRed.opacity(0.45 + 0.4 * pulse)), lineWidth: 0.9)
                }
                let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                gc.fill(Path(ellipseIn: rect), with: .color(ExplorersChrome.hpRed))
                gc.stroke(Path(ellipseIn: rect), with: .color(blip.isRare ? ExplorersChrome.goldAccent : .white.opacity(0.85)), lineWidth: blip.isRare ? 1.3 : 0.65)
            }
        }

        // Classic DS Team Leader bright white/gold square
        if let px = map.playerX, let py = map.playerY {
            let cx = originX + (CGFloat(px) + 0.5) * cell
            let cy = originY + (CGFloat(py) + 0.5) * cell
            let r = max(cell * 0.9, 3.6)
            let pRect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
            gc.fill(Path(pRect), with: .color(.white))
            gc.stroke(Path(pRect), with: .color(ExplorersChrome.goldAccent), lineWidth: 1.3)
        }
    }
}

private struct DungeonMiniMapView: View {
    let context: SkyLiveContext
    let frameCount: UInt32?
    let badge: LiveSignalBadge
    let liveMap: SkyLiveMinimap?
    let leader: SkyLivePartyMember?
    let weather: SkyWeather
    let windTurns: Int?
    @Binding var xrayEnabled: Bool
    let onExpand: () -> Void

    var body: some View {
        let palette = DungeonBiomePalette.forDungeon(name: context.name, id: context.dungeonID)
        let shownBlips = liveMap?.visibleBlips(xray: xrayEnabled) ?? []
        let enemyCount = shownBlips.filter { $0.kind == .enemy }.count
        let itemCount = shownBlips.filter { $0.kind == .item }.count
        let rareCount = shownBlips.filter { $0.kind == .item && ($0.isRare || $0.isShop) }.count
        let showSecretStairs = (liveMap?.hiddenStairsType ?? .none) != .none && (xrayEnabled || (liveMap?.hiddenStairsVisible == true))
        let shouldAnimate = rareCount > 0 || showSecretStairs || xrayEnabled

        VStack(spacing: 0) {
            // Authentic Explorers of Sky Top-Screen Status Bar
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Text(context.floorLabel)
                        .font(.system(size: 13, weight: .black, design: .rounded).monospacedDigit())
                        .foregroundColor(ExplorersChrome.goldAccent)
                        .shadow(color: .black.opacity(0.9), radius: 0.5, x: 1, y: 1)
                    Text(context.name)
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .shadow(color: .black.opacity(0.9), radius: 0.5, x: 1, y: 1)
                }

                Spacer(minLength: 4)

                if let leader {
                    HStack(spacing: 6) {
                        Text("Lv.\(leader.level)")
                            .font(.system(size: 11, weight: .heavy, design: .rounded).monospacedDigit())
                            .foregroundColor(ExplorersChrome.goldAccent)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("HP \(leader.hp)/\(leader.maxHP)")
                                .font(.system(size: 10, weight: .heavy, design: .rounded).monospacedDigit())
                                .foregroundColor(.white)
                            ExplorersHPBar(hp: leader.hp, maxHP: leader.maxHP, height: 6)
                                .frame(width: 70)
                        }
                    }
                } else {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(badge.color)
                            .frame(width: 6, height: 6)
                        Text(badge.label)
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(ExplorersChrome.windowFill)

            Rectangle()
                .fill(ExplorersChrome.outerBorder.opacity(0.5))
                .frame(height: 1)

            // Authentic DS Top-Screen Translucent Map Canvas (Tap to open Full-Screen Landscape!)
            ZStack {
                ExplorersChrome.mapBackdrop

                Group {
                    if let liveMap {
                        TimelineView(.animation(minimumInterval: 0.08, paused: !shouldAnimate)) { timeline in
                            let t = timeline.date.timeIntervalSinceReferenceDate
                            let pulse = 0.5 + 0.5 * sin(t * 5.2)
                            Canvas { gc, size in
                                ExplorersMapRenderer.drawLiveMinimap(
                                    gc: gc,
                                    size: size,
                                    map: liveMap,
                                    xray: xrayEnabled,
                                    pulse: pulse,
                                    padTop: 28,
                                    padBottom: 26
                                )
                            }
                        }
                    } else {
                        Canvas { gc, size in
                            drawDungeonSchematic(gc: gc, size: size, palette: palette)
                        }
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { onExpand() }

                VStack {
                    HStack(spacing: 5) {
                        // X-Ray Specs Toggle Button
                        Button {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                xrayEnabled.toggle()
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: xrayEnabled ? "eye.fill" : "eye.slash")
                                    .font(.system(size: 9.5, weight: .bold))
                                Text("X-Ray")
                                    .font(.system(size: 9.5, weight: .heavy))
                            }
                            .foregroundColor(xrayEnabled ? .black : .white.opacity(0.9))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(
                                xrayEnabled ? ExplorersChrome.goldAccent : Color.black.opacity(0.68),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().stroke(
                                    xrayEnabled ? Color.white.opacity(0.9) : ExplorersChrome.outerBorder.opacity(0.55),
                                    lineWidth: 0.9
                                )
                            )
                        }
                        .buttonStyle(.plain)

                        if showSecretStairs, let hst = liveMap?.hiddenStairsType {
                            Label(hst.label, systemImage: "sparkles")
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundColor(Color(red: 0.98, green: 0.72, blue: 1.0))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.purple.opacity(0.55), in: Capsule())
                                .overlay(Capsule().stroke(ExplorersChrome.goldAccent.opacity(0.8), lineWidth: 0.8))
                        } else if weather != .clear {
                            Label(weather.label, systemImage: weather.symbolName)
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundColor(ExplorersChrome.goldAccent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.black.opacity(0.65), in: Capsule())
                        }

                        if let wind = windTurns, wind > 0 && wind <= 250 {
                            Label("Wind \(wind)", systemImage: "wind")
                                .font(.system(size: 9.5, weight: .bold).monospacedDigit())
                                .foregroundColor(ExplorersChrome.hpRed)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.black.opacity(0.7), in: Capsule())
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Circle()
                                .fill(badge.color)
                                .frame(width: 5.5, height: 5.5)
                            Text(badge.label)
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundColor(.white)
                            if let frameCount {
                                Text("V\(frameCount)")
                                    .font(.system(size: 8.5, weight: .medium).monospacedDigit())
                                    .foregroundColor(.white.opacity(0.72))
                            }
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.65), in: Capsule())

                        Button(action: onExpand) {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundColor(.white)
                                .padding(5)
                                .background(Color.black.opacity(0.68), in: Circle())
                                .overlay(Circle().stroke(ExplorersChrome.outerBorder.opacity(0.6), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Expand map to full-screen landscape")
                    }

                    Spacer()

                    HStack(spacing: 6) {
                        HStack(spacing: 6) {
                            legendDot(color: .white, label: "You")
                            legendDot(color: ExplorersChrome.hpYellow, label: "Ally")
                            legendDot(color: ExplorersChrome.hpRed, label: enemyCount > 0 ? "Foe \(enemyCount)" : "Foe")
                            legendDot(color: .cyan, label: itemCount > 0 ? "Item \(itemCount)" : "Item")
                            if rareCount > 0 {
                                HStack(spacing: 2) {
                                    Image(systemName: "sparkle")
                                        .font(.system(size: 7.5, weight: .black))
                                        .foregroundColor(ExplorersChrome.goldAccent)
                                    Text("Rare \(rareCount)")
                                        .foregroundColor(ExplorersChrome.goldAccent)
                                }
                            }
                            legendSquare(color: ExplorersChrome.mapEdge, label: "Stairs")
                        }
                        .font(.system(size: 9, weight: .bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(Color.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 6))

                        Spacer()
                    }
                }
                .padding(7)
            }
            .frame(height: 194)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .explorersWindow(cornerRadius: 10)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(context.name), \(context.floorLabel), \(badge.label)")
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 5.5, height: 5.5)
            Text(label).foregroundColor(.white.opacity(0.9))
        }
    }

    private func legendSquare(color: Color, label: String) -> some View {
        HStack(spacing: 3) {
            Rectangle().stroke(color, lineWidth: 1.3).frame(width: 6, height: 6)
            Text(label).foregroundColor(.white.opacity(0.9))
        }
    }

    private func seededUnit(_ salt: UInt64) -> CGFloat {
        var x = (UInt64(max(context.dungeonID, 0)) &* 73856093) ^ (UInt64(max(context.floor, 0)) &* 19349663) ^ (salt &* 83492791)
        x ^= x >> 30
        x = x &* 0xbf58476d1ce4e5b9
        x ^= x >> 27
        x = x &* 0x94d049bb133111eb
        x ^= x >> 31
        return CGFloat(x % 1000) / 1000.0
    }

    private func drawDungeonSchematic(gc: GraphicsContext, size: CGSize, palette: DungeonBiomePalette) {
        let step: CGFloat = 10
        var grid = Path()
        var x: CGFloat = 0
        while x <= size.width {
            grid.move(to: CGPoint(x: x, y: 0))
            grid.addLine(to: CGPoint(x: x, y: size.height))
            x += step
        }
        var y: CGFloat = 0
        while y <= size.height {
            grid.move(to: CGPoint(x: 0, y: y))
            grid.addLine(to: CGPoint(x: size.width, y: y))
            y += step
        }
        gc.stroke(grid, with: .color(.white.opacity(0.05)), lineWidth: 0.5)

        let padX: CGFloat = 22
        let padTop: CGFloat = 44
        let padBottom: CGFloat = 32
        let usableW = max(size.width - padX * 2, 80)
        let usableH = max(size.height - padTop - padBottom, 40)

        let roomCount = 4 + (Int(seededUnit(1) * 3) % 2)
        var rooms: [CGRect] = []
        for idx in 0..<roomCount {
            let slotW = usableW / CGFloat(roomCount)
            let rw = max(28, min(slotW * 0.72, 28 + seededUnit(UInt64(idx * 7 + 2)) * 22))
            let rh = max(20, min(usableH * 0.72, 20 + seededUnit(UInt64(idx * 7 + 3)) * 22))
            let rx = padX + CGFloat(idx) * slotW + seededUnit(UInt64(idx * 7 + 4)) * max(slotW - rw - 6, 1)
            let ry = padTop + seededUnit(UInt64(idx * 7 + 5)) * max(usableH - rh, 1)
            rooms.append(CGRect(x: rx, y: ry, width: rw, height: rh))
        }

        for idx in 0..<(rooms.count - 1) {
            let a = CGPoint(x: rooms[idx].midX, y: rooms[idx].midY)
            let b = CGPoint(x: rooms[idx + 1].midX, y: rooms[idx + 1].midY)
            let midX = (a.x + b.x) * 0.5
            var corridor = Path()
            corridor.move(to: a)
            corridor.addLine(to: CGPoint(x: midX, y: a.y))
            corridor.addLine(to: CGPoint(x: midX, y: b.y))
            corridor.addLine(to: b)
            gc.stroke(corridor, with: .color(palette.corridor), style: StrokeStyle(lineWidth: 6, lineCap: .square, lineJoin: .miter))
            gc.stroke(corridor, with: .color(palette.roomOutline.opacity(0.45)), style: StrokeStyle(lineWidth: 1.5, lineCap: .square, lineJoin: .miter))
        }

        for room in rooms {
            let rectPath = Path(roundedRect: room, cornerRadius: 2)
            gc.fill(rectPath, with: .color(palette.floorTile.opacity(0.85)))
            gc.stroke(rectPath, with: .color(palette.roomOutline.opacity(0.9)), lineWidth: 1.4)
        }

        if let start = rooms.first {
            let center = CGPoint(x: start.midX, y: start.midY)
            var arrow = Path()
            arrow.move(to: CGPoint(x: center.x, y: center.y - 5))
            arrow.addLine(to: CGPoint(x: center.x + 4.5, y: center.y + 4))
            arrow.addLine(to: CGPoint(x: center.x - 4.5, y: center.y + 4))
            arrow.closeSubpath()
            gc.fill(arrow, with: .color(.yellow))
            gc.stroke(arrow, with: .color(.black.opacity(0.8)), lineWidth: 0.8)
        }

        if let end = rooms.last {
            let s = CGRect(x: end.midX - 4.5, y: end.midY - 4.5, width: 9, height: 9)
            gc.fill(Path(s), with: .color(.cyan))
            gc.stroke(Path(s), with: .color(.white), lineWidth: 1)
        }

        let wildDots = min(max(context.encounters.count, 1), 6)
        if rooms.count >= 2 {
            for i in 0..<wildDots {
                let room = rooms[1 + (i % max(rooms.count - 1, 1))]
                let dx = room.minX + 6 + seededUnit(UInt64(100 + i * 3)) * max(room.width - 12, 2)
                let dy = room.minY + 6 + seededUnit(UInt64(101 + i * 3)) * max(room.height - 12, 2)
                let dot = CGRect(x: dx - 2.5, y: dy - 2.5, width: 5, height: 5)
                gc.fill(Path(ellipseIn: dot), with: .color(.red))
                gc.stroke(Path(ellipseIn: dot), with: .color(.white.opacity(0.85)), lineWidth: 0.6)
            }
        }
    }
}

private struct LiveLinkRecruitPickerSheet: View {
    let teamName: String
    let heroDexID: Int
    let partnerDexID: Int
    @Binding var recruitIDs: [Int]
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var query = ""

    private var filtered: [BundledPokemonEntry] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return PMDWikiDatabase.pokedex }
        return PMDWikiDatabase.pokedex.filter {
            $0.name.localizedCaseInsensitiveContains(q) || String($0.id) == q
        }
    }

    var body: some View {
        let t = themeMgr.current
        NavigationStack {
            VStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Hero & Partner sync automatically from the Team Customizer in the top-right bar. Pick up to 2 extra dungeon recruits below.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            fixedTeamChip(dexID: heroDexID, role: "Hero", t: t)
                            if partnerDexID != heroDexID {
                                fixedTeamChip(dexID: partnerDexID, role: "Partner", t: t)
                            }
                            ForEach(recruitIDs, id: \.self) { dexID in
                                HStack(spacing: 6) {
                                    CachedPokemonPortrait(dexID: dexID, fallbackSymbol: "pawprint.fill", size: 28)
                                    Text(PMDWikiDatabase.pokemonName(for: dexID))
                                        .font(.caption.bold())
                                    Button {
                                        recruitIDs.removeAll { $0 == dexID }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(t.cardBackground, in: Capsule())
                                .overlay(Capsule().stroke(t.accent.opacity(0.6), lineWidth: 1))
                            }
                        }
                    }
                }
                .padding(.horizontal)

                List(filtered) { mon in
                    let isCore = (mon.id == heroDexID || mon.id == partnerDexID)
                    let isRecruit = recruitIDs.contains(mon.id)
                    Button {
                        if isRecruit {
                            recruitIDs.removeAll { $0 == mon.id }
                        } else if !isCore && recruitIDs.count < 2 {
                            recruitIDs.append(mon.id)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            CachedPokemonPortrait(dexID: mon.id, fallbackSymbol: "pawprint.fill", size: 38)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("#\(String(format: "%03d", mon.id)) \(mon.name)")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.primary)
                                Text("\(mon.types.joined(separator: " / ")) · IQ \(mon.iqGroup)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if isCore {
                                Text(mon.id == heroDexID ? "Hero" : "Partner")
                                    .font(.caption2.bold())
                                    .foregroundColor(.orange)
                            } else if isRecruit {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            } else if recruitIDs.count >= 2 {
                                Text("Full")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .disabled(isCore || (!isRecruit && recruitIDs.count >= 2))
                }
                .listStyle(.plain)
            }
            .searchable(text: $query, prompt: "Search 493 Pokémon by name or #")
            .navigationTitle("\(teamName) Recruits (\(recruitIDs.count)/2)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear") { recruitIDs.removeAll() }
                        .disabled(recruitIDs.isEmpty)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func fixedTeamChip(dexID: Int, role: String, t: PMDAppTheme) -> some View {
        HStack(spacing: 6) {
            CachedPokemonPortrait(dexID: dexID, fallbackSymbol: "pawprint.fill", size: 28)
            VStack(alignment: .leading, spacing: 0) {
                Text(PMDWikiDatabase.pokemonName(for: dexID))
                    .font(.caption2.bold())
                Text(role)
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(t.cardBackground, in: Capsule())
        .overlay(Capsule().stroke(t.gold.opacity(0.7), lineWidth: 1))
    }
}

private struct LiveWikiModalSheet: View {
    let initialTarget: WikiArticleTarget
    @Environment(\.dismiss) private var dismiss
    @State private var navPath: [WikiArticleTarget] = []

    var body: some View {
        NavigationStack(path: $navPath) {
            WikiArticleDetailView(target: initialTarget, onNavigate: { nextTarget in
                navPath.append(nextTarget)
            }, onDismissSheet: {
                dismiss()
            })
            .navigationDestination(for: WikiArticleTarget.self) { target in
                WikiArticleDetailView(target: target, onNavigate: { nextTarget in
                    navPath.append(nextTarget)
                }, onDismissSheet: {
                    dismiss()
                })
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct LandscapeDungeonMapModal: View {
    let context: SkyLiveContext
    let frameCount: UInt32?
    let badge: LiveSignalBadge
    let liveMap: SkyLiveMinimap?
    let leader: SkyLivePartyMember?
    let weather: SkyWeather
    let windTurns: Int?
    @Binding var xrayEnabled: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var modalWikiTarget: WikiArticleTarget?
    @State private var zoomScale: CGFloat = 1.0
    @State private var lastZoomScale: CGFloat = 1.0
    @State private var panOffset: CGSize = .zero
    @State private var lastPanOffset: CGSize = .zero

    private struct RadarChip: Identifiable {
        let id: String
        let label: String
        let icon: String
        let color: Color
        let target: WikiArticleTarget?
    }

    private func rareAndFoeChips(map: SkyLiveMinimap) -> [RadarChip] {
        var chips: [RadarChip] = []
        let blips = map.visibleBlips(xray: xrayEnabled)

        if map.hiddenStairsType != .none && (xrayEnabled || map.hiddenStairsVisible) {
            chips.append(RadarChip(
                id: "secret_stairs",
                label: map.hiddenStairsType.label,
                icon: "sparkles",
                color: Color(red: 0.96, green: 0.65, blue: 1.0),
                target: nil
            ))
        }
        if xrayEnabled && map.hasKecleonShop {
            chips.append(RadarChip(
                id: "kecleon_shop",
                label: "Kecleon Shop",
                icon: "bag.fill",
                color: ExplorersChrome.hpGreen,
                target: SkyWikiEntityResolver.resolveTarget(named: "Kecleon")
            ))
        }
        if xrayEnabled && map.hasMonsterHouse {
            chips.append(RadarChip(
                id: "monster_house",
                label: "Monster House!",
                icon: "exclamationmark.triangle.fill",
                color: ExplorersChrome.hpRed,
                target: nil
            ))
        }

        var seenItems: Set<Int> = []
        for blip in blips where blip.kind == .item && (blip.isRare || blip.isShop) && blip.detailID > 0 {
            if seenItems.insert(blip.detailID).inserted {
                let info = SkyWikiEntityResolver.resolveItem(itemID: blip.detailID)
                chips.append(RadarChip(
                    id: "item_\(blip.detailID)",
                    label: blip.isShop ? "\(info.name) (Shop)" : info.name,
                    icon: "sparkle",
                    color: blip.isShop ? ExplorersChrome.hpGreen : ExplorersChrome.goldAccent,
                    target: info.target
                ))
            }
        }

        var seenFoes: Set<Int> = []
        for blip in blips where blip.kind == .enemy && blip.detailID > 0 {
            let dex = SkySpeciesID.toNationalDex(blip.detailID)
            if seenFoes.insert(dex).inserted {
                let info = SkyWikiEntityResolver.resolveSpecies(speciesID: blip.detailID)
                chips.append(RadarChip(
                    id: "foe_\(dex)",
                    label: info.name,
                    icon: "flame.fill",
                    color: ExplorersChrome.hpRed,
                    target: info.target
                ))
            }
        }
        return chips
    }

    var body: some View {
        GeometryReader { geo in
            let forceRotate = geo.size.height > geo.size.width
            let stageW = forceRotate ? geo.size.height : geo.size.width
            let stageH = forceRotate ? geo.size.width : geo.size.height

            ZStack {
                ExplorersChrome.mapBackdrop.ignoresSafeArea()

                landscapeStage
                    .frame(width: stageW, height: stageH)
                    .rotationEffect(forceRotate ? .degrees(90) : .zero)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.5)
            }
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
        .sheet(item: $modalWikiTarget) { target in
            LiveWikiModalSheet(initialTarget: target)
        }
    }

    @ViewBuilder
    private var landscapeStage: some View {
        let shownBlips = liveMap?.visibleBlips(xray: xrayEnabled) ?? []
        let enemyCount = shownBlips.filter { $0.kind == .enemy }.count
        let itemCount = shownBlips.filter { $0.kind == .item }.count
        let rareCount = shownBlips.filter { $0.kind == .item && ($0.isRare || $0.isShop) }.count
        let chips = liveMap.map(rareAndFoeChips(map:)) ?? []

        VStack(spacing: 0) {
            // Giant DS Top-Screen Status Header
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Text(context.floorLabel)
                        .font(.system(size: 16, weight: .black, design: .rounded).monospacedDigit())
                        .foregroundColor(ExplorersChrome.goldAccent)
                    Text(context.name)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                }

                if let leader {
                    HStack(spacing: 6) {
                        Text("Lv.\(leader.level)")
                            .font(.system(size: 12, weight: .heavy, design: .rounded).monospacedDigit())
                            .foregroundColor(ExplorersChrome.goldAccent)
                        Text("HP \(leader.hp)/\(leader.maxHP)")
                            .font(.system(size: 11.5, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundColor(.white)
                        ExplorersHPBar(hp: leader.hp, maxHP: leader.maxHP, height: 7)
                            .frame(width: 82)
                    }
                }

                if weather != .clear {
                    Label(weather.label, systemImage: weather.symbolName)
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(ExplorersChrome.goldAccent)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.45), in: Capsule())
                }
                if let wind = windTurns, wind > 0 && wind <= 250 {
                    Label("Wind \(wind)", systemImage: "wind")
                        .font(.system(size: 10.5, weight: .bold).monospacedDigit())
                        .foregroundColor(ExplorersChrome.hpRed)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.55), in: Capsule())
                }

                Spacer(minLength: 6)

                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        xrayEnabled.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: xrayEnabled ? "eye.fill" : "eye.slash")
                            .font(.system(size: 11, weight: .bold))
                        Text(xrayEnabled ? "X-Ray ON" : "X-Ray Specs")
                            .font(.system(size: 11, weight: .heavy))
                    }
                    .foregroundColor(xrayEnabled ? .black : .white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(xrayEnabled ? ExplorersChrome.goldAccent : Color.black.opacity(0.55), in: Capsule())
                    .overlay(Capsule().stroke(xrayEnabled ? Color.white : ExplorersChrome.outerBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)

                if zoomScale > 1.02 {
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            zoomScale = 1.0
                            lastZoomScale = 1.0
                            panOffset = .zero
                            lastPanOffset = .zero
                        }
                    } label: {
                        Text("\(Int(zoomScale * 100))% ↺")
                            .font(.system(size: 10.5, weight: .bold).monospacedDigit())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.black.opacity(0.55), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Button { dismiss() } label: {
                    Label("Close", systemImage: "xmark.circle.fill")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.55), in: Capsule())
                        .overlay(Capsule().stroke(ExplorersChrome.outerBorder.opacity(0.8), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 8)
            .background(ExplorersChrome.windowFill)

            Rectangle()
                .fill(ExplorersChrome.outerBorder.opacity(0.7))
                .frame(height: 1.5)

            // Giant Full-Bleed Interactive Map Canvas
            ZStack {
                ExplorersChrome.mapBackdrop

                if let liveMap {
                    TimelineView(.animation(minimumInterval: 0.08)) { timeline in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        let pulse = 0.5 + 0.5 * sin(t * 5.2)
                        Canvas { gc, size in
                            ExplorersMapRenderer.drawLiveMinimap(
                                gc: gc,
                                size: size,
                                map: liveMap,
                                xray: xrayEnabled,
                                pulse: pulse,
                                padTop: 10,
                                padBottom: 10
                            )
                        }
                    }
                    .scaleEffect(zoomScale)
                    .offset(panOffset)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { val in
                                zoomScale = min(max(lastZoomScale * val, 1.0), 3.0)
                            }
                            .onEnded { _ in
                                lastZoomScale = zoomScale
                                if zoomScale <= 1.01 {
                                    withAnimation(.easeOut(duration: 0.15)) {
                                        panOffset = .zero
                                        lastPanOffset = .zero
                                    }
                                }
                            }
                    )
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { val in
                                guard zoomScale > 1.01 else { return }
                                panOffset = CGSize(
                                    width: lastPanOffset.width + val.translation.width,
                                    height: lastPanOffset.height + val.translation.height
                                )
                            }
                            .onEnded { _ in
                                lastPanOffset = panOffset
                            }
                    )
                    .onTapGesture(count: 2) {
                        withAnimation(.easeOut(duration: 0.18)) {
                            if zoomScale > 1.05 {
                                zoomScale = 1.0
                                lastZoomScale = 1.0
                                panOffset = .zero
                                lastPanOffset = .zero
                            } else {
                                zoomScale = 1.85
                                lastZoomScale = 1.85
                            }
                        }
                    }
                } else {
                    Text("Waiting for live 56×32 map data…")
                        .font(.subheadline.bold())
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .clipped()
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Rectangle()
                .fill(ExplorersChrome.outerBorder.opacity(0.55))
                .frame(height: 1)

            // Bottom Floor Radar, Clickable Rare Loot & Legend Strip
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    modalLegendDot(.white, "You")
                    modalLegendDot(ExplorersChrome.hpYellow, "Ally")
                    modalLegendDot(ExplorersChrome.hpRed, "Foe \(enemyCount)")
                    modalLegendDot(.cyan, "Item \(itemCount)")
                    if rareCount > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "sparkle")
                                .font(.system(size: 8.5, weight: .black))
                                .foregroundColor(ExplorersChrome.goldAccent)
                            Text("Rare \(rareCount)")
                                .foregroundColor(ExplorersChrome.goldAccent)
                        }
                    }
                }
                .font(.system(size: 10, weight: .bold))

                if !chips.isEmpty {
                    Rectangle()
                        .fill(ExplorersChrome.outerBorder.opacity(0.4))
                        .frame(width: 1, height: 18)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(chips) { chip in
                                if let target = chip.target {
                                    Button {
                                        modalWikiTarget = target
                                    } label: {
                                        chipLabel(chip, clickable: true)
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    chipLabel(chip, clickable: false)
                                }
                            }
                        }
                    }
                } else {
                    Spacer()
                }

                if let frameCount {
                    Text("\(badge.label) · V\(frameCount)")
                        .font(.system(size: 9.5, weight: .semibold).monospacedDigit())
                        .foregroundColor(.white.opacity(0.68))
                }
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 7)
            .background(ExplorersChrome.windowFill)
        }
    }

    private func chipLabel(_ chip: RadarChip, clickable: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: chip.icon)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(chip.color)
            Text(chip.label)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
            if clickable {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 8))
                    .foregroundColor(ExplorersChrome.outerBorder)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.black.opacity(0.55), in: Capsule())
        .overlay(Capsule().stroke(chip.color.opacity(0.75), lineWidth: 0.9))
    }

    private func modalLegendDot(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label).foregroundColor(.white.opacity(0.92))
        }
    }
}

struct LiveLinkView: View {
    @StateObject private var receiver = SkyReceiver()
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var itemLibrary = SkyItemLibrary.shared
    @Environment(\.scenePhase) private var phase

    @AppStorage("teamName") private var teamName: String = "Team Poképals"
    @AppStorage("teamHeroDexID") private var heroDexID: Int = 25
    @AppStorage("teamPartnerDexID") private var partnerDexID: Int = 447
    @AppStorage("pmdLiveLinkRecruitIDs") private var recruitIDsRaw: String = ""

    @State private var localIPv4: String? = LocalNetworkAddress.wifiIPv4()
    @State private var copiedIP = false
    @State private var showingRecruitPicker = false
    @State private var activeWikiTarget: WikiArticleTarget?
    @State private var showingExpandedMap = false
    @State private var xrayEnabled = false

    @State private var previewEnabled = false
    @State private var previewDungeonID = 1
    @State private var previewFloor = 3
    @State private var dsFocusOnly = false

    private static let previewPresets: [(label: String, id: Int, floor: Int)] = [
        ("Beach Cave", 1, 3),
        ("Mt. Bristle", 4, 6),
        ("Mystifying", 44, 10),
        ("Temporal", 41, 13),
        ("Dark Crater", 67, 15),
        ("Zero Isle N", 99, 75)
    ]

    private var recruitIDs: [Int] {
        var seen: Set<Int> = [heroDexID, partnerDexID]
        var result: [Int] = []
        for token in recruitIDsRaw.split(separator: ",") {
            if let id = Int(token.trimmingCharacters(in: .whitespaces)),
               seen.insert(id).inserted {
                result.append(id)
                if result.count == 2 { break }
            }
        }
        return result
    }

    private var recruitBinding: Binding<[Int]> {
        Binding(
            get: { recruitIDs },
            set: { newValue in
                recruitIDsRaw = newValue.prefix(2).map(String.init).joined(separator: ",")
            }
        )
    }

    private var partySlots: [(role: String, entry: BundledPokemonEntry)] {
        var ids: [(String, Int)] = [("L", heroDexID)]
        if partnerDexID != heroDexID {
            ids.append(("P", partnerDexID))
        }
        for rid in recruitIDs {
            ids.append(("R", rid))
        }
        return ids.compactMap { role, dexID in
            guard let entry = PMDWikiDatabase.pokedex.first(where: { $0.id == dexID }) else { return nil }
            return (role, entry)
        }
    }

    private var activeDisplayState: (
        dungeonID: Int,
        floor: Int,
        frame: UInt32?,
        badge: LiveSignalBadge,
        liveParty: [SkyLivePartyMember],
        liveMap: SkyLiveMinimap?,
        weather: SkyWeather,
        windTurns: Int?
    )? {
        if let live = receiver.packet {
            return (live.dungeon, live.floor, live.frame, .live, live.party, live.minimap, live.weather, live.windTurns)
        }
        if let last = receiver.lastSnapshot {
            return (last.dungeon, last.floor, last.frame, .lastSeen, last.party, last.minimap, last.weather, last.windTurns)
        }
        if previewEnabled {
            let sampleMap = ExplorersMapRenderer.makePreviewMap(dungeonID: previewDungeonID, floor: previewFloor)
            return (previewDungeonID, previewFloor, nil, .preview, [], sampleMap, .clear, nil)
        }
        return nil
    }

    private var previewMaxFloor: Int {
        PMDGameData.dungeons.first(where: { $0.id == previewDungeonID })?.maxFloor ?? 20
    }

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 12) {
            headerSection(t: t)
            phoneAddressBar(t: t)

            if previewEnabled && receiver.displayPacket == nil {
                previewControlsBar(t: t)
            }

            if let display = activeDisplayState {
                let ctx = SkyLiveContext.resolve(dungeonID: display.dungeonID, floor: display.floor)
                let leader = display.liveParty.first(where: { $0.isLeader }) ?? display.liveParty.first
                let partyEntries: [BundledPokemonEntry] = {
                    if !display.liveParty.isEmpty {
                        return display.liveParty.compactMap { member in
                            PMDWikiDatabase.pokedex.first { $0.id == member.dexID }
                        }
                    }
                    return partySlots.map(\.entry)
                }()

                // Authentic Explorers of Sky Dual-Screen Companion Block
                VStack(spacing: 8) {
                    DungeonMiniMapView(
                        context: ctx,
                        frameCount: display.frame,
                        badge: display.badge,
                        liveMap: display.liveMap,
                        leader: leader,
                        weather: display.weather,
                        windTurns: display.windTurns,
                        xrayEnabled: $xrayEnabled,
                        onExpand: { showingExpandedMap = true }
                    )

                    ExplorersMessageLogBox(
                        entries: receiver.logHistory,
                        isPreview: display.badge == .preview,
                        onClear: { receiver.clearLog() },
                        onOpenWiki: { target in activeWikiTarget = target }
                    )

                    partySection(t: t, liveParty: display.liveParty)
                }

                // Quick toggle between DS-only Game Focus and + Floor Wiki Intel
                HStack(spacing: 8) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { dsFocusOnly = false }
                    } label: {
                        Label("DS + Wiki", systemImage: "rectangle.split.1x2.fill")
                            .font(.caption2.bold())
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PMDActionButtonStyle(prominent: !dsFocusOnly, compact: true))

                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { dsFocusOnly = true }
                    } label: {
                        Label("DS Focus", systemImage: "gamecontroller.fill")
                            .font(.caption2.bold())
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PMDActionButtonStyle(prominent: dsFocusOnly, compact: true))
                }

                if !dsFocusOnly {
                    if let maxFloor = ctx.maxFloor, maxFloor > 0 {
                        floorProgressBar(ctx: ctx, maxFloor: maxFloor, t: t)
                    }

                    if let tactical = ctx.tacticalSummary(for: partyEntries) {
                        tacticalRadarSection(tactical: tactical, t: t)
                    }

                    floorEncountersSection(ctx: ctx, t: t)
                    recommendedBagSection(ctx: ctx, t: t)
                    wikiIntelSection(ctx: ctx, t: t)
                }
            } else {
                partySection(t: t, liveParty: [])
                Text("Tap Listen to stream live Explorers of Sky HUD, 56×32 dungeon map, and in-game combat log directly from your 3DS — or tap Preview to try the DS screen layout offline.")
                    .font(.caption)
                    .foregroundColor(t.secondaryText)
            }
        }
        .pmdCard()
        .sheet(isPresented: $showingRecruitPicker) {
            LiveLinkRecruitPickerSheet(
                teamName: teamName,
                heroDexID: heroDexID,
                partnerDexID: partnerDexID,
                recruitIDs: recruitBinding
            )
        }
        .sheet(item: $activeWikiTarget) { target in
            LiveWikiModalSheet(initialTarget: target)
        }
        .fullScreenCover(isPresented: $showingExpandedMap) {
            if let display = activeDisplayState {
                let ctx = SkyLiveContext.resolve(dungeonID: display.dungeonID, floor: display.floor)
                let leader = display.liveParty.first(where: { $0.isLeader }) ?? display.liveParty.first
                LandscapeDungeonMapModal(
                    context: ctx,
                    frameCount: display.frame,
                    badge: display.badge,
                    liveMap: display.liveMap,
                    leader: leader,
                    weather: display.weather,
                    windTurns: display.windTurns,
                    xrayEnabled: $xrayEnabled
                )
            }
        }
        .onAppear { localIPv4 = LocalNetworkAddress.wifiIPv4() }
        .onDisappear {
            if !showingExpandedMap {
                receiver.stop()
            }
        }
        .onChange(of: phase) {
            if $0 == .background {
                receiver.stop()
            } else if $0 == .active {
                localIPv4 = LocalNetworkAddress.wifiIPv4()
            }
        }
    }

    @ViewBuilder
    private func headerSection(t: PMDAppTheme) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(receiver.isLiveSignal ? Color.green : (receiver.active ? t.accent : (previewEnabled ? Color.purple : Color.gray.opacity(0.6))))
                .frame(width: 9, height: 9)
            Label("Live Link", systemImage: "wifi")
                .font(.headline)
                .foregroundColor(t.gold)
            Spacer()
            if receiver.displayPacket == nil {
                Button(previewEnabled ? "Hide Preview" : "Preview") {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        previewEnabled.toggle()
                    }
                }
                .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))
                .fixedSize(horizontal: true, vertical: false)
            }
            Button(receiver.active ? "Stop" : "Listen") {
                localIPv4 = LocalNetworkAddress.wifiIPv4()
                if receiver.active { receiver.stop() } else { receiver.start() }
            }
            .buttonStyle(PMDActionButtonStyle(prominent: !receiver.active, compact: true))
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    @ViewBuilder
    private func phoneAddressBar(t: PMDAppTheme) -> some View {
        HStack(spacing: 8) {
            Text(receiver.status)
                .font(.caption.bold())
                .foregroundColor(receiver.isLiveSignal ? .green : t.secondaryText)
            Text("·")
                .foregroundColor(t.secondaryText)
            if let ip = localIPv4 {
                Text("\(ip):49520")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundColor(t.primaryText)
                Spacer()
                Button {
                    UIPasteboard.general.string = ip
                    copiedIP = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        copiedIP = false
                    }
                } label: {
                    Label(copiedIP ? "Copied" : "Copy IP", systemImage: copiedIP ? "checkmark" : "doc.on.doc")
                        .font(.caption2.bold())
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            } else {
                Text("UDP 49520 (Wi-Fi IP unavailable)")
                    .font(.caption)
                    .foregroundColor(t.secondaryText)
                Spacer()
                Button {
                    localIPv4 = LocalNetworkAddress.wifiIPv4()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption2)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(t.background.opacity(0.42), in: RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder
    private func previewControlsBar(t: PMDAppTheme) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Preview Mode", systemImage: "eye.fill")
                    .font(.caption.bold())
                    .foregroundColor(.purple)
                Spacer()
                Menu {
                    ForEach(PMDGameData.dungeons) { d in
                        Button("\(d.name) (1–\(d.maxFloor)F)") {
                            previewDungeonID = d.id
                            previewFloor = min(previewFloor, d.maxFloor)
                        }
                    }
                } label: {
                    Label(PMDGameData.dungeons.first(where: { $0.id == previewDungeonID })?.name ?? "Dungeon", systemImage: "chevron.up.chevron.down")
                        .font(.caption2.bold())
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)

                HStack(spacing: 4) {
                    Button {
                        if previewFloor > 1 { previewFloor -= 1 }
                    } label: {
                        Image(systemName: "minus")
                            .font(.caption2.bold())
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .disabled(previewFloor <= 1)

                    Text("F\(previewFloor)")
                        .font(.caption2.monospacedDigit().bold())
                        .frame(minWidth: 28)

                    Button {
                        if previewFloor < previewMaxFloor { previewFloor += 1 }
                    } label: {
                        Image(systemName: "plus")
                            .font(.caption2.bold())
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .disabled(previewFloor >= previewMaxFloor)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Self.previewPresets, id: \.id) { preset in
                        Button(preset.label) {
                            previewDungeonID = preset.id
                            previewFloor = preset.floor
                        }
                        .font(.caption2.bold())
                        .buttonStyle(.bordered)
                        .tint(previewDungeonID == preset.id ? .purple : t.accent)
                        .controlSize(.mini)
                    }
                }
            }
        }
        .padding(8)
        .background(Color.purple.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.purple.opacity(0.4), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func partySection(t: PMDAppTheme, liveParty: [SkyLivePartyMember]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(teamName, systemImage: "person.3.fill")
                    .font(.caption.bold())
                    .foregroundColor(t.accent)
                    .lineLimit(1)
                Spacer()
                if !liveParty.isEmpty {
                    Text("Live 3DS RAM")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(ExplorersChrome.hpGreen)
                } else {
                    Text("Synced · live HP on connect")
                        .font(.system(size: 10))
                        .foregroundColor(t.secondaryText)
                    Button("+ Recruits") {
                        showingRecruitPicker = true
                    }
                    .font(.caption2.bold())
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

            if !liveParty.isEmpty {
                HStack(spacing: 8) {
                    ForEach(liveParty) { member in
                        let dex = PMDWikiDatabase.pokedex.first { $0.id == member.dexID }
                        let hpRatio = member.maxHP > 0 ? min(max(Double(member.hp) / Double(member.maxHP), 0), 1) : 0
                        let hpColor: Color = member.isFainted ? ExplorersChrome.hpRed : (hpRatio > 0.5 ? ExplorersChrome.hpGreen : (hpRatio > 0.25 ? ExplorersChrome.hpYellow : ExplorersChrome.hpRed))
                        Button {
                            if let dex { activeWikiTarget = .pokemon(dex) }
                        } label: {
                            VStack(spacing: 4) {
                                ZStack(alignment: .topLeading) {
                                    CachedPokemonPortrait(dexID: member.dexID, fallbackSymbol: "pawprint.fill", size: 44)
                                    if member.isLeader {
                                        Text("L")
                                            .font(.system(size: 9, weight: .black))
                                            .foregroundColor(t.inkText)
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 1)
                                            .background(ExplorersChrome.goldAccent, in: Capsule())
                                            .offset(x: -3, y: -3)
                                    }
                                }
                                Text(dex?.name ?? "#\(member.dexID)")
                                    .font(.caption2.bold())
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text("Lv.\(member.level)")
                                    .font(.system(size: 9, weight: .heavy).monospacedDigit())
                                    .foregroundColor(ExplorersChrome.goldAccent)
                                ExplorersHPBar(hp: member.hp, maxHP: member.maxHP, height: 6)
                                Text("\(member.hp)/\(member.maxHP)")
                                    .font(.system(size: 9, weight: .heavy).monospacedDigit())
                                    .foregroundColor(hpColor)
                                    .lineLimit(1)
                                if member.isLeader && member.maxBelly > 0 {
                                    Text("Belly \(member.belly)/\(member.maxBelly)")
                                        .font(.system(size: 8.5, weight: .bold).monospacedDigit())
                                        .foregroundColor(member.belly <= 15 ? .orange : ExplorersChrome.outerBorder)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 5)
                            .explorersWindow(cornerRadius: 8)
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else {
            HStack(spacing: 8) {
                ForEach(Array(partySlots.enumerated()), id: \.element.entry.id) { idx, slot in
                    Button {
                        activeWikiTarget = .pokemon(slot.entry)
                    } label: {
                        VStack(spacing: 4) {
                            ZStack(alignment: .topLeading) {
                                CachedPokemonPortrait(dexID: slot.entry.id, fallbackSymbol: "pawprint.fill", size: 46)
                                Text(slot.role)
                                    .font(.system(size: 9, weight: .black))
                                    .foregroundColor(t.inkText)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(idx == 0 ? t.gold : (idx == 1 ? t.accent : Color.white.opacity(0.85)), in: Capsule())
                                    .offset(x: -3, y: -3)
                            }
                            Text(slot.entry.name)
                                .font(.caption2.bold())
                                .foregroundColor(t.primaryText)
                                .lineLimit(1)
                            Text(slot.entry.types.first ?? "")
                                .font(.system(size: 9))
                                .foregroundColor(t.secondaryText)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 4)
                        .background(t.background.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(idx == 0 ? t.gold.opacity(0.65) : t.cardBorder.opacity(0.35), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            }
        }
    }

    @ViewBuilder
    private func floorProgressBar(ctx: SkyLiveContext, maxFloor: Int, t: PMDAppTheme) -> some View {
        let clamped = min(max(ctx.floor, 1), maxFloor)
        let ratio = Double(clamped) / Double(maxFloor)
        let isFinalFloor = ctx.floor >= maxFloor
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Floor Progress: \(ctx.floorLabel) of \(ctx.maxFloorLabel ?? "\(maxFloor)F")")
                    .font(.caption2.bold())
                    .foregroundColor(t.primaryText)
                Spacer()
                if isFinalFloor, let boss = ctx.wikiDungeon?.boss, !boss.isEmpty, boss != "None" {
                    Label("Boss ahead: \(boss)", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption2.bold())
                        .foregroundColor(.orange)
                }
            }
            ProgressView(value: ratio)
                .tint(isFinalFloor ? .orange : t.accent)
        }
    }

    @ViewBuilder
    private func tacticalRadarSection(tactical: FloorTacticalSummary, t: PMDAppTheme) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label("Floor Type Matchups (Gen 4)", systemImage: "bolt.shield.fill")
                .font(.caption.bold())
                .foregroundColor(t.gold)
            if let best = tactical.bestLeadText {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                    Text(best)
                        .font(.caption2)
                        .foregroundColor(t.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let threat = tactical.threatText {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text(threat)
                        .font(.caption2)
                        .foregroundColor(t.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(t.background.opacity(0.42), in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(t.cardBorder.opacity(0.35), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func floorEncountersSection(ctx: SkyLiveContext, t: PMDAppTheme) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("Wild Pokémon on \(ctx.floorLabel)", systemImage: "leaf.fill")
                    .font(.caption.bold())
                    .foregroundColor(t.accent)
                Spacer()
                Text("\(ctx.encounters.count) species · tap for Wiki")
                    .font(.caption2)
                    .foregroundColor(t.secondaryText)
            }

            if ctx.encounters.isEmpty {
                Text("No floor-specific encounter list found for \(ctx.name) \(ctx.floorLabel).")
                    .font(.caption2)
                    .foregroundColor(t.secondaryText)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ctx.encounters) { enc in
                            Button {
                                if let dex = enc.dexEntry {
                                    activeWikiTarget = .pokemon(dex)
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        if let dex = enc.dexEntry {
                                            CachedPokemonPortrait(dexID: dex.id, fallbackSymbol: "pawprint.fill", size: 36)
                                        } else {
                                            Image(systemName: "questionmark.square.dashed")
                                                .frame(width: 36, height: 36)
                                                .foregroundColor(t.gold)
                                        }
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(enc.displayName)
                                                .font(.caption.bold())
                                                .foregroundColor(t.primaryText)
                                                .lineLimit(1)
                                            if let dex = enc.dexEntry {
                                                Text(dex.types.joined(separator: "/"))
                                                    .font(.system(size: 10))
                                                    .foregroundColor(t.accent)
                                                    .lineLimit(1)
                                            }
                                        }
                                    }
                                    HStack(spacing: 4) {
                                        Text(enc.floorSpan)
                                            .font(.system(size: 9, weight: .medium))
                                            .foregroundColor(t.secondaryText)
                                            .lineLimit(1)
                                        Spacer(minLength: 2)
                                        if let dex = enc.dexEntry {
                                            if PMDWikiDatabase.secretSlabIDs.contains(dex.id) {
                                                Text("Slab")
                                                    .font(.system(size: 9, weight: .bold))
                                                    .padding(.horizontal, 4)
                                                    .padding(.vertical, 1)
                                                    .background(t.gold.opacity(0.25), in: Capsule())
                                                    .foregroundColor(t.gold)
                                            } else {
                                                Text(String(format: "%.1f%%", dex.baseRecruitRate))
                                                    .font(.system(size: 9, weight: .semibold).monospacedDigit())
                                                    .foregroundColor(t.gold)
                                            }
                                        }
                                    }
                                }
                                .frame(width: 140, alignment: .leading)
                                .padding(8)
                                .background(t.background.opacity(0.48), in: RoundedRectangle(cornerRadius: 8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(t.cardBorder.opacity(0.35), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func recommendedBagSection(ctx: SkyLiveContext, t: PMDAppTheme) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("Recommended Bag Prep", systemImage: "bag.fill")
                    .font(.caption.bold())
                    .foregroundColor(t.gold)
                Spacer()
                Text(itemLibrary.entries.isEmpty ? "Tap item for Wiki" : "Offline sprites · tap for Wiki")
                    .font(.caption2)
                    .foregroundColor(t.secondaryText)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ctx.recommendedItems) { rec in
                        Button {
                            if let entry = resolveItemArticle(named: rec.name) {
                                activeWikiTarget = .item(entry)
                            }
                        } label: {
                            HStack(spacing: 6) {
                                CachedItemSpriteView(spriteKey: rec.spriteKey, tintColor: t.gold, size: 32)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(rec.name)
                                        .font(.caption2.bold())
                                        .foregroundColor(t.primaryText)
                                        .lineLimit(1)
                                    Text(rec.reason)
                                        .font(.system(size: 9))
                                        .foregroundColor(t.secondaryText)
                                        .lineLimit(1)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(t.background.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(t.gold.opacity(0.35), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func resolveItemArticle(named name: String) -> WikiItemEntry? {
        if let imported = itemLibrary.entries.first(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) {
            return imported
        }
        return PMDWikiDatabase.items.first(where: {
            $0.name.caseInsensitiveCompare(name) == .orderedSame ||
            $0.name.localizedCaseInsensitiveContains(name)
        })
    }

    @ViewBuilder
    private func wikiIntelSection(ctx: SkyLiveContext, t: PMDAppTheme) -> some View {
        if let wiki = ctx.wikiDungeon {
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    activeWikiTarget = .dungeon(wiki)
                } label: {
                    HStack {
                        Label("Wiki Intel · \(wiki.arc)", systemImage: "book.closed.fill")
                            .font(.caption.bold())
                            .foregroundColor(t.gold)
                        Spacer()
                        Text("Open guide")
                            .font(.caption2.bold())
                            .foregroundColor(t.accent)
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundColor(t.accent)
                    }
                }
                .buttonStyle(.plain)

                if !wiki.boss.isEmpty && wiki.boss != "None" {
                    Button {
                        if let bossGuide = ctx.wikiBoss {
                            activeWikiTarget = .boss(bossGuide)
                        } else {
                            activeWikiTarget = .dungeon(wiki)
                        }
                    } label: {
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "flame.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Boss: \(wiki.boss)\(ctx.wikiBoss.map { " (\($0.hp) · \($0.types))" } ?? "")")
                                    .font(.caption.bold())
                                    .foregroundColor(t.primaryText)
                                if let bossGuide = ctx.wikiBoss {
                                    Text(bossGuide.strategy)
                                        .font(.caption2)
                                        .foregroundColor(t.secondaryText)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            Spacer(minLength: 4)
                            if ctx.wikiBoss != nil {
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }

                if !wiki.rules.isEmpty {
                    Text("Rules: \(wiki.rules)")
                        .font(.caption2)
                        .foregroundColor(t.primaryText)
                }

                if !wiki.keyLoot.isEmpty {
                    Text("Key Loot: \(wiki.keyLoot)")
                        .font(.caption2)
                        .foregroundColor(t.accent)
                }

                if !wiki.tips.isEmpty {
                    Text("Tip: \(wiki.tips)")
                        .font(.caption2)
                        .foregroundColor(t.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                } else if !wiki.overview.isEmpty {
                    Text(wiki.overview)
                        .font(.caption2)
                        .foregroundColor(t.secondaryText)
                        .lineLimit(3)
                }
                if let info = PMDGameData.dungeons.first(where: { $0.id == ctx.dungeonID }) {
                    Button {
                        PMDRouter.shared.openWonderMail(
                            dungeonID: info.id,
                            floor: min(max(ctx.floor, 1), max(info.maxFloor, 1))
                        )
                    } label: {
                        Label("Generate Wonder Mail S for \(info.name) \(ctx.floorLabel)", systemImage: "envelope.badge.fill")
                    }
                    .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(t.background.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(t.gold.opacity(0.35), lineWidth: 1)
            )
        }
    }
}
