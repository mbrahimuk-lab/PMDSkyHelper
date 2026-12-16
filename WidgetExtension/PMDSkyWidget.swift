import WidgetKit
import SwiftUI

struct PMDWidgetEntry: TimelineEntry {
    let date: Date
    let teamName: String
    let currentFloor: Int
    let tip: String
}

struct PMDWidgetProvider: TimelineProvider {
    private let tips = [
        "Vile Seed + Sleep Seed makes Primal Dialga a breeze!",
        "Blue Gummis grant +7 IQ to Water-types (and +9 at Spinda's Café).",
        "Carry a Secret Slab or Mystery Part to spawn Mew, Lugia & Darkrai.",
        "Golden Mask (+24%) + Lv.90+ Leader is needed to recruit Kecleon.",
        "Step on Wonder Tiles to cure Screech/Growl stat drops immediately."
    ]

    func placeholder(in context: Context) -> PMDWidgetEntry {
        PMDWidgetEntry(date: Date(), teamName: "Team Poképals", currentFloor: 1, tip: tips[0])
    }

    func getSnapshot(in context: Context, completion: @escaping (PMDWidgetEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PMDWidgetEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> PMDWidgetEntry {
        let defaults = UserDefaults(suiteName: "group.com.pmdhelper.sky") ?? .standard
        let team = defaults.string(forKey: "teamName") ?? "Team Poképals"
        let floor = max(defaults.integer(forKey: "pmdCurrentFloor"), 1)
        let tip = tips[Calendar.current.component(.hour, from: Date()) % tips.count]
        return PMDWidgetEntry(date: Date(), teamName: team, currentFloor: floor, tip: tip)
    }
}

struct PMDSkyWidgetEntryView: View {
    var entry: PMDWidgetProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.08, blue: 0.18), Color(red: 0.08, green: 0.17, blue: 0.32)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "gearshape.2.fill")
                        .foregroundColor(Color(red: 0.25, green: 0.90, blue: 0.98))
                    Text(entry.teamName)
                        .font(.caption.bold())
                        .foregroundColor(Color(red: 0.98, green: 0.80, blue: 0.28))
                        .lineLimit(1)
                    Spacer()
                }

                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text("FLOOR")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundColor(.white.opacity(0.65))
                    Text("B\(entry.currentFloor)F")
                        .font(.system(size: 24, weight: .heavy, design: .monospaced))
                        .foregroundColor(.white)
                }

                if family != .systemSmall {
                    Text(entry.tip)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.88))
                        .lineLimit(2)
                } else {
                    Text("Explorers of Sky")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(red: 0.25, green: 0.90, blue: 0.98))
                }
            }
            .padding(12)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color(red: 0.98, green: 0.80, blue: 0.28).opacity(0.75), lineWidth: 1.5)
                    .padding(4)
            )
        }
        .containerBackground(for: .widget) {
            Color(red: 0.04, green: 0.08, blue: 0.18)
        }
    }
}

@main
struct PMDSkyWidget: Widget {
    let kind: String = "PMDSkyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PMDWidgetProvider()) { entry in
            PMDSkyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PMD Sky Companion")
        .description("Track your live dungeon floor and daily Explorers of Sky tips.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
