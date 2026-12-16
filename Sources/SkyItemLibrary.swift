import SwiftUI
import UniformTypeIdentifiers

private struct SkyLibrary: Decodable {
    struct Entry: Decodable {
        let id: Int
        let name, category, icon, effect, detail: String
        let buy, sell: Int
    }
    let items: [Entry]
    let icons: [String: Data]
}

final class SkyItemLibrary: ObservableObject {
    static let shared = SkyItemLibrary()
    @Published private(set) var entries: [WikiItemEntry] = []
    private var sprites: [String: UIImage] = [:]
    private var keys: [String: String] = [:]
    private let location = FileManager.default.urls(for: .applicationSupportDirectory,
        in: .userDomainMask)[0].appendingPathComponent("sky-items.json")

    private init() {
        if let data = try? Data(contentsOf: location) { try? load(data, persist: false) }
    }

    func image(_ key: String) -> UIImage? {
        sprites[keys[key] ?? key]
    }

    func importFile(_ url: URL) throws {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize,
              size <= 2_000_000 else { throw CocoaError(.fileReadTooLarge) }
        try load(Data(contentsOf: url), persist: true)
    }

    private func load(_ data: Data, persist: Bool) throws {
        let pack = try JSONDecoder().decode(SkyLibrary.self, from: data)
        guard !pack.items.isEmpty, pack.items.count <= 1400,
              Set(pack.items.map(\.id)).count == pack.items.count,
              pack.icons.count <= 1024 else { throw CocoaError(.fileReadCorruptFile) }
        var images = [String: UIImage]()
        for (key, bytes) in pack.icons {
            guard bytes.count <= 4096, let image = UIImage(data: bytes),
                  image.size == CGSize(width: 16, height: 16) else { throw CocoaError(.fileReadCorruptFile) }
            images[key] = image
        }
        var aliases = [String: String]()
        let articles = try pack.items.map { row -> WikiItemEntry in
            guard images[row.icon] != nil, (1...1399).contains(row.id) else { throw CocoaError(.fileReadCorruptFile) }
            aliases[row.name.lowercased().replacingOccurrences(of: " ", with: "_")] = row.icon
            return WikiItemEntry(id: "sky-\(row.id)", name: row.name, spriteKey: row.icon,
                category: "\(row.category) · #\(row.id)", buyPrice: "\(row.buy) Poké",
                effect: row.effect, fullArticle: row.detail + "\n\nSell price · \(row.sell) Poké",
                howToGet: "", relatedLinks: [])
        }
        if persist {
            try FileManager.default.createDirectory(at: location.deletingLastPathComponent(),
                withIntermediateDirectories: true)
            try data.write(to: location, options: .atomic)
        }
        sprites = images
        keys = aliases
        entries = articles
    }
}

struct ItemImportButton: View {
    @ObservedObject var library: SkyItemLibrary
    @State private var choosing = false
    @State private var failed = false

    var body: some View {
        Button { choosing = true } label: {
            Label(library.entries.isEmpty ? "Import Sky items from Files" :
                "\(library.entries.count) game items offline · Replace", systemImage: "square.and.arrow.down")
        }
        .fileImporter(isPresented: $choosing, allowedContentTypes: [.json]) { result in
            guard case .success(let url) = result else { return }
            do { try library.importFile(url) } catch { failed = true }
        }
        .alert("Couldn’t import items", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: { Text("Choose Sky-Items-C2SP.json in Files.") }
    }
}
