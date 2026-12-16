import SwiftUI

enum MainTab: Int, CaseIterable, Identifiable {
    case rescue = 0
    case wonderMail = 1
    case wiki = 2
    case tools = 3
    case saved = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .rescue:     return "SOS Rescue"
        case .wonderMail: return "Wonder Mail"
        case .wiki:       return "Sky Wiki"
        case .tools:      return "Tools"
        case .saved:      return "Saved"
        }
    }

    var icon: String {
        switch self {
        case .rescue:     return "cross.case.fill"
        case .wonderMail: return "envelope.badge.fill"
        case .wiki:       return "book.closed.fill"
        case .tools:      return "wrench.and.screwdriver.fill"
        case .saved:      return "bookmark.fill"
        }
    }
}

struct ContentView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared

    @AppStorage("selectedRegion") private var selectedRegionRaw: String = GameRegion.europe.rawValue
    @AppStorage("savedCodesJSON") private var savedCodesJSON: String = "[]"
    @AppStorage("teamHeroDexID") private var heroDexID: Int = 25
    @AppStorage("teamPartnerDexID") private var partnerDexID: Int = 447
    @AppStorage("teamName") private var teamName: String = "Team Poképals"

    @State private var activeTab: MainTab = .rescue
    @State private var showTeamCustomizer: Bool = false

    private var selectedRegion: Binding<GameRegion> {
        Binding(
            get: { GameRegion(rawValue: selectedRegionRaw) ?? .europe },
            set: { selectedRegionRaw = $0.rawValue }
        )
    }

    var savedEntries: [SavedCodeEntry] {
        guard let data = savedCodesJSON.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([SavedCodeEntry].self, from: data) else {
            return []
        }
        return decoded
    }

    func addSavedEntry(title: String, category: String, region: GameRegion, code: String) {
        var list = savedEntries
        let entry = SavedCodeEntry(
            id: UUID(),
            title: title,
            category: category,
            region: region.rawValue,
            code: code,
            dateCreated: Date(),
            isFavorite: false
        )
        list.insert(entry, at: 0)
        if let data = try? JSONEncoder().encode(list),
           let str = String(data: data, encoding: .utf8) {
            savedCodesJSON = str
        }
    }

    func updateSavedEntries(_ list: [SavedCodeEntry]) {
        if let data = try? JSONEncoder().encode(list),
           let str = String(data: data, encoding: .utf8) {
            savedCodesJSON = str
        }
    }

    var body: some View {
        let t = themeMgr.current
        ZStack {
            PMDAtmosphericBackground()

            NavigationStack {
                VStack(spacing: 0) {
                    // Custom Explorer Team Badge Header
                    HStack(spacing: 10) {
                        Button {
                            showTeamCustomizer = true
                        } label: {
                            HStack(spacing: 6) {
                                CachedPokemonPortrait(dexID: heroDexID, fallbackSymbol: "star.fill", size: 36)
                                CachedPokemonPortrait(dexID: partnerDexID, fallbackSymbol: "heart.fill", size: 36)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(teamName)
                                        .font(.caption.bold())
                                        .foregroundColor(t.gold)
                                        .lineLimit(1)
                                    Text("Tap to customize team")
                                        .font(.system(size: 10))
                                        .foregroundColor(t.secondaryText)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Picker("Region", selection: selectedRegion) {
                            ForEach(GameRegion.allCases) { r in
                                Text(r.rawValue).tag(r)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(t.innerBezel.opacity(0.65))
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(t.gold.opacity(0.6), lineWidth: 1))
                        .tint(t.gold)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(t.cardBackground)
                    .overlay(Rectangle().frame(height: 1.5).foregroundColor(t.gold.opacity(0.65)), alignment: .bottom)

                    // Active Screen Content
                    Group {
                        switch activeTab {
                        case .rescue:
                            RescueConverterView(
                                region: selectedRegion.wrappedValue,
                                onSaveCode: { title, code in
                                    addSavedEntry(title: title, category: "A-OK Rescue", region: selectedRegion.wrappedValue, code: code)
                                }
                            )
                        case .wonderMail:
                            WonderMailGeneratorView(
                                region: selectedRegion.wrappedValue,
                                onSaveCode: { title, code in
                                    addSavedEntry(title: title, category: "Wonder Mail S", region: selectedRegion.wrappedValue, code: code)
                                }
                            )
                        case .wiki:
                            PMDWikiView()
                        case .tools:
                            PMDToolsView(
                                onSaveCode: { title, code in
                                    addSavedEntry(title: title, category: "Wonder Mail S", region: selectedRegion.wrappedValue, code: code)
                                }
                            )
                        case .saved:
                            SavedHistoryView(
                                entries: savedEntries,
                                onUpdate: updateSavedEntries
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // Custom DS-Style Bottom Navigation Bar
                    HStack(spacing: 4) {
                        ForEach(MainTab.allCases) { tab in
                            let isSelected = activeTab == tab
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.easeInOut(duration: 0.16)) {
                                    activeTab = tab
                                }
                            } label: {
                                VStack(spacing: 3) {
                                    ZStack(alignment: .topTrailing) {
                                        Image(systemName: tab.icon)
                                            .font(.system(size: 16, weight: .bold))
                                        if tab == .saved && !savedEntries.isEmpty {
                                            Text("\(savedEntries.count)")
                                                .font(.system(size: 8, weight: .heavy))
                                                .padding(.horizontal, 4)
                                                .background(t.gold)
                                                .foregroundColor(.black)
                                                .clipShape(Capsule())
                                                .offset(x: 8, y: -4)
                                        }
                                    }
                                    Text(tab.title)
                                        .font(.system(size: 10, weight: isSelected ? .heavy : .semibold))
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(isSelected ? t.accent.opacity(0.22) : Color.clear)
                                .foregroundColor(isSelected ? t.gold : t.secondaryText)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(isSelected ? t.gold.opacity(0.75) : Color.clear, lineWidth: 1.2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 6)
                    .padding(.bottom, 6)
                    .background(t.cardBackground)
                    .overlay(Rectangle().frame(height: 1.5).foregroundColor(t.gold.opacity(0.65)), alignment: .top)
                }
                .background(PMDAtmosphericBackground())
                .navigationTitle("Explorers of Sky")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            ForEach(PMDAppTheme.allCases) { themeOption in
                                Button {
                                    themeMgr.current = themeOption
                                } label: {
                                    Label(themeOption.rawValue, systemImage: themeMgr.current == themeOption ? "checkmark" : themeOption.icon)
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "paintpalette.fill")
                                Text("Theme")
                                    .font(.caption.bold())
                            }
                            .foregroundColor(t.gold)
                        }
                    }

                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showTeamCustomizer = true
                        } label: {
                            Image(systemName: "person.2.badge.gearshape.fill")
                                .foregroundColor(t.accent)
                        }
                    }
                }
                .sheet(isPresented: $showTeamCustomizer) {
                    TeamBadgeCustomizerSheet(teamName: $teamName, heroDexID: $heroDexID, partnerDexID: $partnerDexID)
                }
            }
            .preferredColorScheme(t.isLight ? .light : .dark)

            if syncMgr.isSyncing {
                FirstLaunchSyncOverlay()
                    .transition(.opacity)
            }
        }
        .task {
            await syncMgr.startInitialSyncIfNeeded(force: false)
        }
    }
}

struct TeamBadgeCustomizerSheet: View {
    @Binding var teamName: String
    @Binding var heroDexID: Int
    @Binding var partnerDexID: Int
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 10) {
                        Text("EXPLORER TEAM BADGE")
                            .font(.caption.bold())
                            .foregroundColor(t.gold)
                        HStack(spacing: 16) {
                            CachedPokemonPortrait(dexID: heroDexID, emotion: "Happy", fallbackSymbol: "star.fill", size: 72)
                            CachedPokemonPortrait(dexID: partnerDexID, emotion: "Happy", fallbackSymbol: "heart.fill", size: 72)
                        }
                        TextField("Team Name", text: $teamName)
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .padding(10)
                            .background(t.background)
                            .cornerRadius(10)
                    }
                    .pmdCard()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Select Hero Portrait")
                            .font(.headline)
                            .foregroundColor(t.accent)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 8) {
                            ForEach(PMDWikiDatabase.starters) { s in
                                Button {
                                    heroDexID = s.id
                                } label: {
                                    CachedPokemonPortrait(dexID: s.id, fallbackSymbol: "pawprint.fill", size: 52)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(heroDexID == s.id ? Color.green : Color.clear, lineWidth: 2.5))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .pmdCard()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Select Partner Portrait")
                            .font(.headline)
                            .foregroundColor(t.accent)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 8) {
                            ForEach(PMDWikiDatabase.starters) { s in
                                Button {
                                    partnerDexID = s.id
                                } label: {
                                    CachedPokemonPortrait(dexID: s.id, fallbackSymbol: "pawprint.fill", size: 52)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(partnerDexID == s.id ? Color.green : Color.clear, lineWidth: 2.5))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .pmdCard()
                }
                .padding()
            }
            .background(PMDAtmosphericBackground())
            .navigationTitle("Customize Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Tab 1: SOS -> A-OK Mail Converter
struct RescueConverterView: View {
    @Environment(\.colorScheme) private var scheme
    let region: GameRegion
    let onSaveCode: (String, String) -> Void

    @State private var sosRawChars: String = ""
    @State private var showCustomKeypad: Bool = true
    @State private var selectedHelperItem: NamedID = PMDGameData.items[0]
    @State private var aokOutput: String = ""
    @State private var errorMessage: String?
    @State private var showScanner: Bool = false
    @State private var show3DSHelper: Bool = false
    @State private var copiedBanner: Bool = false
    @State private var savedBanner: Bool = false

    private var formattedInputPreview: String {
        let display = PMDCrypto.toDisplaySymbols(sosRawChars)
        return display.isEmpty ? "Tap keypad below or Scan 3DS..." : PMDCrypto.formatGroups(display, groupSize: 6, perLine: 3)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                sosInputCard
                revivalOptionsCard
                if let err = errorMessage {
                    Text(err)
                        .font(.caption.bold())
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .pmdCard()
                }
                if !aokOutput.isEmpty {
                    aokResultCard
                }
            }
            .padding()
        }
        .sheet(isPresented: $showScanner) {
            CameraOCRView(expectedLength: 54) { scanned in
                sosRawChars = PMDCrypto.sanitizeScannedPassword(scanned, expectedLength: 54)
            }
        }
        .sheet(isPresented: $show3DSHelper) {
            StepByStep3DSEntryView(title: "3DS A-OK Entry", formattedCode: aokOutput, groupSize: 6)
        }
    }

    private var sosInputCard: some View {
        VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("1. SOS Mail (\(sosRawChars.count)/54)")
                            .font(.headline)
                            .foregroundColor(PMDTheme.accent(scheme))
                        Spacer()
                        Button {
                            if let clip = UIPasteboard.general.string {
                                sosRawChars = PMDCrypto.sanitizeScannedPassword(clip, expectedLength: 54)
                            }
                        } label: {
                            Label("Paste", systemImage: "doc.on.clipboard")
                                .font(.caption.bold())
                        }
                        .buttonStyle(.bordered)

                        Button {
                            showScanner = true
                        } label: {
                            Label("Scan 3DS", systemImage: "camera.viewfinder")
                                .font(.caption.bold())
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Text(formattedInputPreview)
                        .font(.system(.body, design: .monospaced).bold())
                        .foregroundColor(sosRawChars.isEmpty ? .secondary : PMDTheme.current.primaryText)
                        .frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
                        .padding(10)
                        .background(PMDTheme.background(scheme))
                        .cornerRadius(10)

                    Toggle("Show 32-Key PMD Keypad", isOn: $showCustomKeypad)
                        .font(.caption.bold())

                    if showCustomKeypad {
                        PMDCustomKeypad(
                            onKey: { ch in
                                if sosRawChars.count < 54 {
                                    let internalCh: Character = (ch == "♂") ? "#" : ((ch == "♀") ? "%" : ch)
                                    sosRawChars.append(internalCh)
                                }
                            },
                            onBackspace: {
                                if !sosRawChars.isEmpty { sosRawChars.removeLast() }
                            },
                            onClear: {
                                sosRawChars = ""
                                aokOutput = ""
                                errorMessage = nil
                            }
                        )
                    }
        }
        .pmdCard()
    }

    private var revivalOptionsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("2. Revival Options (\(region.rawValue))")
                        .font(.headline)
                        .foregroundColor(PMDTheme.accent(scheme))

                    NavigationLink {
                        SearchableNamedPicker(title: "Helper Item", items: PMDGameData.items, selection: $selectedHelperItem)
                    } label: {
                        HStack {
                            Text("Attach Helper Item")
                                .foregroundColor(PMDTheme.current.primaryText)
                            Spacer()
                            Text(selectedHelperItem.name)
                                .bold()
                                .foregroundColor(PMDTheme.gold(scheme))
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(10)
                        .background(PMDTheme.background(scheme))
                        .cornerRadius(10)
                    }

                    Button {
                        convertCode()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Generate A-OK Revival Mail", systemImage: "wand.and.stars")
                                .bold()
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
        }
        .pmdCard()
    }

    private var aokResultCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("3. A-OK Mail Password")
                            .font(.headline)
                            .foregroundColor(PMDTheme.gold(scheme))

                        Text(aokOutput)
                            .font(.system(.title3, design: .monospaced).bold())
                            .textSelection(.enabled)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(PMDTheme.background(scheme))
                            .cornerRadius(10)

                        HStack(spacing: 8) {
                            Button {
                                show3DSHelper = true
                            } label: {
                                Label("3DS Entry Mode", systemImage: "hand.tap.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                UIPasteboard.general.string = aokOutput
                                copiedBanner = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copiedBanner = false }
                            } label: {
                                Label(copiedBanner ? "Copied!" : "Copy", systemImage: "doc.on.doc")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)

                            Button {
                                onSaveCode("A-OK Rescue (+\(selectedHelperItem.name))", aokOutput)
                                savedBanner = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { savedBanner = false }
                            } label: {
                                Label(savedBanner ? "Saved!" : "Save", systemImage: "bookmark")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)
                        }
                    }
        .pmdCard()
    }

    private func convertCode() {
        errorMessage = nil
        switch PMDCrypto.convertSOSToAOK(sosInput: sosRawChars, region: region, helperItemID: selectedHelperItem.id) {
        case .success(let code):
            aokOutput = code
        case .failure(let error):
            aokOutput = ""
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Tab 2: Wonder Mail S Generator
struct WonderMailGeneratorView: View {
    @Environment(\.colorScheme) private var scheme
    let region: GameRegion
    let onSaveCode: (String, String) -> Void

    @State private var missionType: MissionType = .rescueClient
    @State private var dungeon: DungeonInfo = PMDGameData.dungeons[0]
    @State private var floor: Int = 2
    @State private var client: NamedID = PMDGameData.pokemon.first(where: { $0.id == 25 }) ?? PMDGameData.pokemon[0]
    @State private var target: NamedID = PMDGameData.pokemon[0]
    @State private var targetItem: NamedID = PMDGameData.items[0]
    @State private var rewardType: RewardType = .item
    @State private var rewardItem: NamedID = PMDGameData.items.first(where: { $0.id == 99 }) ?? PMDGameData.items[0]
    @State private var generatedCode: String = ""
    @State private var show3DSHelper: Bool = false
    @State private var copiedBanner: Bool = false
    @State private var savedBanner: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quick Farming Presets (1-Tap)")
                        .font(.headline)
                        .foregroundColor(PMDTheme.gold(scheme))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(PMDGameData.presets) { preset in
                                Button {
                                    applyPreset(preset)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Label(preset.title, systemImage: preset.icon)
                                            .font(.caption.bold())
                                            .foregroundColor(PMDTheme.accent(scheme))
                                        Text(preset.subtitle)
                                            .font(.caption2)
                                            .foregroundColor(PMDTheme.current.secondaryText)
                                    }
                                    .padding(10)
                                    .background(PMDTheme.background(scheme))
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(PMDTheme.cardBorder(scheme).opacity(0.6), lineWidth: 1)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .pmdCard()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Mission Parameters (\(region.rawValue))")
                        .font(.headline)
                        .foregroundColor(PMDTheme.accent(scheme))

                    Picker("Mission Type", selection: $missionType) {
                        ForEach(MissionType.allCases) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    NavigationLink {
                        SearchableDungeonPicker(dungeons: PMDGameData.dungeons, selection: $dungeon)
                    } label: {
                        pickerRow(label: "Dungeon", value: "\(dungeon.name) (Max B\(dungeon.maxFloor)F)")
                    }
                    .onChange(of: dungeon) { newDungeon in
                        if floor > newDungeon.maxFloor { floor = newDungeon.maxFloor }
                    }

                    Stepper("Target Floor: B\(floor)F", value: $floor, in: 1...max(dungeon.maxFloor, 1))
                        .font(.subheadline)

                    NavigationLink {
                        SearchableNamedPicker(title: "Client Pokémon", items: PMDGameData.pokemon, selection: $client)
                    } label: {
                        pickerRow(label: "Client", value: client.name)
                    }

                    NavigationLink {
                        SearchableNamedPicker(title: "Target Pokémon", items: PMDGameData.pokemon, selection: $target)
                    } label: {
                        pickerRow(label: "Target", value: target.name)
                    }

                    Picker("Reward Type", selection: $rewardType) {
                        ForEach(RewardType.allCases) { r in
                            Text(r.title).tag(r)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    NavigationLink {
                        SearchableNamedPicker(title: "Reward Item", items: PMDGameData.items, selection: $rewardItem)
                    } label: {
                        pickerRow(label: "Reward Item", value: rewardItem.name)
                    }

                    Button {
                        generateCode()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Generate Wonder Mail S", systemImage: "sparkles")
                                .bold()
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .pmdCard()

                if !generatedCode.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("34-Character Wonder Mail S")
                            .font(.headline)
                            .foregroundColor(PMDTheme.gold(scheme))

                        Text(generatedCode)
                            .font(.system(.title3, design: .monospaced).bold())
                            .textSelection(.enabled)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(PMDTheme.background(scheme))
                            .cornerRadius(10)

                        HStack(spacing: 8) {
                            Button {
                                show3DSHelper = true
                            } label: {
                                Label("3DS Entry Mode", systemImage: "hand.tap.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                UIPasteboard.general.string = generatedCode
                                copiedBanner = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copiedBanner = false }
                            } label: {
                                Label(copiedBanner ? "Copied!" : "Copy", systemImage: "doc.on.doc")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)

                            Button {
                                onSaveCode("\(rewardItem.name) • \(dungeon.name) B\(floor)F", generatedCode)
                                savedBanner = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { savedBanner = false }
                            } label: {
                                Label(savedBanner ? "Saved!" : "Save", systemImage: "bookmark")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .pmdCard()
                }
            }
            .padding()
        }
        .sheet(isPresented: $show3DSHelper) {
            StepByStep3DSEntryView(title: "3DS Wonder Mail Entry", formattedCode: generatedCode, groupSize: 5)
        }
    }

    private func pickerRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(PMDTheme.current.primaryText)
            Spacer()
            Text(value)
                .bold()
                .foregroundColor(PMDTheme.gold(scheme))
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(10)
        .background(PMDTheme.background(scheme))
        .cornerRadius(10)
    }

    private func applyPreset(_ preset: MissionPreset) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        missionType = preset.missionType
        if let d = PMDGameData.dungeons.first(where: { $0.id == preset.dungeonID }) { dungeon = d }
        floor = preset.floor
        rewardType = preset.rewardType
        if let item = PMDGameData.items.first(where: { $0.id == preset.rewardItemID }) { rewardItem = item }
        generateCode()
    }

    private func generateCode() {
        generatedCode = PMDCrypto.generateWonderMailS(
            region: region,
            missionType: missionType,
            dungeonID: dungeon.id,
            floor: floor,
            clientID: client.id,
            targetID: target.id,
            targetItemID: targetItem.id,
            rewardType: rewardType,
            rewardItemID: rewardItem.id,
            flavorSeed: UInt32.random(in: 1...65535)
        )
    }
}

// MARK: - Tab 5: Saved Code History & Favorites
struct SavedHistoryView: View {
    @Environment(\.colorScheme) private var scheme
    let entries: [SavedCodeEntry]
    let onUpdate: ([SavedCodeEntry]) -> Void

    @State private var favoritesOnly: Bool = false
    @State private var searchText: String = ""
    @State private var activeEntryFor3DS: SavedCodeEntry?

    private var displayedEntries: [SavedCodeEntry] {
        entries.filter { entry in
            (!favoritesOnly || entry.isFavorite) &&
            (searchText.isEmpty || entry.title.localizedCaseInsensitiveContains(searchText) || entry.code.localizedCaseInsensitiveContains(searchText))
        }
    }

    private var exportBackupText: String {
        entries.map { "[\($0.category) - \($0.region)] \($0.title)\n\($0.code)" }.joined(separator: "\n\n---\n\n")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(spacing: 8) {
                    HStack {
                        Text("Saved Passwords (\(entries.count))")
                            .font(.headline)
                            .foregroundColor(PMDTheme.accent(scheme))
                        Spacer()
                        if !entries.isEmpty {
                            ShareLink(item: exportBackupText) {
                                Label("Backup", systemImage: "square.and.arrow.up")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)
                        }
                        Toggle("Favorites Only", isOn: $favoritesOnly)
                            .labelsHidden()
                        Text("★")
                            .font(.subheadline.bold())
                            .foregroundColor(PMDTheme.gold(scheme))
                    }

                    TextField("Search saved codes...", text: $searchText)
                        .font(.caption)
                        .padding(8)
                        .background(PMDTheme.background(scheme))
                        .cornerRadius(8)
                }
                .pmdCard()

                if displayedEntries.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "bookmark.slash")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text(favoritesOnly ? "No favorite passwords starred yet." : "No saved passwords yet. Tap 'Save' after generating any Wonder Mail S or A-OK Mail.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                    .pmdCard()
                } else {
                    ForEach(displayedEntries) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.title)
                                        .font(.subheadline.bold())
                                    Text("\(entry.category) • \(entry.region)")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Button {
                                    toggleFavorite(entry)
                                } label: {
                                    Image(systemName: entry.isFavorite ? "star.fill" : "star")
                                        .foregroundColor(PMDTheme.gold(scheme))
                                }
                                .buttonStyle(.plain)

                                Button(role: .destructive) {
                                    deleteEntry(entry)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.plain)
                                .padding(.leading, 8)
                            }

                            Text(entry.code)
                                .font(.system(.callout, design: .monospaced).bold())
                                .padding(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(PMDTheme.background(scheme))
                                .cornerRadius(8)

                            HStack {
                                Button {
                                    activeEntryFor3DS = entry
                                } label: {
                                    Label("3DS Entry Mode", systemImage: "hand.tap.fill")
                                        .font(.caption.bold())
                                }
                                .buttonStyle(.borderedProminent)

                                Button {
                                    UIPasteboard.general.string = entry.code
                                } label: {
                                    Label("Copy", systemImage: "doc.on.doc")
                                        .font(.caption.bold())
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .pmdCard()
                    }
                }
            }
            .padding()
        }
        .sheet(item: $activeEntryFor3DS) { entry in
            StepByStep3DSEntryView(
                title: entry.title,
                formattedCode: entry.code,
                groupSize: entry.category == "A-OK Rescue" ? 6 : 5
            )
        }
    }

    private func toggleFavorite(_ entry: SavedCodeEntry) {
        var list = entries
        if let idx = list.firstIndex(where: { $0.id == entry.id }) {
            list[idx].isFavorite.toggle()
            onUpdate(list)
        }
    }

    private func deleteEntry(_ entry: SavedCodeEntry) {
        var list = entries
        list.removeAll { $0.id == entry.id }
        onUpdate(list)
    }
}

