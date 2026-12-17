import SwiftUI
import UIKit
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
    @Published private(set) var statusMessage: String?
    @Published private(set) var statusIsError: Bool = false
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

    func importAndReport(_ url: URL) {
        do {
            try importFile(url)
            statusIsError = false
            statusMessage = "Imported \(entries.count) items and \(sprites.count) sprites offline."
        } catch {
            statusIsError = true
            statusMessage = "Couldn’t import \(url.lastPathComponent): \(error.localizedDescription)"
        }
    }

    private func readFileData(from url: URL) throws -> Data {
        do {
            return try Data(contentsOf: url)
        } catch {
            var coordError: NSError?
            var readResult: Result<Data, Error>?
            let coordinator = NSFileCoordinator()
            coordinator.coordinate(readingItemAt: url, options: .withoutChanges, error: &coordError) { coordURL in
                readResult = Result { try Data(contentsOf: coordURL) }
            }
            if let coordError { throw coordError }
            if let readResult { return try readResult.get() }
            throw error
        }
    }

    func importFile(_ url: URL) throws {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let data = try readFileData(from: url)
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

struct SkyDocumentPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: [.json, .plainText, .data],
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
            if let url = urls.first {
                onPick(url)
            } else {
                onCancel()
            }
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            onCancel()
        }
    }
}

struct ItemImportButton: View {
    @ObservedObject var library: SkyItemLibrary
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    let onImportTap: () -> Void

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 8) {
            Button(action: onImportTap) {
                Label(library.entries.isEmpty ? "Import Sky items from Files" :
                    "\(library.entries.count) game items offline · Replace", systemImage: "square.and.arrow.down")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: library.entries.isEmpty, compact: true))

            if let msg = library.statusMessage {
                Text(msg)
                    .font(.caption.bold())
                    .foregroundColor(library.statusIsError ? .red : t.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(t.cardBackground, in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}