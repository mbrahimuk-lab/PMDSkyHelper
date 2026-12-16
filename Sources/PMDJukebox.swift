import SwiftUI
import AVFoundation

struct JukeboxTrack: Identifiable, Hashable {
    let id: String
    let title: String
    let url: URL
}

final class PMDJukeboxManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = PMDJukeboxManager()

    @Published var tracks: [JukeboxTrack] = []
    @Published var currentTrack: JukeboxTrack?
    @Published var isPlaying: Bool = false

    private var player: AVAudioPlayer?

    override init() {
        super.init()
        loadBundledTracks()
    }

    func loadBundledTracks() {
        let exts = ["m4a", "mp3", "wav", "aac"]
        var found: [JukeboxTrack] = []

        for ext in exts {
            if let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "Sounds") {
                for url in urls {
                    let rawName = url.deletingPathExtension().lastPathComponent
                    let cleanName = rawName
                        .replacingOccurrences(of: #"^\d+[_-]"#, with: "", options: .regularExpression)
                        .replacingOccurrences(of: "_", with: " ")
                    found.append(JukeboxTrack(id: rawName, title: cleanName, url: url))
                }
            }
        }

        tracks = found.sorted { $0.id < $1.id }
    }

    func play(_ track: JukeboxTrack) {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)

            player = try AVAudioPlayer(contentsOf: track.url)
            player?.delegate = self
            player?.numberOfLoops = -1
            player?.prepareToPlay()
            player?.play()

            currentTrack = track
            isPlaying = true
        } catch {
            print("Jukebox playback error: \(error)")
        }
    }

    func togglePlayPause() {
        guard let player = player else {
            if let first = tracks.first { play(first) }
            return
        }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func stop() {
        player?.stop()
        isPlaying = false
    }

    func nextTrack() {
        guard !tracks.isEmpty else { return }
        if let current = currentTrack, let idx = tracks.firstIndex(of: current) {
            let nextIdx = (idx + 1) % tracks.count
            play(tracks[nextIdx])
        } else if let first = tracks.first {
            play(first)
        }
    }
}

struct MusicBoxItemIcon: View {
    let isPlaying: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.85, green: 0.62, blue: 0.18), Color(red: 0.56, green: 0.34, blue: 0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 28, height: 24)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(red: 1.0, green: 0.88, blue: 0.45), lineWidth: 1.4)
                )

            Image(systemName: isPlaying ? "music.note.list" : "music.note")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

struct SkyJukeboxSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var jukebox = PMDJukeboxManager.shared

    var body: some View {
        NavigationStack {
            ZStack {
                PMDTheme.background(scheme).ignoresSafeArea()

                VStack(spacing: 14) {
                    VStack(spacing: 10) {
                        HStack(spacing: 12) {
                            MusicBoxItemIcon(isPlaying: jukebox.isPlaying)
                                .scaleEffect(1.35)
                                .padding(6)

                            VStack(alignment: .leading, spacing: 3) {
                                Text("SKY JUKEBOX")
                                    .font(.caption2.bold())
                                    .foregroundColor(PMDTheme.gold(scheme))
                                Text(jukebox.currentTrack?.title ?? "Select a Track")
                                    .font(.headline)
                                    .lineLimit(1)
                            }
                            Spacer()
                        }

                        HStack(spacing: 16) {
                            Button {
                                jukebox.togglePlayPause()
                            } label: {
                                Label(jukebox.isPlaying ? "Pause" : "Play", systemImage: jukebox.isPlaying ? "pause.fill" : "play.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(jukebox.tracks.isEmpty)

                            Button {
                                jukebox.nextTrack()
                            } label: {
                                Label("Next", systemImage: "forward.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .disabled(jukebox.tracks.isEmpty)

                            Button(role: .destructive) {
                                jukebox.stop()
                            } label: {
                                Image(systemName: "stop.fill")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)
                            .disabled(!jukebox.isPlaying)
                        }
                    }
                    .pmdCard()
                    .padding(.horizontal)

                    List(jukebox.tracks) { track in
                        Button {
                            jukebox.play(track)
                        } label: {
                            HStack {
                                Image(systemName: jukebox.currentTrack == track && jukebox.isPlaying ? "speaker.wave.2.fill" : "music.note")
                                    .foregroundColor(jukebox.currentTrack == track ? PMDTheme.gold(scheme) : .secondary)
                                Text(track.title)
                                    .foregroundColor(.primary)
                                    .bold(jukebox.currentTrack == track)
                                Spacer()
                                if jukebox.currentTrack == track {
                                    Text(jukebox.isPlaying ? "Playing" : "Paused")
                                        .font(.caption2.bold())
                                        .foregroundColor(PMDTheme.accent(scheme))
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
                .padding(.top)
            }
            .navigationTitle("Music Box")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

