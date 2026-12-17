import SwiftUI
import UIKit
import Network
import Darwin
import UniformTypeIdentifiers

private enum SyncNetworkAddress {
    static func wifiIPv4() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }
        var fallback: String?
        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let current = ptr {
            let iface = current.pointee
            let flags = Int32(iface.ifa_flags)
            if (flags & IFF_UP) != 0 && (flags & IFF_LOOPBACK) == 0,
               let addr = iface.ifa_addr,
               addr.pointee.sa_family == UInt8(AF_INET) {
                var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                if getnameinfo(addr, socklen_t(addr.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 {
                    let ip = String(cString: host)
                    let name = String(cString: iface.ifa_name)
                    if name == "en0" { return ip }
                    if name.hasPrefix("en") && fallback == nil { fallback = ip }
                }
            }
            ptr = iface.ifa_next
        }
        return fallback
    }
}

private struct SkySavFilePicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: [.data, .item],
            asCopy: true
        )
        picker.allowsMultipleSelection = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        let onCancel: () -> Void

        init(onPick: @escaping (URL) -> Void, onCancel: @escaping () -> Void) {
            self.onPick = onPick
            self.onCancel = onCancel
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if let url = urls.first { onPick(url) } else { onCancel() }
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            onCancel()
        }
    }
}

final class WirelessSyncServer: ObservableObject {
    static let shared = WirelessSyncServer()
    static let port: UInt16 = 49521

    @Published var isListening = false
    @Published var statusText = "Off"
    @Published var lastLog = "Start the server, then launch PMD-Sky-Sync (.3dsx) on your 3DS."
    @Published var lastSummary: SkySaveSummary?
    @Published var lastBackupURL: URL?
    @Published var armedForRestore = false

    private var listener: NWListener?
    private var latestSaveData: Data?

    private var backupsDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("SkySaveBackups", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private init() {
        loadMostRecentBackup()
    }

    func loadMostRecentBackup() {
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: backupsDirectory,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: .skipsHiddenFiles
        ) else { return }
        let newest = urls
            .filter { $0.pathExtension.lowercased() == "sav" }
            .sorted { a, b in
                let da = (try? a.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                let db = (try? b.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                return da > db
            }
            .first
        if let newest, let data = try? Data(contentsOf: newest), let summary = SkySaveParser.parse(data) {
            latestSaveData = data
            lastBackupURL = newest
            lastSummary = summary
        }
    }

    func importLocalSave(_ url: URL) {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            guard data.count == SkySaveParser.expectedSize, let summary = SkySaveParser.parse(data) else {
                lastLog = "Selected file is not a valid 128 KiB Explorers of Sky .sav."
                return
            }
            let savedURL = try persistBackup(data)
            latestSaveData = data
            lastBackupURL = savedURL
            lastSummary = summary
            lastLog = "Loaded \(url.lastPathComponent) — \(summary.teamName) (\(summary.checksumStatusLabel))."
        } catch {
            lastLog = "Couldn’t read .sav: \(error.localizedDescription)"
        }
    }

    func start() {
        guard listener == nil else { return }
        do {
            let params = NWParameters.tcp
            params.requiredInterfaceType = .wifi
            guard let nwPort = NWEndpoint.Port(rawValue: Self.port) else { return }
            let server = try NWListener(using: params, on: nwPort)
            listener = server
            isListening = true
            statusText = "Starting…"
            server.stateUpdateHandler = { [weak self, weak server] state in
                guard let self, let server, self.listener === server else { return }
                switch state {
                case .ready:
                    self.statusText = "Listening on TCP \(Self.port)"
                case .waiting:
                    self.statusText = "Check Wi-Fi & Local Network permission"
                case .failed(let error):
                    self.stop("Error: \(error.localizedDescription)")
                default:
                    break
                }
            }
            server.newConnectionHandler = { [weak self] connection in
                connection.start(queue: .main)
                self?.handleConnection(connection)
            }
            server.start(queue: .main)
        } catch {
            stop("Failed: \(error.localizedDescription)")
        }
    }

    func stop(_ message: String = "Off") {
        listener?.cancel()
        listener = nil
        isListening = false
        armedForRestore = false
        statusText = message
    }

    private func handleConnection(_ connection: NWConnection) {
        connection.receive(minimumIncompleteLength: 12, maximumLength: 12) { [weak self] data, _, _, error in
            guard let self else { connection.cancel(); return }
            guard error == nil, let hdr = data, hdr.count == 12 else {
                connection.cancel()
                return
            }
            let bytes = Array(hdr)
            guard bytes.prefix(4).elementsEqual("PMDS".utf8) else {
                connection.cancel()
                return
            }
            let cmd = bytes[4]
            let payloadLen = Int(SkySaveParser.readU32LE(bytes, at: 8))
            guard payloadLen <= SkySaveParser.expectedSize else {
                connection.cancel()
                return
            }
            if payloadLen == 0 {
                self.dispatchCommand(cmd, payload: Data(), on: connection)
            } else {
                self.receiveExact(length: payloadLen, accumulated: Data(), on: connection) { payload in
                    if let payload {
                        self.dispatchCommand(cmd, payload: payload, on: connection)
                    } else {
                        connection.cancel()
                    }
                }
            }
        }
    }

    private func receiveExact(length: Int, accumulated: Data, on connection: NWConnection, completion: @escaping (Data?) -> Void) {
        let remaining = length - accumulated.count
        if remaining <= 0 {
            completion(accumulated)
            return
        }
        connection.receive(minimumIncompleteLength: 1, maximumLength: remaining) { [weak self] chunk, _, isComplete, error in
            guard error == nil, let chunk, !chunk.isEmpty else {
                completion(nil)
                return
            }
            var next = accumulated
            next.append(chunk)
            if next.count >= length {
                completion(next)
            } else if isComplete {
                completion(nil)
            } else {
                self?.receiveExact(length: length, accumulated: next, on: connection, completion: completion)
            }
        }
    }

    private func dispatchCommand(_ cmd: UInt8, payload: Data, on connection: NWConnection) {
        switch cmd {
        case 0x01: // PING
            lastLog = "3DS pinged PMDSkyHelper successfully."
            sendFrame(cmd: 0x81, payload: Data("PMDSkyHelper".utf8), on: connection)

        case 0x02: // UPLOAD_SAV (3DS -> iPhone)
            guard payload.count == SkySaveParser.expectedSize,
                  let summary = SkySaveParser.parse(payload) else {
                lastLog = "Rejected invalid .sav upload (\(payload.count) bytes)."
                sendFrame(cmd: 0x82, payload: Data("ERR: Invalid 128 KiB .sav".utf8), on: connection)
                return
            }
            do {
                let savedURL = try persistBackup(payload)
                latestSaveData = payload
                lastBackupURL = savedURL
                lastSummary = summary
                let ack = "OK: \(summary.teamName) | \(summary.activeParty.count) party | \(summary.checksumStatusLabel)"
                lastLog = "Backed up .sav from 3DS: \(ack)"
                sendFrame(cmd: 0x82, payload: Data(ack.utf8), on: connection)
            } catch {
                lastLog = "Failed saving .sav backup: \(error.localizedDescription)"
                sendFrame(cmd: 0x82, payload: Data("ERR: iPhone storage write failed".utf8), on: connection)
            }

        case 0x03: // PULL_CODES (iPhone -> 3DS)
            let formatted = formattedSavedCodes()
            lastLog = formatted.isEmpty ? "3DS requested codes (Saved list is empty)." : "Sent saved Wonder Mail / A-OK codes to 3DS."
            sendFrame(cmd: 0x83, payload: Data(formatted.utf8), on: connection)

        case 0x04: // PULL_SAV (iPhone -> 3DS restore, only if explicitly armed!)
            if armedForRestore,
               let data = latestSaveData,
               data.count == SkySaveParser.expectedSize,
               let check = SkySaveParser.parse(data),
               check.primaryChecksumValid && check.backupChecksumValid {
                armedForRestore = false
                lastLog = "Sent verified 128 KiB .sav backup to 3DS (auto-disarmed)."
                sendFrame(cmd: 0x84, payload: data, on: connection)
            } else {
                lastLog = "3DS requested restore, but no verified backup was armed."
                sendFrame(cmd: 0x84, payload: Data(), on: connection)
            }

        default:
            connection.cancel()
        }
    }

    private func sendFrame(cmd: UInt8, payload: Data, on connection: NWConnection) {
        var hdr = Data([0x50, 0x4D, 0x44, 0x53, cmd, 0, 0, 0])
        var len = UInt32(payload.count).littleEndian
        withUnsafeBytes(of: &len) { hdr.append(contentsOf: $0) }
        var packet = hdr
        packet.append(payload)
        connection.send(content: packet, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    private func persistBackup(_ data: Data) throws -> URL {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyyMMdd-HHmmss"
        let name = "ExplorersOfSky-\(fmt.string(from: Date())).sav"
        let dst = backupsDirectory.appendingPathComponent(name)
        try data.write(to: dst, options: .atomic)
        return dst
    }

    private func formattedSavedCodes() -> String {
        let raw = UserDefaults.standard.string(forKey: "savedCodesJSON") ?? "[]"
        guard let data = raw.data(using: .utf8),
              let entries = try? JSONDecoder().decode([SavedCodeEntry].self, from: data),
              !entries.isEmpty else {
            return ""
        }
        return entries.prefix(12).map { entry in
            "[\(entry.category)] \(entry.title)\n\(entry.code)"
        }.joined(separator: "\n\n")
    }
}

struct WirelessSyncView: View {
    @ObservedObject private var server = WirelessSyncServer.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @Environment(\.scenePhase) private var phase

    @AppStorage("teamName") private var teamName: String = "Team Poképals"
    @AppStorage("teamHeroDexID") private var heroDexID: Int = 25
    @AppStorage("teamPartnerDexID") private var partnerDexID: Int = 447
    @AppStorage("pmdLiveLinkRecruitIDs") private var recruitIDsRaw: String = ""

    @State private var localIPv4: String? = SyncNetworkAddress.wifiIPv4()
    @State private var copiedIP = false
    @State private var syncedTeamBanner = false
    @State private var showingFilePicker = false

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(server.isListening ? Color.green : Color.gray.opacity(0.6))
                    .frame(width: 9, height: 9)
                Label("Wireless 3DS Sync", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.headline)
                    .foregroundColor(t.gold)
                Spacer()
                Button(server.isListening ? "Stop" : "Start Server") {
                    localIPv4 = SyncNetworkAddress.wifiIPv4()
                    if server.isListening { server.stop() } else { server.start() }
                }
                .buttonStyle(PMDActionButtonStyle(prominent: !server.isListening, compact: true))
                .fixedSize(horizontal: true, vertical: false)
            }

            HStack(spacing: 8) {
                Text(server.statusText)
                    .font(.caption.bold())
                    .foregroundColor(server.isListening ? t.accent : t.secondaryText)
                Text("·")
                    .foregroundColor(t.secondaryText)
                if let ip = localIPv4 {
                    Text("\(ip):\(WirelessSyncServer.port)")
                        .font(.caption.monospacedDigit().bold())
                    Spacer()
                    Button {
                        UIPasteboard.general.string = ip
                        copiedIP = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedIP = false }
                    } label: {
                        Label(copiedIP ? "Copied" : "Copy IP", systemImage: copiedIP ? "checkmark" : "doc.on.doc")
                            .font(.caption2.bold())
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                } else {
                    Text("TCP \(WirelessSyncServer.port)")
                        .font(.caption)
                        .foregroundColor(t.secondaryText)
                    Spacer()
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(t.background.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))

            Text(server.lastLog)
                .font(.caption)
                .foregroundColor(t.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            Text("Launch PMD-Sky-Sync (.3dsx) on your 3DS over normal WPA2 Wi-Fi to back up your .sav, sync your real party into this app, or pull your Saved Wonder Mail S & A-OK codes straight onto the 3DS screen.")
                .font(.caption2)
                .foregroundColor(t.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                showingFilePicker = true
            } label: {
                Label("Inspect Local .sav from Files", systemImage: "folder.badge.plus")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))

            if let summary = server.lastSummary {
                saveSummaryCard(summary: summary, t: t)
            }
        }
        .pmdCard()
        .sheet(isPresented: $showingFilePicker) {
            SkySavFilePicker { url in
                server.importLocalSave(url)
                showingFilePicker = false
            } onCancel: {
                showingFilePicker = false
            }
        }
        .onAppear { localIPv4 = SyncNetworkAddress.wifiIPv4() }
        .onChange(of: phase) {
            if $0 == .background { server.stop() }
            else if $0 == .active { localIPv4 = SyncNetworkAddress.wifiIPv4() }
        }
    }

    @ViewBuilder
    private func saveSummaryCard(summary: SkySaveSummary, t: PMDAppTheme) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(summary.teamName)
                        .font(.subheadline.bold())
                        .foregroundColor(t.gold)
                    Text(summary.checksumStatusLabel)
                        .font(.caption2.bold())
                        .foregroundColor(summary.primaryChecksumValid ? .green : .orange)
                }
                Spacer()
                Text("Adventures: \(summary.adventures)")
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundColor(t.accent)
            }

            HStack(spacing: 12) {
                Label("Bag: \(summary.heldMoney) P", systemImage: "bag.fill")
                Label("Bank: \(summary.storedMoney) P", systemImage: "building.columns.fill")
                Label("Rank Pts: \(summary.explorerRankPoints)", systemImage: "star.fill")
            }
            .font(.caption2.monospacedDigit())
            .foregroundColor(t.secondaryText)

            if !summary.activeParty.isEmpty {
                HStack(spacing: 8) {
                    ForEach(summary.activeParty) { member in
                        VStack(spacing: 3) {
                            CachedPokemonPortrait(dexID: member.dexID, fallbackSymbol: "pawprint.fill", size: 42)
                            Text(member.nickname.isEmpty ? PMDWikiDatabase.pokemonName(for: member.dexID) : member.nickname)
                                .font(.caption2.bold())
                                .lineLimit(1)
                            Text("Lv.\(member.level) · \(member.currentHP)/\(member.maxHP)")
                                .font(.system(size: 9, weight: .semibold).monospacedDigit())
                                .foregroundColor(t.accent)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(6)
                        .background(t.background.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }

            Button {
                syncSaveToAppTeam(summary)
            } label: {
                Label(syncedTeamBanner ? "Synced Team & Party!" : "Sync Save Team into App", systemImage: "person.2.badge.gearshape.fill")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))

            HStack(spacing: 8) {
                if let url = server.lastBackupURL {
                    ShareLink(item: url) {
                        Label("Export .sav Backup", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(PMDActionButtonStyle(prominent: false, compact: true))
                }

                if summary.primaryChecksumValid && summary.backupChecksumValid {
                    Button {
                        server.armedForRestore.toggle()
                    } label: {
                        Label(server.armedForRestore ? "Armed (Press Y on 3DS)" : "Arm 3DS Restore", systemImage: server.armedForRestore ? "lock.open.fill" : "arrow.uturn.backward.circle")
                    }
                    .buttonStyle(PMDActionButtonStyle(prominent: server.armedForRestore, compact: true))
                }
            }
        }
        .padding(10)
        .background(t.background.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(t.gold.opacity(0.4), lineWidth: 1)
        )
    }

    private func syncSaveToAppTeam(_ summary: SkySaveSummary) {
        if !summary.teamName.isEmpty && summary.teamName != "Unnamed Team" {
            teamName = summary.teamName
        }
        let ids = summary.activeParty.map(\.dexID)
        if let hero = ids.first { heroDexID = hero }
        if ids.count >= 2 { partnerDexID = ids[1] }
        if ids.count > 2 {
            recruitIDsRaw = ids.dropFirst(2).prefix(2).map(String.init).joined(separator: ",")
        } else {
            recruitIDsRaw = ""
        }
        syncedTeamBanner = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { syncedTeamBanner = false }
    }
}
