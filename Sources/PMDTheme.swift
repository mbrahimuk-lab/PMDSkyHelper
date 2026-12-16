import SwiftUI

enum PMDAppTheme: String, CaseIterable, Identifiable {
    case timeGear = "Time Gear"
    case guildParchment = "Wigglytuff's Guild"
    case hiddenLand = "Hidden Land"
    case temporalTower = "Temporal Tower"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .timeGear: return "gearshape.2.fill"
        case .guildParchment: return "house.lodge.fill"
        case .hiddenLand: return "leaf.fill"
        case .temporalTower: return "bolt.shield.fill"
        }
    }

    var isLight: Bool { self == .guildParchment }

    var backgroundTop: Color {
        switch self {
        case .timeGear:       return Color(red: 0.03, green: 0.06, blue: 0.14)
        case .guildParchment: return Color(red: 0.96, green: 0.91, blue: 0.80)
        case .hiddenLand:     return Color(red: 0.04, green: 0.11, blue: 0.11)
        case .temporalTower:  return Color(red: 0.06, green: 0.04, blue: 0.14)
        }
    }

    var backgroundBottom: Color {
        switch self {
        case .timeGear:       return Color(red: 0.07, green: 0.15, blue: 0.28)
        case .guildParchment: return Color(red: 0.89, green: 0.81, blue: 0.67)
        case .hiddenLand:     return Color(red: 0.08, green: 0.21, blue: 0.18)
        case .temporalTower:  return Color(red: 0.14, green: 0.09, blue: 0.28)
        }
    }

    var background: Color { backgroundTop }

    var cardBackground: Color {
        switch self {
        case .timeGear:       return Color(red: 0.065, green: 0.115, blue: 0.225).opacity(0.94)
        case .guildParchment: return Color(red: 0.99, green: 0.965, blue: 0.91).opacity(0.96)
        case .hiddenLand:     return Color(red: 0.075, green: 0.175, blue: 0.165).opacity(0.94)
        case .temporalTower:  return Color(red: 0.105, green: 0.08, blue: 0.21).opacity(0.94)
        }
    }

    var innerBezel: Color {
        switch self {
        case .timeGear:       return Color(red: 0.03, green: 0.06, blue: 0.13)
        case .guildParchment: return Color(red: 0.56, green: 0.36, blue: 0.18)
        case .hiddenLand:     return Color(red: 0.04, green: 0.10, blue: 0.09)
        case .temporalTower:  return Color(red: 0.05, green: 0.04, blue: 0.12)
        }
    }

    var cardBorder: Color {
        switch self {
        case .timeGear:       return Color(red: 0.25, green: 0.90, blue: 0.98)
        case .guildParchment: return Color(red: 0.78, green: 0.52, blue: 0.14)
        case .hiddenLand:     return Color(red: 0.32, green: 0.88, blue: 0.66)
        case .temporalTower:  return Color(red: 0.64, green: 0.56, blue: 1.00)
        }
    }

    var accent: Color { cardBorder }

    var gold: Color {
        switch self {
        case .timeGear:       return Color(red: 0.98, green: 0.80, blue: 0.28)
        case .guildParchment: return Color(red: 0.76, green: 0.45, blue: 0.06)
        case .hiddenLand:     return Color(red: 0.96, green: 0.76, blue: 0.30)
        case .temporalTower:  return Color(red: 0.88, green: 0.91, blue: 1.00)
        }
    }

    var primaryText: Color {
        isLight ? Color(red: 0.18, green: 0.12, blue: 0.07) : Color.white
    }

    var secondaryText: Color {
        isLight ? Color(red: 0.44, green: 0.33, blue: 0.22) : Color.white.opacity(0.75)
    }
}

final class PMDThemeManager: ObservableObject {
    static let shared = PMDThemeManager()
    @AppStorage("pmdSelectedTheme") var selectedThemeRaw: String = PMDAppTheme.timeGear.rawValue {
        didSet { objectWillChange.send() }
    }

    var current: PMDAppTheme {
        get { PMDAppTheme(rawValue: selectedThemeRaw) ?? .timeGear }
        set { selectedThemeRaw = newValue.rawValue }
    }
}

struct PMDTheme {
    static var current: PMDAppTheme { PMDThemeManager.shared.current }
    static func background(_ scheme: ColorScheme) -> Color { current.background }
    static func cardBackground(_ scheme: ColorScheme) -> Color { current.cardBackground }
    static func cardBorder(_ scheme: ColorScheme) -> Color { current.cardBorder }
    static func accent(_ scheme: ColorScheme) -> Color { current.accent }
    static func gold(_ scheme: ColorScheme) -> Color { current.gold }
}

// Atmospheric Explorers of Sky Backdrop with glowing Time Gear motes
struct PMDAtmosphericBackground: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        ZStack {
            LinearGradient(colors: [t.backgroundTop, t.backgroundBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            // Subtle decorative Time Gear watermark & floating luminous motes
            GeometryReader { geo in
                Image(systemName: "gearshape.2.fill")
                    .font(.system(size: 240))
                    .foregroundColor(t.accent.opacity(t.isLight ? 0.05 : 0.06))
                    .position(x: geo.size.width * 0.85, y: geo.size.height * 0.18)

                ForEach(0..<14, id: \.self) { i in
                    Circle()
                        .fill(i % 2 == 0 ? t.accent.opacity(0.16) : t.gold.opacity(0.14))
                        .frame(width: CGFloat((i % 3 + 1) * 4), height: CGFloat((i % 3 + 1) * 4))
                        .position(
                            x: CGFloat((i * 73) % max(Int(geo.size.width), 1)),
                            y: CGFloat((i * 137) % max(Int(geo.size.height), 1))
                        )
                }
            }
            .ignoresSafeArea()
        }
    }
}

// Authentic DS-Era Double-Bevel PMD Dialog Box Frame with Corner Rivets
struct PMDDialogBoxModifier: ViewModifier {
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    func body(content: Content) -> some View {
        let t = themeMgr.current
        content
            .padding(14)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(t.cardBackground)

                    // Inner DS border groove
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(t.innerBezel, lineWidth: 3)
                        .padding(2)

                    // Outer metallic gold/cyan trim
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            LinearGradient(
                                colors: [t.gold, t.cardBorder, t.gold.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.8
                        )
                }
            )
            .overlay(alignment: .topLeading) { cornerRivet(t) }
            .overlay(alignment: .topTrailing) { cornerRivet(t) }
            .overlay(alignment: .bottomLeading) { cornerRivet(t) }
            .overlay(alignment: .bottomTrailing) { cornerRivet(t) }
            .foregroundColor(t.primaryText)
            .shadow(color: Color.black.opacity(t.isLight ? 0.12 : 0.42), radius: 7, x: 0, y: 4)
    }

    private func cornerRivet(_ t: PMDAppTheme) -> some View {
        Circle()
            .fill(t.gold)
            .frame(width: 4.5, height: 4.5)
            .padding(5)
    }
}

extension View {
    func pmdCard() -> some View {
        modifier(PMDDialogBoxModifier())
    }
}
