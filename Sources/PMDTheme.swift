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
        case .timeGear:       return Color(red: 0.035, green: 0.07, blue: 0.14)
        case .guildParchment: return Color(red: 0.96, green: 0.92, blue: 0.83)
        case .hiddenLand:     return Color(red: 0.035, green: 0.10, blue: 0.095)
        case .temporalTower:  return Color(red: 0.06, green: 0.04, blue: 0.13)
        }
    }

    var backgroundBottom: Color {
        switch self {
        case .timeGear:       return Color(red: 0.055, green: 0.11, blue: 0.20)
        case .guildParchment: return Color(red: 0.91, green: 0.84, blue: 0.72)
        case .hiddenLand:     return Color(red: 0.06, green: 0.16, blue: 0.145)
        case .temporalTower:  return Color(red: 0.11, green: 0.075, blue: 0.22)
        }
    }

    var background: Color { backgroundTop }

    var cardBackground: Color {
        switch self {
        case .timeGear:       return Color(red: 0.09, green: 0.18, blue: 0.28)
        case .guildParchment: return Color(red: 0.995, green: 0.975, blue: 0.93)
        case .hiddenLand:     return Color(red: 0.085, green: 0.20, blue: 0.185)
        case .temporalTower:  return Color(red: 0.13, green: 0.10, blue: 0.25)
        }
    }

    var panelSurface: Color {
        switch self {
        case .timeGear:       return Color(red: 0.125, green: 0.235, blue: 0.355)
        case .guildParchment: return Color(red: 0.92, green: 0.85, blue: 0.73)
        case .hiddenLand:     return Color(red: 0.12, green: 0.26, blue: 0.235)
        case .temporalTower:  return Color(red: 0.18, green: 0.14, blue: 0.33)
        }
    }

    var innerBezel: Color {
        switch self {
        case .timeGear:       return Color(red: 0.045, green: 0.095, blue: 0.175)
        case .guildParchment: return Color(red: 0.62, green: 0.42, blue: 0.20)
        case .hiddenLand:     return Color(red: 0.045, green: 0.12, blue: 0.11)
        case .temporalTower:  return Color(red: 0.07, green: 0.05, blue: 0.16)
        }
    }

    var cardBorder: Color {
        switch self {
        case .timeGear:       return Color(red: 0.48, green: 0.96, blue: 0.84)
        case .guildParchment: return Color(red: 0.14, green: 0.48, blue: 0.44)
        case .hiddenLand:     return Color(red: 0.46, green: 0.94, blue: 0.72)
        case .temporalTower:  return Color(red: 0.70, green: 0.64, blue: 1.00)
        }
    }

    var accent: Color { cardBorder }

    var gold: Color {
        switch self {
        case .timeGear:       return Color(red: 1.0, green: 0.84, blue: 0.35)
        case .guildParchment: return Color(red: 0.74, green: 0.46, blue: 0.05)
        case .hiddenLand:     return Color(red: 0.98, green: 0.82, blue: 0.34)
        case .temporalTower:  return Color(red: 1.0, green: 0.84, blue: 0.42)
        }
    }

    var primaryText: Color {
        isLight ? Color(red: 0.14, green: 0.10, blue: 0.06) : Color.white
    }

    var secondaryText: Color {
        isLight ? Color(red: 0.40, green: 0.31, blue: 0.21) : Color.white.opacity(0.76)
    }

    var inkText: Color {
        isLight ? Color.white : backgroundTop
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

struct PMDActionButtonStyle: ButtonStyle {
    var prominent: Bool = false
    var compact: Bool = false
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    func makeBody(configuration: Configuration) -> some View {
        let t = themeMgr.current
        configuration.label
            .font(compact ? .caption.bold() : .headline.bold())
            .multilineTextAlignment(.center)
            .padding(.horizontal, compact ? 12 : 14)
            .frame(maxWidth: .infinity, minHeight: compact ? 38 : 48)
            .background(
                prominent ? t.gold : t.panelSurface,
                in: RoundedRectangle(cornerRadius: 12)
            )
            .foregroundColor(prominent ? t.inkText : t.primaryText)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(prominent ? t.gold : t.cardBorder.opacity(0.45), lineWidth: prominent ? 0 : 1.1)
            )
            .opacity(configuration.isPressed ? 0.68 : 1.0)
    }
}

struct PMDAtmosphericBackground: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        LinearGradient(
            colors: [t.backgroundTop, t.backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

// High-Contrast Tactile PMD Panel Card (aligned with the Rescue keypad design language)
struct PMDDialogBoxModifier: ViewModifier {
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    func body(content: Content) -> some View {
        let t = themeMgr.current
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(t.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(t.cardBorder.opacity(t.isLight ? 0.35 : 0.32), lineWidth: 1.2)
                    )
            )
            .foregroundColor(t.primaryText)
            .shadow(color: Color.black.opacity(t.isLight ? 0.08 : 0.28), radius: 6, x: 0, y: 3)
    }
}

extension View {
    func pmdCard() -> some View {
        modifier(PMDDialogBoxModifier())
    }
}
