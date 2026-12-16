import WidgetKit
import SwiftUI

struct PMDLoreCard: Identifiable {
    let id: Int
    let badge: String
    let icon: String
    let title: String
    let body: String
}

struct PMDWidgetEntry: TimelineEntry {
    let date: Date
    let primaryCard: PMDLoreCard
    let secondaryCard: PMDLoreCard
}

struct PMDWidgetProvider: TimelineProvider {
    static let cards: [PMDLoreCard] = [
        // IQ Mechanics & Why It Matters
        PMDLoreCard(
            id: 1,
            badge: "IQ MECHANICS",
            icon: "brain.head.profile",
            title: "How IQ Points & Stars Work",
            body: "Every 100 IQ adds ½★ (max 999 IQ = Max ★). Feeding matching-type Gummis gives +7 IQ (+9 to +12 at Spinda's Café), unlocking passive AI traits."
        ),
        PMDLoreCard(
            id: 2,
            badge: "IQ BREAKPOINT",
            icon: "map.fill",
            title: "Map Surveyor & Stair Sensor",
            body: "At 300–600 IQ (Groups A, B, D, G, H), your leader reveals the entire floor layout and stair direction immediately upon entering every floor."
        ),
        PMDLoreCard(
            id: 3,
            badge: "IQ BREAKPOINT",
            icon: "shield.lefthalf.filled",
            title: "Brick-Tough & Trap Seer",
            body: "Brick-Tough (330 IQ, Groups E/H) grants +10 permanent Max HP. Trap Seer (350 IQ, Groups D/G) stops teammates from triggering hidden floor traps."
        ),
        PMDLoreCard(
            id: 4,
            badge: "IQ SYNERGY",
            icon: "bolt.fill",
            title: "Concentrator & PP Saver",
            body: "Concentrator boosts move accuracy while lowering evasion; PP Saver gives a chance to use moves without consuming PP—vital for 99F dungeons."
        ),
        // Lore & Hidden Missions
        PMDLoreCard(
            id: 5,
            badge: "LORE & SECRETS",
            icon: "sparkles",
            title: "Secret Slab & Mystery Part",
            body: "Carrying either item in your bag causes Mew (Mystery Jungle), Celebi (Mystifying Forest), Lugia (Surrounded Sea), and Darkrai to spawn on specific floors."
        ),
        PMDLoreCard(
            id: 6,
            badge: "LORE SECRET",
            icon: "clock.arrow.circlepath",
            title: "The Future of Darkness",
            body: "In Special Episode 5, Arceus spares Grovyle, Dusknoir, and Shiny Celebi after Dialga's restoration—allowing their future timeline to live on."
        ),
        PMDLoreCard(
            id: 7,
            badge: "SECRET MISSIONS",
            icon: "envelope.badge.fill",
            title: "The Seven Treasures",
            body: "Challenge Letters from Spinda's Café bottles unlock 7 legendary guardians (Kyogre, Groudon, Rayquaza, Articuno, Giratina, Mewtwo, Heatran) & +15% recruit instruments."
        ),
        PMDLoreCard(
            id: 8,
            badge: "SECRET MECHANIC",
            icon: "crown.fill",
            title: "Recruiting Kecleon (-33.9%)",
            body: "Kecleon has a -33.9% base recruit rate. Only a Lv. 90+ leader (+24%) holding a Golden Mask or Amber Tear (+24%) with Fast Friend (+1%) reaches 15.1% odds."
        ),
        PMDLoreCard(
            id: 9,
            badge: "COMBAT LORE",
            icon: "flame.fill",
            title: "PMD Type Multipliers",
            body: "Unlike mainline Pokémon, Super Effective deals 1.4× (1.96× dual), Not Very Effective deals 0.7×, and Ghost/Ground/Electric immunities still deal 0.5× damage."
        ),
        PMDLoreCard(
            id: 10,
            badge: "CAFÉ SECRET",
            icon: "cup.and.saucer.fill",
            title: "Spinda's Café Jackpot Drinks",
            body: "Blending Gummis at Spinda's Café doesn't just boost IQ—Miracle/Jackpot drinks permanently raise HP, Atk, Sp. Atk, Def, or Sp. Def and unlock hidden dungeons."
        )
    ]

    func placeholder(in context: Context) -> PMDWidgetEntry {
        PMDWidgetEntry(date: Date(), primaryCard: Self.cards[0], secondaryCard: Self.cards[4])
    }

    func getSnapshot(in context: Context, completion: @escaping (PMDWidgetEntry) -> Void) {
        completion(buildEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PMDWidgetEntry>) -> Void) {
        var entries: [PMDWidgetEntry] = []
        let now = Date()
        for hourOffset in 0..<6 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: hourOffset * 30, to: now) ?? now
            entries.append(buildEntry(for: entryDate))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func buildEntry(for date: Date) -> PMDWidgetEntry {
        let slot = Int(date.timeIntervalSince1970 / 1800)
        let idx1 = abs(slot) % Self.cards.count
        let idx2 = (idx1 + 4) % Self.cards.count
        return PMDWidgetEntry(date: date, primaryCard: Self.cards[idx1], secondaryCard: Self.cards[idx2])
    }
}

struct PMDDialogCardView: View {
    let card: PMDLoreCard
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 6) {
            HStack(spacing: 5) {
                Image(systemName: card.icon)
                    .font(.system(size: compact ? 10 : 12, weight: .bold))
                    .foregroundColor(Color(red: 0.25, green: 0.90, blue: 0.98))
                Text(card.badge)
                    .font(.system(size: compact ? 9 : 10, weight: .heavy))
                    .tracking(0.8)
                    .foregroundColor(Color(red: 0.98, green: 0.80, blue: 0.28))
                Spacer()
            }

            Text(card.title)
                .font(compact ? .caption.bold() : .subheadline.bold())
                .foregroundColor(.white)
                .lineLimit(compact ? 2 : 1)

            Text(card.body)
                .font(compact ? .system(size: 10) : .caption2)
                .foregroundColor(.white.opacity(0.86))
                .lineLimit(compact ? 4 : 4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct PMDSkyWidgetEntryView: View {
    var entry: PMDWidgetProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.035, green: 0.07, blue: 0.16), Color(red: 0.075, green: 0.16, blue: 0.30)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Group {
                if family == .systemLarge {
                    VStack(alignment: .leading, spacing: 10) {
                        PMDDialogCardView(card: entry.primaryCard, compact: false)
                        Divider().background(Color(red: 0.98, green: 0.80, blue: 0.28).opacity(0.4))
                        PMDDialogCardView(card: entry.secondaryCard, compact: false)
                    }
                } else {
                    PMDDialogCardView(card: entry.primaryCard, compact: family == .systemSmall)
                }
            }
            .padding(12)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color(red: 0.98, green: 0.80, blue: 0.28),
                                Color(red: 0.25, green: 0.90, blue: 0.98),
                                Color(red: 0.98, green: 0.80, blue: 0.28)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.6
                    )
                    .padding(4)
            )
        }
        .modifier(WidgetContainerBackgroundModifier())
    }
}

@main
struct PMDSkyWidget: Widget {
    let kind: String = "PMDSkyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PMDWidgetProvider()) { entry in
            PMDSkyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PMD Sky Lore & IQ Guide")
        .description("Rotating Explorers of Sky IQ mechanics, hidden mission secrets, and combat lore.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct WidgetContainerBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) {
                Color(red: 0.035, green: 0.07, blue: 0.16)
            }
        } else {
            content.background(Color(red: 0.035, green: 0.07, blue: 0.16))
        }
    }
}
