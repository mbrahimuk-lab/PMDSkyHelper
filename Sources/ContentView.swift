import SwiftUI

struct ContentView: View {
    @AppStorage("selectedRegion") private var selectedRegionRaw: String = GameRegion.europe.rawValue
    @State private var showVersionGuide: Bool = false

    private var selectedRegion: Binding<GameRegion> {
        Binding(
            get: { GameRegion(rawValue: selectedRegionRaw) ?? .usa },
            set: { selectedRegionRaw = $0.rawValue }
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Region Bar + 3DS TWiLight Menu++ Version Finder
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label("Game Version", systemImage: "gamecontroller.fill")
                            .font(.subheadline.bold())
                        Spacer()
                        Picker("Game Version", selection: selectedRegion) {
                            ForEach(GameRegion.allCases) { region in
                                Text(region.displayName).tag(region)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showVersionGuide.toggle()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "questionmark.circle.fill")
                            Text("How to check my version on 3DS (Luma3DS & TWiLight Menu++)")
                                .font(.caption.bold())
                            Spacer()
                            Image(systemName: showVersionGuide ? "chevron.up" : "chevron.down")
                                .font(.caption2)
                        }
                        .foregroundColor(.accentColor)
                    }

                    if showVersionGuide {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("1. Open **TWiLight Menu++** and highlight *Explorers of Sky* (do not launch it yet).")
                            Text("2. Press **Y** to open Per-Game Settings / Info and check the **Title ID / Game Code**:")
                            Text("   • **C2SE** = USA / Australia")
                            Text("   • **C2SP** = Europe (Multi-5)")
                            Text("   • **C2SJ** = Japan")
                            Text("3. *Tip:* Luma3DS Rosalina (`L + Down + Select`) shows the 3DS DS-mode wrapper ID rather than the NDS ROM ID, so pressing **Y** in TWiLight Menu++ is the fastest check.")
                        }
                        .font(.caption)
                        .padding(10)
                        .background(Color(.tertiarySystemBackground))
                        .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))

                TabView {
                    RescueConverterView(region: selectedRegion.wrappedValue)
                        .tabItem {
                            Label("SOS → A-OK Rescue", systemImage: "cross.case.fill")
                        }

                    WonderMailGeneratorView(region: selectedRegion.wrappedValue)
                        .tabItem {
                            Label("Wonder Mail S", systemImage: "envelope.badge.fill")
                        }
                }
            }
            .navigationTitle("PMD Sky Helper")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct RescueConverterView: View {
    let region: GameRegion

    @State private var sosInput: String = ""
    @State private var selectedHelperItem: NamedID = PMDGameData.items.first(where: { $0.id == 86 }) ?? PMDGameData.items[0]
    @State private var aokOutput: String = ""
    @State private var errorMessage: String?
    @State private var showScanner: Bool = false
    @State private var copiedBanner: Bool = false

    var body: some View {
        Form {
            Section {
                HStack {
                    Text("Enter 54-Character SOS Mail")
                        .font(.subheadline.bold())
                    Spacer()
                    Button {
                        showScanner = true
                    } label: {
                        Label("Scan 3DS", systemImage: "camera.viewfinder")
                            .font(.caption.bold())
                    }
                    .buttonStyle(.borderedProminent)
                }

                TextEditor(text: $sosInput)
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 100)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.characters)

                HStack {
                    Text("Type '#' or '♂', '%' or '♀' (output shows ♂/♀)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button("Paste") {
                        if let clip = UIPasteboard.general.string {
                            sosInput = PMDCrypto.sanitizeScannedPassword(clip, expectedLength: 54)
                        }
                    }
                    .font(.caption)
                    Button("Clear", role: .destructive) {
                        sosInput = ""
                        aokOutput = ""
                        errorMessage = nil
                    }
                    .font(.caption)
                }
            } header: {
                Text("1. Your Faint / SOS Password")
            }

            Section {
                Picker("Attach Helper Item", selection: $selectedHelperItem) {
                    ForEach(PMDGameData.items) { item in
                        Text(item.name).tag(item)
                    }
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
                }
                .buttonStyle(.borderedProminent)
            } header: {
                Text("2. Revival Options (\(region.rawValue))")
            }

            if let err = errorMessage {
                Section {
                    Text(err)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }

            if !aokOutput.isEmpty {
                Section {
                    Text(aokOutput)
                        .font(.system(.title3, design: .monospaced).bold())
                        .textSelection(.enabled)
                        .padding(.vertical, 6)

                    Button {
                        UIPasteboard.general.string = aokOutput
                        copiedBanner = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            copiedBanner = false
                        }
                    } label: {
                        Label(copiedBanner ? "Copied to Clipboard!" : "Copy A-OK Password", systemImage: copiedBanner ? "checkmark.circle.fill" : "doc.on.doc")
                    }
                } header: {
                    Text("3. Enter This A-OK Mail in Your Game")
                } footer: {
                    Text("In Explorers of Sky: Friend Rescue → Receive A-OK Mail → Password.")
                }
            }
        }
        .sheet(isPresented: $showScanner) {
            CameraOCRView(expectedLength: 54) { scanned in
                sosInput = PMDCrypto.formatGroups(scanned, groupSize: 6, perLine: 3)
            }
        }
    }

    private func convertCode() {
        errorMessage = nil
        switch PMDCrypto.convertSOSToAOK(sosInput: sosInput, region: region, helperItemID: selectedHelperItem.id) {
        case .success(let code):
            aokOutput = code
        case .failure(let error):
            aokOutput = ""
            errorMessage = error.localizedDescription
        }
    }
}

struct WonderMailGeneratorView: View {
    let region: GameRegion

    @State private var missionType: MissionType = .rescueClient
    @State private var dungeon: NamedID = PMDGameData.dungeons[0]
    @State private var floor: Int = 3
    @State private var client: NamedID = PMDGameData.pokemon[3] // Pikachu
    @State private var target: NamedID = PMDGameData.pokemon[0] // Bulbasaur
    @State private var targetItem: NamedID = PMDGameData.items[0]
    @State private var rewardType: RewardType = .item
    @State private var rewardItem: NamedID = PMDGameData.items.first(where: { $0.id == 99 }) ?? PMDGameData.items[0] // Golden Seed
    @State private var generatedCode: String = ""
    @State private var copiedBanner: Bool = false

    var body: some View {
        Form {
            Section("Mission Details (\(region.rawValue))") {
                Picker("Mission Type", selection: $missionType) {
                    ForEach(MissionType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }

                Picker("Dungeon", selection: $dungeon) {
                    ForEach(PMDGameData.dungeons) { d in
                        Text(d.name).tag(d)
                    }
                }

                Stepper("Floor: B\(floor)F", value: $floor, in: 1...99)

                Picker("Client Pokémon", selection: $client) {
                    ForEach(PMDGameData.pokemon) { p in
                        Text(p.name).tag(p)
                    }
                }

                Picker("Target Pokémon", selection: $target) {
                    ForEach(PMDGameData.pokemon) { p in
                        Text(p.name).tag(p)
                    }
                }
            }

            Section("Reward") {
                Picker("Reward Type", selection: $rewardType) {
                    ForEach(RewardType.allCases) { r in
                        Text(r.title).tag(r)
                    }
                }

                Picker("Reward Item", selection: $rewardItem) {
                    ForEach(PMDGameData.items) { item in
                        Text(item.name).tag(item)
                    }
                }

                Button {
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
                } label: {
                    HStack {
                        Spacer()
                        Label("Generate Wonder Mail S", systemImage: "sparkles")
                            .bold()
                        Spacer()
                    }
                }
                .buttonStyle(.borderedProminent)
            }

            if !generatedCode.isEmpty {
                Section {
                    Text(generatedCode)
                        .font(.system(.title3, design: .monospaced).bold())
                        .textSelection(.enabled)
                        .padding(.vertical, 6)

                    Button {
                        UIPasteboard.general.string = generatedCode
                        copiedBanner = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            copiedBanner = false
                        }
                    } label: {
                        Label(copiedBanner ? "Copied to Clipboard!" : "Copy Wonder Mail S", systemImage: copiedBanner ? "checkmark.circle.fill" : "doc.on.doc")
                    }
                } header: {
                    Text("Generated 34-Character Password")
                } footer: {
                    Text("In Explorers of Sky: Wonder Mail S → Receive Wonder Mail S → Password.")
                }
            }
        }
    }
}
