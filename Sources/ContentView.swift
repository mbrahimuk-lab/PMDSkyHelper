import SwiftUI

enum MainTab: Int, CaseIterable, Identifiable {
    case liveLink = 0
    case mail     = 1
    case wiki     = 2
    case tools    = 3
    case help     = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .liveLink: return "Live Link"
        case .mail:     return "Mail & 3DS"
        case .wiki:     return "Sky Wiki"
        case .tools:    return "Tools"
        case .help:     return "Help"
        }
    }

    var icon: String {
        switch self {
        case .liveLink: return "wifi"
        case .mail:     return "envelope.badge.fill"
        case .wiki:     return "book.closed.fill"
        case .tools:    return "wrench.and.screwdriver.fill"
        case .help:     return "questionmark.circle.fill"
        }
    }
}

enum MailHubDestination: Hashable, Identifiable {
    case wonderMail
    case rescue
    case wirelessSync
    case savedCodes

    var id: Self { self }
}

final class PMDRouter: ObservableObject {
    static let shared = PMDRouter()

    @Published var activeTab: MainTab = .liveLink
    @Published var pendingMailDestination: MailHubDestination?
    @Published var pendingDungeonID: Int?
    @Published var pendingFloor: Int?
    @Published var pendingRewardItem: NamedID?
    @Published var pendingRequestID: UUID?

    func openWonderMail(dungeonID: Int? = nil, floor: Int? = nil, rewardItem: NamedID? = nil) {
        pendingDungeonID = dungeonID
        pendingFloor = floor
        pendingRewardItem = rewardItem
        pendingRequestID = UUID()
        pendingMailDestination = .wonderMail
        activeTab = .mail
    }

    func consumeWonderMailPrefill() -> (dungeonID: Int?, floor: Int?, rewardItem: NamedID?)? {
        guard pendingRequestID != nil else { return nil }
        let payload = (pendingDungeonID, pendingFloor, pendingRewardItem)
        pendingDungeonID = nil
        pendingFloor = nil
        pendingRewardItem = nil
        pendingRequestID = nil
        return payload
    }
}

struct ContentView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared
    @ObservedObject private var router = PMDRouter.shared

    @AppStorage("selectedRegion") private var selectedRegionRaw: String = GameRegion.europe.rawValue
    @AppStorage("savedCodesJSON") private var savedCodesJSON: String = "[]"
    @AppStorage("teamHeroDexID") private var heroDexID: Int = 25
    @AppStorage("teamPartnerDexID") private var partnerDexID: Int = 447
    @AppStorage("teamName") private var teamName: String = "Team Poképals"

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

            VStack(spacing: 0) {
                teamBadgeHeader(t: t)
                activeTabContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomNavBar(t: t)
            }
            .sheet(isPresented: $showTeamCustomizer) {
                TeamBadgeCustomizerSheet(teamName: $teamName, heroDexID: $heroDexID, partnerDexID: $partnerDexID)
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

    private func themeMenuButton(t: PMDAppTheme) -> some View {
        Menu {
            ForEach(PMDAppTheme.allCases) { themeOption in
                Button {
                    themeMgr.current = themeOption
                } label: {
                    Label(themeOption.rawValue, systemImage: themeMgr.current == themeOption ? "checkmark" : themeOption.icon)
                }
            }
        } label: {
            Image(systemName: "paintpalette.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(t.gold)
                .padding(7)
                .background(t.innerBezel.opacity(0.65), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(t.gold.opacity(0.55), lineWidth: 1))
        }
        .accessibilityLabel("Change Theme")
    }

    private func teamBadgeHeader(t: PMDAppTheme) -> some View {
        HStack(spacing: 8) {
            Button {
                showTeamCustomizer = true
            } label: {
                HStack(spacing: 6) {
                    CachedPokemonPortrait(dexID: heroDexID, fallbackSymbol: "star.fill", size: 32)
                    CachedPokemonPortrait(dexID: partnerDexID, fallbackSymbol: "heart.fill", size: 32)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(teamName)
                            .font(.caption.bold())
                            .foregroundColor(t.gold)
                            .lineLimit(1)
                        Text("Explorers of Sky")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundColor(t.secondaryText)
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 4)

            Picker("Region", selection: selectedRegion) {
                ForEach(GameRegion.allCases) { r in
                    Text(r.rawValue).tag(r)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(t.innerBezel.opacity(0.65))
            .cornerRadius(8)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(t.gold.opacity(0.55), lineWidth: 1))
            .tint(t.gold)

            themeMenuButton(t: t)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(t.cardBackground)
        .overlay(Rectangle().frame(height: 1.2).foregroundColor(t.gold.opacity(0.6)), alignment: .bottom)
    }

    @ViewBuilder
    private var activeTabContent: some View {
        switch router.activeTab {
        case .liveLink:
            ScrollView {
                LiveLinkView()
                    .padding(.horizontal, 12)
                    .padding(.top, 10)
                    .padding(.bottom, 24)
            }
            .background(PMDAtmosphericBackground())
        case .mail:
            MailAnd3DSHubView(
                region: selectedRegion.wrappedValue,
                savedEntries: savedEntries,
                onSaveRescue: { title, code in
                    addSavedEntry(title: title, category: "A-OK Rescue", region: selectedRegion.wrappedValue, code: code)
                },
                onSaveWonderMail: { title, code in
                    addSavedEntry(title: title, category: "Wonder Mail S", region: selectedRegion.wrappedValue, code: code)
                },
                onUpdateSaved: updateSavedEntries
            )
        case .wiki:
            PMDWikiView()
        case .tools:
            PMDToolsView(
                onSaveCode: { title, code in
                    addSavedEntry(title: title, category: "Wonder Mail S", region: selectedRegion.wrappedValue, code: code)
                }
            )
        case .help:
            PMDHelpGuideView()
        }
    }

    private func bottomNavBar(t: PMDAppTheme) -> some View {
        HStack(spacing: 4) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = router.activeTab == tab
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.16)) {
                        router.activeTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 16, weight: .bold))
                            if tab == .mail && !savedEntries.isEmpty {
                                Text("\(savedEntries.count)")
                                    .font(.system(size: 8, weight: .heavy))
                                    .padding(.horizontal, 4)
                                    .background(isSelected ? t.inkText : t.gold)
                                    .foregroundColor(isSelected ? t.gold : .black)
                                    .clipShape(Capsule())
                                    .offset(x: 9, y: -4)
                            }
                        }
                        Text(tab.title)
                            .font(.system(size: 10, weight: isSelected ? .heavy : .semibold))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? t.gold : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                    .foregroundColor(isSelected ? t.inkText : t.secondaryText)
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
}

private struct MailAnd3DSHubView: View {
    let region: GameRegion
    let savedEntries: [SavedCodeEntry]
    let onSaveRescue: (String, String) -> Void
    let onSaveWonderMail: (String, String) -> Void
    let onUpdateSaved: ([SavedCodeEntry]) -> Void

    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var router = PMDRouter.shared
    @State private var navPath: [MailHubDestination] = []

    var body: some View {
        let t = themeMgr.current
        NavigationStack(path: $navPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 10) {
                            Image(systemName: "envelope.badge.fill")
                                .font(.title2)
                                .foregroundColor(t.gold)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Mail, Rescue & 3DS Sync")
                                    .font(.title3.bold())
                                    .foregroundColor(t.gold)
                                Text("Wonder Mail S, SOS/A-OK revives, Wi-Fi saves & code vault")
                                    .font(.caption)
                                    .foregroundColor(t.secondaryText)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pmdCard()

                    hubCard(
                        title: "Wonder Mail S Generator",
                        subtitle: "Create custom EU/US/JP missions, Legend unlocks, Golden Seeds & Seven Treasures",
                        icon: "envelope.open.fill",
                        tint: t.gold,
                        badge: region.rawValue,
                        t: t
                    ) { navPath.append(.wonderMail) }

                    hubCard(
                        title: "SOS / A-OK Rescue Converter",
                        subtitle: "Instant revive passwords with high-contrast keypad & camera scanner",
                        icon: "cross.case.fill",
                        tint: .red,
                        badge: "54-char",
                        t: t
                    ) { navPath.append(.rescue) }

                    hubCard(
                        title: "Wireless 3DS Save Sync",
                        subtitle: "Pull & restore your 128 KiB .sav over Wi-Fi via sky-sync-3ds.3dsx (TCP 49521)",
                        icon: "arrow.triangle.2.circlepath.circle.fill",
                        tint: .green,
                        badge: "Wi-Fi",
                        t: t
                    ) { navPath.append(.wirelessSync) }

                    hubCard(
                        title: "Saved Codes Vault",
                        subtitle: "Quickly copy or favorite your generated Wonder Mail S & A-OK rescue codes",
                        icon: "bookmark.fill",
                        tint: .cyan,
                        badge: "\(savedEntries.count) saved",
                        t: t
                    ) { navPath.append(.savedCodes) }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .background(PMDAtmosphericBackground())
            .navigationBarHidden(true)
            .navigationDestination(for: MailHubDestination.self) { dest in
                switch dest {
                case .wonderMail:
                    WonderMailGeneratorView(region: region, onSaveCode: onSaveWonderMail)
                        .navigationTitle("Wonder Mail S")
                        .navigationBarTitleDisplayMode(.inline)
                case .rescue:
                    RescueConverterView(region: region, onSaveCode: onSaveRescue)
                        .navigationTitle("SOS / A-OK Rescue")
                        .navigationBarTitleDisplayMode(.inline)
                case .wirelessSync:
                    ScrollView {
                        WirelessSyncView()
                            .padding()
                    }
                    .background(PMDAtmosphericBackground())
                    .navigationTitle("Wireless 3DS Sync")
                    .navigationBarTitleDisplayMode(.inline)
                case .savedCodes:
                    SavedHistoryView(entries: savedEntries, onUpdate: onUpdateSaved)
                        .navigationTitle("Saved Codes")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
            .onAppear { consumePendingDestination() }
            .onChange(of: router.pendingRequestID) { _ in consumePendingDestination() }
        }
    }

    private func consumePendingDestination() {
        if let dest = router.pendingMailDestination {
            router.pendingMailDestination = nil
            if navPath.last != dest {
                navPath = [dest]
            }
        }
    }

    private func hubCard(
        title: String,
        subtitle: String,
        icon: String,
        tint: Color,
        badge: String,
        t: PMDAppTheme,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(tint.opacity(0.2))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(tint)
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(t.primaryText)
                        Spacer()
                        Text(badge)
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(t.gold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(t.innerBezel.opacity(0.75), in: Capsule())
                    }
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(t.secondaryText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundColor(t.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pmdCard()
        }
        .buttonStyle(.plain)
    }
}

struct TeamBadgeCustomizerSheet: View {
    @Binding var teamName: String
    @Binding var heroDexID: Int
    @Binding var partnerDexID: Int
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    private let starterIDs = [25, 447, 403, 37, 133, 231, 300, 1, 4, 7, 152, 155, 158, 252, 255, 258, 387, 390, 393, 446, 52]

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

                    portraitGridSection(title: "Select Hero Portrait", selectedID: $heroDexID, t: t)
                    portraitGridSection(title: "Select Partner Portrait", selectedID: $partnerDexID, t: t)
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

    private func portraitGridSection(title: String, selectedID: Binding<Int>, t: PMDAppTheme) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(t.accent)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 8) {
                ForEach(starterIDs, id: \.self) { dexID in
                    Button {
                        selectedID.wrappedValue = dexID
                    } label: {
                        CachedPokemonPortrait(dexID: dexID, fallbackSymbol: "pawprint.fill", size: 52)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(selectedID.wrappedValue == dexID ? Color.green : Color.clear, lineWidth: 2.5))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .pmdCard()
    }
}

// MARK: - Tab 2: Wonder Mail S Generator
struct WonderMailGeneratorView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var router = PMDRouter.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    let region: GameRegion
    let onSaveCode: (String, String) -> Void

    @State private var missionType: MissionType = .rescueClient
    @State private var dungeon: DungeonInfo = PMDGameData.dungeons[0]
    @State private var floor: Int = 2
    @State private var client: NamedID = PMDGameData.pokemon.first(where: { $0.id == 25 }) ?? PMDGameData.pokemon[0]
    @State private var target: NamedID = PMDGameData.pokemon[0]
    @State private var targetItem: NamedID = PMDGameData.items[0]
    @State private var rewardType: RewardType = .item
    @State private var rewardItem: NamedID = PMDGameData.items.first(where: { $0.id == 93 }) ?? PMDGameData.items[0]
    @State private var generatedCode: String = ""
    @State private var prefillBanner: String = ""
    @State private var show3DSHelper: Bool = false
    @State private var copiedBanner: Bool = false
    @State private var savedBanner: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if region == .japan {
                    Text("This generator supports European and North American Sky passwords. Select the region on your game cartridge.")
                        .pmdCard()
                } else {
                    if !prefillBanner.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .foregroundColor(themeMgr.current.gold)
                            Text(prefillBanner)
                                .font(.caption.bold())
                                .foregroundColor(themeMgr.current.primaryText)
                            Spacer()
                            Button {
                                prefillBanner = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(themeMgr.current.secondaryText)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .background(themeMgr.current.cardBackground, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(themeMgr.current.gold.opacity(0.6), lineWidth: 1.2))
                    }
                    presetsCard
                    parametersCard
                }
                if !generatedCode.isEmpty {
                    generatedCard
                }
            }
            .padding()
        }
        .onAppear { applyPendingPrefill() }
        .onChange(of: router.pendingRequestID) { _ in applyPendingPrefill() }
        .onChange(of: region) { _ in generatedCode = "" }
        .sheet(isPresented: $show3DSHelper) {
            StepByStep3DSEntryView(title: "3DS Wonder Mail Entry", formattedCode: generatedCode, groupSize: 5)
        }
    }

    private var presetsCard: some View {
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
    }

    private var parametersCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Mission Parameters (\(region.rawValue))")
                .font(.headline)
                .foregroundColor(PMDTheme.accent(scheme))

            Picker("Mission Type", selection: $missionType) {
                ForEach(MissionType.allCases.filter { $0.rawValue < 11 }) { type in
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
                SearchableNamedPicker(title: "Client Pokémon", items: PMDGameData.pokemon.filter { PMDCrypto.mailSpecies[$0.id] != nil }, selection: $client)
            } label: {
                pickerRow(label: "Client", value: client.name)
            }

            NavigationLink {
                SearchableNamedPicker(title: "Target Pokémon", items: PMDGameData.pokemon.filter { PMDCrypto.mailSpecies[$0.id] != nil }, selection: $target)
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

            if [4,6,7,9].contains(missionType.rawValue) {
                NavigationLink {
                    SearchableNamedPicker(title: "Target Item", items: PMDGameData.items, selection: $targetItem)
                } label: {
                    pickerRow(label: "Target Item", value: targetItem.name)
                }
            }
            Text("Use an unlocked dungeon and a regular mission floor. Rescue Client uses the client as the target. Enter # and % as shown.")
                .font(.caption)
            Button {
                generateCode()
            } label: {
                Label("Generate Wonder Mail S", systemImage: "sparkles")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: true))
        }
        .pmdCard()
    }

    private var generatedCard: some View {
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
                    Label("3DS Entry", systemImage: "hand.tap.fill")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))

                Button {
                    UIPasteboard.general.string = generatedCode
                    copiedBanner = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copiedBanner = false }
                } label: {
                    Label(copiedBanner ? "Copied" : "Copy", systemImage: "doc.on.doc")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))

                Button {
                    onSaveCode("\(rewardItem.name) • \(dungeon.name) B\(floor)F", generatedCode)
                    savedBanner = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { savedBanner = false }
                } label: {
                    Label(savedBanner ? "Saved" : "Save", systemImage: "bookmark")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))
            }
        }
        .pmdCard()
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

    private func applyPendingPrefill() {
        guard let payload = router.consumeWonderMailPrefill() else { return }
        if let dID = payload.dungeonID,
           let matchedDungeon = PMDGameData.dungeons.first(where: { $0.id == dID }) {
            dungeon = matchedDungeon
            let targetFloor = payload.floor ?? min(2, matchedDungeon.maxFloor)
            floor = min(max(targetFloor, 1), max(matchedDungeon.maxFloor, 1))
        } else if let targetFloor = payload.floor {
            floor = min(max(targetFloor, 1), max(dungeon.maxFloor, 1))
        }
        if let item = payload.rewardItem {
            rewardType = .item
            rewardItem = item
        }
        prefillBanner = "Pre-filled: \(rewardItem.name) • \(dungeon.name) B\(floor)F"
        if region != .japan {
            generateCode()
        }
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
            flavorSeed: UInt32.random(in: 300000...399999)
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
                        savedRowCard(entry: entry)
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

    private func savedRowCard(entry: SavedCodeEntry) -> some View {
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

            HStack(spacing: 8) {
                Button {
                    activeEntryFor3DS = entry
                } label: {
                    Label("3DS Entry Mode", systemImage: "hand.tap.fill")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))

                Button {
                    UIPasteboard.general.string = entry.code
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
                .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))
            }
        }
        .pmdCard()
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
