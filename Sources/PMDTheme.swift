import SwiftUI

struct PMDTheme {
    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.055, green: 0.075, blue: 0.15)   // Temporal Tower Midnight
            : Color(red: 0.94, green: 0.90, blue: 0.81)     // Wigglytuff Guild Parchment
    }

    static func cardBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.10, green: 0.14, blue: 0.25)
            : Color(red: 0.985, green: 0.965, blue: 0.91)
    }

    static func cardBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.22, green: 0.74, blue: 0.97).opacity(0.45) // Time Gear Cyan
            : Color(red: 0.55, green: 0.38, blue: 0.20).opacity(0.35) // Guild Wood
    }

    static func accent(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.22, green: 0.78, blue: 0.98)     // Time Gear Glow
            : Color(red: 0.13, green: 0.24, blue: 0.45)     // Guild Navy
    }

    static func gold(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.98, green: 0.80, blue: 0.24)
            : Color(red: 0.76, green: 0.54, blue: 0.08)
    }
}

struct PMDCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(PMDTheme.cardBackground(scheme))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(PMDTheme.cardBorder(scheme), lineWidth: 1.2)
            )
            .shadow(color: Color.black.opacity(scheme == .dark ? 0.25 : 0.06), radius: 5, x: 0, y: 2)
    }
}

extension View {
    func pmdCard() -> some View {
        modifier(PMDCardModifier())
    }
}
