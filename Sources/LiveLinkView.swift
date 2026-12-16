import SwiftUI
import Network

private final class SkyReceiver: ObservableObject {
    @Published var status = "Off"
    @Published var active = false
    @Published var packet: SkyPacket?
    private var listener: NWListener?
    private var peer: NWConnection?
    private var expiry: DispatchWorkItem?

    func start() {
        guard listener == nil else { return }
        do {
            let parameters = NWParameters.udp
            parameters.requiredInterfaceType = .wifi
            let server = try NWListener(using: parameters, on: 49520)
            listener = server
            active = true
            status = "Starting…"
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

    private func receive(_ connection: NWConnection) {
        connection.receiveMessage { [weak self, weak connection] data, _, _, error in
            guard let self, let connection, self.peer === connection else { return }
            guard error == nil else { self.disconnect(); return }
            if let data, let next = SkyPacket(data) {
                let delta = next.frame &- (self.packet?.frame ?? (next.frame &- 1))
                if delta > 0 && delta < 0x80000000 {
                    self.packet = next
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
        listener?.cancel()
        listener = nil
        active = false
        status = message
    }
}

struct LiveLinkView: View {
    @StateObject private var receiver = SkyReceiver()
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Live Link", systemImage: "wifi").font(.headline)
                Spacer()
                Button(receiver.active ? "Stop" : "Listen") {
                    if receiver.active { receiver.stop() } else { receiver.start() }
                }.buttonStyle(.bordered)
            }
            Text(receiver.status + " · UDP 49520").font(.caption)
            if let p = receiver.packet {
                Text("Dungeon \(p.dungeon)   •   Floor \(p.floor)").font(.title3.bold())
                Text("VBlank \(String(p.frame))").font(.caption.monospacedDigit())
            }
        }
        .padding().background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .onDisappear { receiver.stop() }
        .onChange(of: phase) { if $0 == .background { receiver.stop() } }
    }
}
