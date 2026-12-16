import SwiftUI
import UIKit

@MainActor
final class OfflineWikiSyncManager: ObservableObject {
    static let shared = OfflineWikiSyncManager()

    @AppStorage("pmdWikiCacheComplete_v1") var isCacheComplete: Bool = false
    @Published var isSyncing: Bool = false
    @Published var progress: Double = 0.0
    @Published var statusText: String = "Preparing Explorers of Sky Archive..."
    @Published var completedCount: Int = 0
    @Published var totalCount: Int = 0

    private let cacheFolderName = "PMDWikiCache"

    var cacheDirectoryURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent(cacheFolderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func localImageURL(for dexID: Int) -> URL {
        cacheDirectoryURL.appendingPathComponent(String(format: "portrait_%04d.png", dexID))
    }

    func cachedPortrait(for dexID: Int) -> UIImage? {
        let url = localImageURL(for: dexID)
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return UIImage(data: data)
    }

    func startInitialSyncIfNeeded(force: Bool = false) async {
        if isCacheComplete && !force { return }
        isSyncing = true
        progress = 0.0
        completedCount = 0

        let entries = PMDWikiDatabase.allSpriteDexIDs
        totalCount = entries.count + 1
        statusText = "Saving offline Explorers of Sky encyclopedia..."

        // 1. Write structured offline JSON snapshot to disk
        if let jsonData = try? JSONEncoder().encode(PMDWikiDatabase.snapshot) {
            let dbURL = cacheDirectoryURL.appendingPathComponent("pmd_sky_wiki.json")
            try? jsonData.write(to: dbURL, options: .atomic)
        }
        completedCount = 1
        progress = Double(completedCount) / Double(max(totalCount, 1))

        // 2. Download & cache PMDCollab portraits locally for offline viewing
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = 8
        sessionConfig.timeoutIntervalForResource = 12
        let session = URLSession(configuration: sessionConfig)

        for (dexID, name) in entries {
            let dest = localImageURL(for: dexID)
            statusText = "Caching \(name) portrait (\(completedCount)/\(totalCount))..."

            if !FileManager.default.fileExists(atPath: dest.path) || force {
                let padded = String(format: "%04d", dexID)
                if let url = URL(string: "https://raw.githubusercontent.com/PMDCollab/SpriteCollab/master/portrait/\(padded)/Normal.png") {
                    if let (data, resp) = try? await session.data(from: url),
                       let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode),
                       UIImage(data: data) != nil {
                        try? data.write(to: dest, options: .atomic)
                    }
                }
            }

            completedCount += 1
            progress = Double(completedCount) / Double(max(totalCount, 1))
        }

        statusText = "Offline Archive Ready!"
        try? await Task.sleep(nanoseconds: 350_000_000)
        isCacheComplete = true
        isSyncing = false
    }
}

struct CachedPokemonPortrait: View {
    let dexID: Int
    let fallbackSymbol: String
    var size: CGFloat = 52

    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        Group {
            if let uiImg = syncMgr.cachedPortrait(for: dexID) {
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

                    Text("Preparing Offline Wiki & Portraits")
                        .font(.title3.bold())
                        .foregroundColor(t.primaryText)
                        .multilineTextAlignment(.center)

                    Text("Downloading Pokémon portraits and caching the full PMD database so everything works 100% offline.")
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
