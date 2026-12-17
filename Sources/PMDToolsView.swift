import SwiftUI

enum CompanionToolMode: String, CaseIterable, Identifiable, Hashable {
    case recruitCalc  = "Recruit Rate"
    case gummiCalc    = "Gummi & IQ"
    case mailDecoder  = "Mail Decoder"
    case floorTracker = "Prep & Floor"
    case quiz         = "Starter Quiz"
    case ranks        = "Explorer Ranks"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .recruitCalc:  return "Exact Lv, Mask & Fast Friend odds"
        case .gummiCalc:    return "Type IQ & Spinda’s Café boosts"
        case .mailDecoder:  return "Decrypt & scan 34-char codes"
        case .floorTracker: return "Manual counter & bag checklist"
        case .quiz:         return "Explorers of Sky starter test"
        case .ranks:        return "Bag slots & rank milestones"
        }
    }

    var icon: String {
        switch self {
        case .recruitCalc:  return "person.badge.plus"
        case .gummiCalc:    return "cup.and.saucer.fill"
        case .mailDecoder:  return "lock.open.fill"
        case .floorTracker: return "checklist"
        case .quiz:         return "sparkles.rectangle.stack.fill"
        case .ranks:        return "rosette"
        }
    }

    var tint: Color {
        switch self {
        case .recruitCalc:  return .green
        case .gummiCalc:    return .orange
        case .mailDecoder:  return .cyan
        case .floorTracker: return Color(red: 1.0, green: 0.84, blue: 0.35)
        case .quiz:         return .purple
        case .ranks:        return .yellow
        }
    }
}

struct PMDToolsView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    let onSaveCode: (String, String) -> Void

    @State private var navPath: [CompanionToolMode] = []

    var body: some View {
        let t = themeMgr.current
        NavigationStack(path: $navPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 10) {
                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.title2)
                                .foregroundColor(t.gold)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Explorer’s Toolkit")
                                    .font(.title3.bold())
                                    .foregroundColor(t.gold)
                                Text("Calculators, code decoder, quiz & expedition helpers")
                                    .font(.caption)
                                    .foregroundColor(t.secondaryText)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pmdCard()

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(CompanionToolMode.allCases) { tool in
                            Button {
                                navPath.append(tool)
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(tool.tint.opacity(0.2))
                                                .frame(width: 40, height: 40)
                                            Image(systemName: tool.icon)
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(tool.tint)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption.bold())
                                            .foregroundColor(t.secondaryText)
                                    }
                                    Text(tool.rawValue)
                                        .font(.subheadline.bold())
                                        .foregroundColor(t.primaryText)
                                        .lineLimit(1)
                                    Text(tool.subtitle)
                                        .font(.caption2)
                                        .foregroundColor(t.secondaryText)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }
                                .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
                                .pmdCard()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .background(PMDAtmosphericBackground())
            .navigationBarHidden(true)
            .navigationDestination(for: CompanionToolMode.self) { tool in
                toolDetailScreen(tool)
            }
        }
    }

    @ViewBuilder
    private func toolDetailScreen(_ tool: CompanionToolMode) -> some View {
        ScrollView {
            VStack(spacing: 14) {
                switch tool {
                case .recruitCalc:
                    RecruitRateCalculatorCard()
                case .gummiCalc:
                    GummiIQCalculatorCard()
                case .mailDecoder:
                    WonderMailDecoderCard(onSaveCode: onSaveCode)
                case .floorTracker:
                    DungeonChecklistTrackerCard()
                case .quiz:
                    FullPersonalityQuizView()
                case .ranks:
                    ExplorerRanksStandaloneCard()
                }
            }
            .padding()
            .padding(.bottom, 20)
        }
        .background(PMDAtmosphericBackground())
        .navigationTitle(tool.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ExplorerRanksStandaloneCard: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 10) {
            Label("Explorer Ranks & Bag Progression", systemImage: "rosette")
                .font(.headline)
                .foregroundColor(t.gold)
            ForEach(PMDWikiEncyclopedia.explorerRanks) { rank in
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(rank.name)
                            .font(.subheadline.bold())
                            .foregroundColor(t.primaryText)
                        Text(rank.bonus)
                            .font(.caption)
                            .foregroundColor(t.secondaryText)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(rank.points) pts")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(t.gold)
                        Text("Bag: \(rank.bagSize)")
                            .font(.caption2.bold())
                            .foregroundColor(t.accent)
                    }
                }
                .padding(10)
                .background(t.panelSurface.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .pmdCard()
    }
}

// 1. Recruit Rate Calculator
struct RecruitRateCalculatorCard: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var selectedTarget: BundledPokemonEntry = PMDWikiDatabase.pokedex.first(where: { $0.id == 352 }) ?? PMDWikiDatabase.pokedex[0]
    @State private var searchQuery: String = ""
    @State private var leaderLevel: Double = 50
    @State private var hasGoldenMask: Bool = false
    @State private var hasFriendBow: Bool = false
    @State private var hasSevenTreasure: Bool = false
    @State private var hasFastFriend: Bool = false

    private var levelBonus: Double {
        let lv = Int(leaderLevel)
        if lv >= 90 { return 24.0 }
        if lv >= 80 { return 17.5 }
        if lv >= 70 { return 15.0 }
        if lv >= 60 { return 12.5 }
        if lv >= 50 { return 10.0 }
        if lv >= 40 { return 7.5 }
        if lv >= 30 { return 5.0 }
        return 0.0
    }

    private var totalRecruitChance: Double {
        var total = selectedTarget.baseRecruitRate + levelBonus
        if hasGoldenMask { total += 24.0 }
        else if hasFriendBow { total += 10.0 }
        if hasSevenTreasure { total += 15.0 }
        if hasFastFriend { total += 1.0 }
        return total
    }

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 12) {
            Text("Recruit Rate Calculator")
                .font(.headline)
                .foregroundColor(t.gold)

            HStack(spacing: 12) {
                CachedPokemonPortrait(dexID: selectedTarget.id, fallbackSymbol: "sparkles", size: 56)
                VStack(alignment: .leading, spacing: 3) {
                    Text(selectedTarget.name)
                        .font(.headline)
                    Text("Base Rate: \(String(format: "%.1f%%", selectedTarget.baseRecruitRate))")
                        .font(.caption.bold())
                        .foregroundColor(t.accent)
                    Text(selectedTarget.recruitNote)
                        .font(.caption2)
                        .foregroundColor(t.secondaryText)
                }
            }

            TextField("Filter target Pokémon (e.g. Kecleon, Mew, Riolu)...", text: $searchQuery)
                .padding(8)
                .background(t.background)
                .cornerRadius(8)

            if !searchQuery.isEmpty {
                let matches = PMDWikiDatabase.pokedex.filter { $0.name.localizedCaseInsensitiveContains(searchQuery) }.prefix(5)
                ForEach(Array(matches)) { m in
                    Button {
                        selectedTarget = m
                        searchQuery = ""
                    } label: {
                        HStack {
                            Text(String(format: "#%03d %@", m.id, m.name))
                            Spacer()
                            Text(String(format: "%.1f%%", m.baseRecruitRate))
                                .foregroundColor(t.gold)
                        }
                        .font(.caption.bold())
                        .padding(6)
                        .background(t.background.opacity(0.6))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Leader Level: Lv. \(Int(leaderLevel)) (+\(String(format: "%.1f%%", levelBonus)))")
                    .font(.caption.bold())
                Slider(value: $leaderLevel, in: 1...100, step: 1)
                    .tint(t.accent)
            }

            Toggle("Golden Mask / Amber Tear (+24.0%)", isOn: $hasGoldenMask)
                .font(.caption.bold())
            Toggle("Friend Bow (+10.0% if no Mask)", isOn: $hasFriendBow)
                .font(.caption.bold())
                .disabled(hasGoldenMask)
            Toggle("Matching 7-Treasure Instrument (+15.0%)", isOn: $hasSevenTreasure)
                .font(.caption.bold())
            Toggle("Fast Friend IQ Skill (+1.0%)", isOn: $hasFastFriend)
                .font(.caption.bold())

            HStack {
                Text("Final Recruit Odds:")
                    .font(.subheadline.bold())
                Spacer()
                Text(totalRecruitChance <= 0 ? "0.0% (Impossible)" : String(format: "%.1f%%", min(totalRecruitChance, 99.9)))
                    .font(.title3.bold())
                    .foregroundColor(totalRecruitChance <= 0 ? .red : .green)
            }
            .padding(10)
            .background(t.background)
            .cornerRadius(10)
        }
        .pmdCard()
    }
}

// 2. Gummi & IQ Calculator
struct GummiIQCalculatorCard: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var targetType: String = "Electric"
    @State private var selectedGummi: String = "Yellow Gummi (Electric)"

    private let types = ["Normal", "Fire", "Water", "Electric", "Grass", "Ice", "Fighting", "Poison", "Ground", "Flying", "Psychic", "Bug", "Rock", "Ghost", "Dragon", "Dark", "Steel"]

    private let gummis: [(String, String)] = [
        ("Wonder Gummi (Any)", "Any"),
        ("White Gummi (Normal)", "Normal"), ("Red Gummi (Fire)", "Fire"),
        ("Blue Gummi (Water)", "Water"), ("Yellow Gummi (Electric)", "Electric"),
        ("Grass Gummi (Grass)", "Grass"), ("Clear Gummi (Ice)", "Ice"),
        ("Orange Gummi (Fighting)", "Fighting"), ("Pink Gummi (Poison)", "Poison"),
        ("Brown Gummi (Ground)", "Ground"), ("Sky Gummi (Flying)", "Flying"),
        ("Gold Gummi (Psychic)", "Psychic"), ("Green Gummi (Bug)", "Bug"),
        ("Gray Gummi (Rock)", "Rock"), ("Purple Gummi (Ghost)", "Ghost"),
        ("Royal Gummi (Dragon)", "Dragon"), ("Black Gummi (Dark)", "Dark"),
        ("Silver Gummi (Steel)", "Steel")
    ]

    private var iqGain: Int {
        guard let gType = gummis.first(where: { $0.0 == selectedGummi })?.1 else { return 3 }
        if gType == "Any" { return 15 }
        if gType == targetType { return 7 }
        let superEffective: [String: [String]] = [
            "Fire": ["Grass", "Ice", "Bug", "Steel"],
            "Water": ["Fire", "Ground", "Rock"],
            "Electric": ["Water", "Flying"],
            "Grass": ["Water", "Ground", "Rock"],
            "Ice": ["Grass", "Ground", "Flying", "Dragon"],
            "Fighting": ["Normal", "Ice", "Rock", "Dark", "Steel"],
            "Ground": ["Fire", "Electric", "Poison", "Rock", "Steel"],
            "Flying": ["Grass", "Fighting", "Bug"],
            "Psychic": ["Fighting", "Poison"],
            "Dragon": ["Dragon"],
            "Dark": ["Psychic", "Ghost"]
        ]
        if superEffective[gType]?.contains(targetType) == true { return 4 }
        return 3
    }

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 12) {
            Text("Gummi & Spinda's Café IQ Calculator")
                .font(.headline)
                .foregroundColor(t.gold)

            Picker("Pokémon Primary Type", selection: $targetType) {
                ForEach(types, id: \.self) { Text($0).tag($0) }
            }

            Picker("Gummi Fed", selection: $selectedGummi) {
                ForEach(gummis, id: \.0) { Text($0.0).tag($0.0) }
            }

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Direct Bag Feed")
                        .font(.caption2.bold())
                        .foregroundColor(t.secondaryText)
                    Text("+\(iqGain) IQ Points")
                        .font(.title3.bold())
                        .foregroundColor(t.accent)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text("Spinda's Café Drink")
                        .font(.caption2.bold())
                        .foregroundColor(t.secondaryText)
                    Text("+\(iqGain + 2) to +\(iqGain + 5) IQ + Stats")
                        .font(.subheadline.bold())
                        .foregroundColor(t.gold)
                }
            }
            .padding(10)
            .background(t.background)
            .cornerRadius(10)
        }
        .pmdCard()
    }
}

// 3. Wonder Mail S Code Decoder
struct WonderMailDecoderCard: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    let onSaveCode: (String, String) -> Void

    @State private var rawInput: String = ""
    @State private var showScanner: Bool = false
    @State private var decodedResult: DecodedWonderMail?
    @State private var decodeError: String?
    @State private var savedBanner: Bool = false

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Wonder Mail S Decoder")
                    .font(.headline)
                    .foregroundColor(t.gold)
                Spacer()
                Button {
                    if let clip = UIPasteboard.general.string {
                        rawInput = PMDCrypto.sanitizeScannedPassword(clip, expectedLength: 34)
                        runDecode()
                    }
                } label: {
                    Label("Paste", systemImage: "doc.on.clipboard")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))
                .fixedSize(horizontal: true, vertical: false)

                Button {
                    showScanner = true
                } label: {
                    Label("Scan", systemImage: "camera.viewfinder")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))
                .fixedSize(horizontal: true, vertical: false)
            }

            TextField("Paste or type 34-character Wonder Mail S...", text: $rawInput)
                .font(.system(.caption, design: .monospaced).bold())
                .padding(10)
                .background(t.background)
                .cornerRadius(8)

            Button {
                runDecode()
            } label: {
                Label("Decrypt & Inspect Code", systemImage: "lock.open.fill")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))

            if let err = decodeError {
                Text(err)
                    .font(.caption.bold())
                    .foregroundColor(.red)
            }

            if let res = decodedResult {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(res.checksumValid ? "Valid CRC-32 Checksum" : "Warning: Checksum Mismatch")
                            .font(.caption.bold())
                            .foregroundColor(res.checksumValid ? .green : .orange)
                        Spacer()
                        Text(res.region)
                            .font(.caption2.bold())
                            .foregroundColor(t.secondaryText)
                    }
                    Text("Dungeon: \(res.dungeonName) (B\(res.floor)F)")
                        .font(.subheadline.bold())
                    Text("Mission: \(res.missionType)")
                        .font(.caption)
                    Text("Client: \(res.clientName)  •  Target: \(res.targetName)")
                        .font(.caption)
                    Text("Reward: \(res.rewardItemName) (\(res.rewardType))")
                        .font(.caption.bold())
                        .foregroundColor(t.gold)

                    Button {
                        let formatted = PMDCrypto.formatGroups(PMDCrypto.sanitizeScannedPassword(rawInput, expectedLength: 34), groupSize: 5, perLine: 3)
                        onSaveCode("\(res.rewardItemName) • \(res.dungeonName) B\(res.floor)F", formatted)
                        savedBanner = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { savedBanner = false }
                    } label: {
                        Label(savedBanner ? "Saved to History!" : "Save Decoded Mail", systemImage: "bookmark.fill")
                    }
                    .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))
                }
                .padding(10)
                .background(t.background)
                .cornerRadius(10)
            }
        }
        .pmdCard()
        .sheet(isPresented: $showScanner) {
            CameraOCRView(expectedLength: 34) { scanned in
                rawInput = scanned
                runDecode()
            }
        }
    }

    private func runDecode() {
        decodeError = nil
        switch PMDCrypto.decodeWonderMailS(rawInput) {
        case .success(let info):
            decodedResult = info
        case .failure(let err):
            decodedResult = nil
            decodeError = err.localizedDescription
        }
    }
}

// 4. Dungeon Expedition Checklist & Floor Counter
struct DungeonChecklistTrackerCard: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @AppStorage("pmdCurrentFloor") private var currentFloor: Int = 1
    @State private var checkedItems: Set<String> = ["Reviver Seeds (x3+)", "Escape Orb"]

    private let essentials = [
        "Reviver Seeds (x3+)",
        "Escape Orb",
        "Big / Huge Apples (x2)",
        "Max Elixirs (x3)",
        "Oran & Pecha Berries",
        "Sleep / X-Eye / Vile Seeds (Bosses)",
        "Secret Slab / Mystery Part (Legends)"
    ]

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 8) {
                Text("LIVE DUNGEON FLOOR COUNTER")
                    .font(.caption2.bold())
                    .foregroundColor(t.gold)
                HStack(spacing: 24) {
                    Button {
                        if currentFloor > 1 { currentFloor -= 1 }
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.title)
                            .foregroundColor(t.accent)
                    }
                    Text("B\(currentFloor)F")
                        .font(.system(size: 38, weight: .heavy, design: .monospaced))
                        .foregroundColor(t.primaryText)
                    Button {
                        if currentFloor < 99 { currentFloor += 1 }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title)
                            .foregroundColor(t.accent)
                    }
                }
                Button("Reset to B1F") { currentFloor = 1 }
                    .font(.caption2.bold())
                    .foregroundColor(t.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .pmdCard()

            VStack(alignment: .leading, spacing: 8) {
                Text("Pre-Dungeon Treasure Bag Checklist")
                    .font(.headline)
                    .foregroundColor(t.gold)
                ForEach(essentials, id: \.self) { item in
                    Button {
                        if checkedItems.contains(item) { checkedItems.remove(item) }
                        else { checkedItems.insert(item) }
                    } label: {
                        HStack {
                            Image(systemName: checkedItems.contains(item) ? "checkmark.square.fill" : "square")
                                .foregroundColor(checkedItems.contains(item) ? .green : t.secondaryText)
                            Text(item)
                                .font(.subheadline)
                                .strikethrough(checkedItems.contains(item))
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .pmdCard()
        }
    }
}
