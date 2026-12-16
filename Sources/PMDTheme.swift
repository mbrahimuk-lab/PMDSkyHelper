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

    var isLight: Bool {
        self == .guildParchment
    }

    var background: Color {
        switch self {
        case .timeGear:       return Color(red: 0.045, green: 0.075, blue: 0.16)
        case .guildParchment: return Color(red: 0.955, green: 0.925, blue: 0.855)
        case .hiddenLand:     return Color(red: 0.055, green: 0.135, blue: 0.125)
        case .temporalTower:  return Color(red: 0.075, green: 0.055, blue: 0.155)
        }
    }

    var cardBackground: Color {
        switch self {
        case .timeGear:       return Color(red: 0.085, green: 0.135, blue: 0.255)
        case .guildParchment: return Color(red: 0.99, green: 0.975, blue: 0.935)
        case .hiddenLand:     return Color(red: 0.095, green: 0.205, blue: 0.19)
        case .temporalTower:  return Color(red: 0.125, green: 0.095, blue: 0.24)
        }
    }

    var cardBorder: Color {
        switch self {
        case .timeGear:       return Color(red: 0.22, green: 0.88, blue: 0.96).opacity(0.45)
        case .guildParchment: return Color(red: 0.62, green: 0.36, blue: 0.20).opacity(0.35)
        case .hiddenLand:     return Color(red: 0.28, green: 0.82, blue: 0.62).opacity(0.45)
        case .temporalTower:  return Color(red: 0.56, green: 0.48, blue: 1.00).opacity(0.45)
        }
    }

    var accent: Color {
        switch self {
        case .timeGear:       return Color(red: 0.22, green: 0.89, blue: 0.97)
        case .guildParchment: return Color(red: 0.72, green: 0.32, blue: 0.20)
        case .hiddenLand:     return Color(red: 0.28, green: 0.84, blue: 0.63)
        case .temporalTower:  return Color(red: 0.60, green: 0.52, blue: 1.00)
        }
    }

    var gold: Color {
        switch self {
        case .timeGear:       return Color(red: 0.96, green: 0.78, blue: 0.26)
        case .guildParchment: return Color(red: 0.78, green: 0.52, blue: 0.08)
        case .hiddenLand:     return Color(red: 0.95, green: 0.74, blue: 0.28)
        case .temporalTower:  return Color(red: 0.84, green: 0.88, blue: 0.98)
        }
    }

    var primaryText: Color {
        isLight ? Color(red: 0.18, green: 0.13, blue: 0.09) : Color.white
    }

    var secondaryText: Color {
        isLight ? Color(red: 0.42, green: 0.34, blue: 0.26) : Color.white.opacity(0.72)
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

struct PMDCardModifier: ViewModifier {
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    func body(content: Content) -> some View {
        let t = themeMgr.current
        content
            .padding(14)
            .background(t.cardBackground)
            .foregroundColor(t.primaryText)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        LinearGradient(
                            colors: [t.gold.opacity(0.65), t.cardBorder, t.accent.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.4
                    )
            )
            .shadow(color: Color.black.opacity(t.isLight ? 0.07 : 0.32), radius: 6, x: 0, y: 3)
    }
}

extension View {
    func pmdCard() -> some View {
        modifier(PMDCardModifier())
    }
}
