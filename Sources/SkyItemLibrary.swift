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
        let data = try Data(contentsOf: url)
        guard data.count <= 2_000_000 else {
            throw NSError(domain: "SkyItemLibrary", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "File is too large (\(data.count) bytes)."])
        }
        try load(data, persist: true)
    }

    private func load(_ data: Data, persist: Bool) throws {
        let pack = try JSONDecoder().decode(SkyLibrary.self, from: data)
        guard !pack.items.isEmpty, pack.items.count <= 1400,
              Set(pack.items.map(\.id)).count == pack.items.count,
              pack.icons.count <= 1024 else {
            throw NSError(domain: "SkyItemLibrary", code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Invalid item or icon count (\(pack.items.count) items, \(pack.icons.count) icons)."])
        }
        var images = [String: UIImage]()
        for (key, bytes) in pack.icons {
            guard bytes.count <= 4096, let image = UIImage(data: bytes) else {
                throw NSError(domain: "SkyItemLibrary", code: 3,
                    userInfo: [NSLocalizedDescriptionKey: "Icon '\(key)' could not be decoded (\(bytes.count) bytes)."])
            }
            let w = image.cgImage?.width ?? Int(image.size.width)
            let h = image.cgImage?.height ?? Int(image.size.height)
            guard w == 16 && h == 16 else {
                throw NSError(domain: "SkyItemLibrary", code: 4,
                    userInfo: [NSLocalizedDescriptionKey: "Icon '\(key)' has unexpected size \(w)x\(h)."])
            }
            images[key] = image
        }
        var aliases = [String: String]()
        let articles = try pack.items.map { row -> WikiItemEntry in
            guard images[row.icon] != nil else {
                throw NSError(domain: "SkyItemLibrary", code: 5,
                    userInfo: [NSLocalizedDescriptionKey: "Item '\(row.name)' references missing icon '\(row.icon)'."])
            }
            guard (0...1399).contains(row.id) else {
                throw NSError(domain: "SkyItemLibrary", code: 6,
                    userInfo: [NSLocalizedDescriptionKey: "Item '\(row.name)' has out-of-range id \(row.id)."])
            }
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
    @State private var errorMessage: String?

    var body: some View {
        Button { choosing = true } label: {
            Label(library.entries.isEmpty ? "Import Sky items from Files" :
                "\(library.entries.count) game items offline · Replace", systemImage: "square.and.arrow.down")
        }
        .fileImporter(isPresented: $choosing, allowedContentTypes: [.json]) { result in
            switch result {
            case .failure(let error):
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    errorMessage = error.localizedDescription
                }
            case .success(let url):
                do {
                    try library.importFile(url)
                } catch {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
        .alert("Couldn’t import items", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "Choose Sky-Items-C2SP.json in Files.")
        }
    }
}