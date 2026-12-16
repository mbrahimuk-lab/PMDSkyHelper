import SwiftUI
import UIKit

@MainActor
final class OfflineWikiSyncManager: ObservableObject {
    static let shared = OfflineWikiSyncManager()

    @AppStorage("pmdWikiCacheComplete_v21") var isCacheComplete: Bool = false
    @Published var isSyncing: Bool = false
    @Published var progress: Double = 0.0
    @Published var statusText: String = "Preparing Explorers of Sky Archive..."
    @Published var completedCount: Int = 0
    @Published var totalCount: Int = 0

    private let cacheFolderName = "PMDWikiCacheV21"

    var cacheDirectoryURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent(cacheFolderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func localPortraitURL(for dexID: Int, emotion: String = "Normal") -> URL {
        cacheDirectoryURL.appendingPathComponent(String(format: "portrait_%04d_%@.png", dexID, emotion))
    }

    func localItemSpriteURL(for spriteKey: String) -> URL {
        cacheDirectoryURL.appendingPathComponent("item_\(spriteKey).png")
    }

    func cachedPortrait(for dexID: Int, emotion: String = "Normal") -> UIImage? {
        let url = localPortraitURL(for: dexID, emotion: emotion)
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func cachedItemSprite(for spriteKey: String) -> UIImage? {
        let url = localItemSpriteURL(for: spriteKey)
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func fetchEmotionPortraits(for dexID: Int) async {
        let emotions = ["Happy", "Determined", "Surprised", "Pain"]
        let padded = String(format: "%04d", dexID)
        for emo in emotions {
            let dest = localPortraitURL(for: dexID, emotion: emo)
            if FileManager.default.fileExists(atPath: dest.path) { continue }
            if let url = URL(string: "https://raw.githubusercontent.com/PMDCollab/SpriteCollab/master/portrait/\(padded)/\(emo).png"),
               let (data, resp) = try? await URLSession.shared.data(from: url),
               let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode),
               UIImage(data: data) != nil {
                try? data.write(to: dest, options: .atomic)
            }
        }
        objectWillChange.send()
    }

    func startInitialSyncIfNeeded(force: Bool = false) async {
        if isCacheComplete && !force { return }
        isSyncing = true
        progress = 0.0
        completedCount = 0

        let dexIDs = Array(1...493)
        let itemSprites = PMDWikiDatabase.itemSpriteKeys
        totalCount = dexIDs.count + itemSprites.count
        statusText = "Downloading 493 Pokémon portraits & item sprites..."

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 8
        config.httpMaximumConnectionsPerHost = 12
        let session = URLSession(configuration: config)

        for (key, slug) in itemSprites {
            let dest = localItemSpriteURL(for: key)
            if !FileManager.default.fileExists(atPath: dest.path) || force {
                if let url = URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/\(slug).png"),
                   let (data, resp) = try? await session.data(from: url),
                   let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode),
                   UIImage(data: data) != nil {
                    try? data.write(to: dest, options: .atomic)
                }
            }
            completedCount += 1
            progress = Double(completedCount) / Double(max(totalCount, 1))
            statusText = "Caching item sprite: \(key) (\(completedCount)/\(totalCount))"
        }

        let batchSize = 16
        for startIdx in stride(from: 0, to: dexIDs.count, by: batchSize) {
            let endIdx = min(startIdx + batchSize, dexIDs.count)
            let batch = Array(dexIDs[startIdx..<endIdx])

            await withTaskGroup(of: Void.self) { group in
                for dexID in batch {
                    let dest = localPortraitURL(for: dexID, emotion: "Normal")
                    if FileManager.default.fileExists(atPath: dest.path) && !force { continue }
                    group.addTask {
                        let padded = String(format: "%04d", dexID)
                        guard let url = URL(string: "https://raw.githubusercontent.com/PMDCollab/SpriteCollab/master/portrait/\(padded)/Normal.png") else { return }
                        if let (data, resp) = try? await session.data(from: url),
                           let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode),
                           UIImage(data: data) != nil {
                            try? data.write(to: dest, options: .atomic)
                        }
                    }
                }
            }

            completedCount += batch.count
            progress = Double(completedCount) / Double(max(totalCount, 1))
            statusText = "Caching PMD portraits #\(batch.first ?? 1)–#\(batch.last ?? 493) (\(completedCount)/\(totalCount))"
        }

        statusText = "All 493 Portraits & Item Sprites Cached!"
        try? await Task.sleep(nanoseconds: 300_000_000)
        isCacheComplete = true
        isSyncing = false
    }
}

struct CachedPokemonPortrait: View {
    let dexID: Int
    var emotion: String = "Normal"
    let fallbackSymbol: String
    var size: CGFloat = 52

    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        Group {
            if let uiImg = syncMgr.cachedPortrait(for: dexID, emotion: emotion) ?? syncMgr.cachedPortrait(for: dexID, emotion: "Normal") {
                Image(uiImage: uiImg)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                ZStack {
                    t.background
                    Image(systemName: fallbackSymbol)
                        .font(.system(size: size * 0.42, weight: .bold))
                        .foregroundColor(t.gold)
                }
            }
        }
        .frame(width: size, height: size)
        .background(t.background.opacity(0.65))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(t.gold.opacity(0.75), lineWidth: 1.5)
        )
    }
}

struct CachedItemSpriteView: View {
    let spriteKey: String
    let tintColor: Color
    var size: CGFloat = 44

    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        Group {
            if let uiImg = syncMgr.cachedItemSprite(for: spriteKey) {
                Image(uiImage: uiImg)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .padding(4)
            } else {
                ZStack {
                    Circle().fill(tintColor.opacity(0.22))
                    Image(systemName: PMDWikiDatabase.fallbackIcon(for: spriteKey))
                        .font(.system(size: size * 0.44, weight: .bold))
                        .foregroundColor(tintColor)
                }
                .padding(4)
            }
        }
        .frame(width: size, height: size)
        .background(t.background.opacity(0.7))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(tintColor.opacity(0.6), lineWidth: 1.2)
        )
    }
}

struct FirstLaunchSyncOverlay: View {
    @ObservedObject var syncMgr = OfflineWikiSyncManager.shared
    @ObservedObject var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        ZStack {
            t.background.ignoresSafeArea()

            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(t.accent.opacity(0.18))
                        .frame(width: 112, height: 112)
                    Image(systemName: "gearshape.2.fill")
                        .font(.system(size: 52))
                        .foregroundColor(t.accent)
                }

                VStack(spacing: 6) {
                    Text("EXPLORERS OF SKY ARCHIVE")
                        .font(.caption.bold())
                        .tracking(1.5)
                        .foregroundColor(t.gold)

                    Text("Downloading Full Visual Wiki")
                        .font(.title3.bold())
                        .foregroundColor(t.primaryText)
                        .multilineTextAlignment(.center)

                    Text("Caching all 493 Pokémon portraits and item sprites locally so the entire companion works 100% offline.")
                        .font(.caption)
                        .foregroundColor(t.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }

                VStack(spacing: 10) {
                    ProgressView(value: syncMgr.progress)
                        .progressViewStyle(.linear)
                        .tint(t.accent)
                        .scaleEffect(x: 1, y: 1.8, anchor: .center)

                    HStack {
                        Text(syncMgr.statusText)
                            .font(.caption2.bold())
                            .foregroundColor(t.secondaryText)
                            .lineLimit(1)
                        Spacer()
                        Text("\(Int(syncMgr.progress * 100))%")
                            .font(.caption.monospacedDigit().bold())
                            .foregroundColor(t.gold)
                    }
                }
                .pmdCard()
                .padding(.horizontal, 24)
            }
            .padding()
        }
    }
}
