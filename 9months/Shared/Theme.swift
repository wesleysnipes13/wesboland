import SwiftUI

// MARK: - Palette

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    static let nmBackground = Color(hex: 0x0B1018)
    static let nmSurface = Color(hex: 0x151C27)
    static let nmSurfaceHigh = Color(hex: 0x1D2634)
    static let nmStroke = Color(hex: 0x283346)
    static let nmTextPrimary = Color.white
    static let nmTextSecondary = Color(hex: 0x9AA6B6)
    static let nmTextTertiary = Color(hex: 0x667285)
    static let nmSuccess = Color(hex: 0x5FD3A0)
    static let nmWarning = Color(hex: 0xFFB35C)
    static let nmDanger = Color(hex: 0xFF6B6B)
}

// MARK: - Accent themes

enum AccentTheme: String, CaseIterable, Codable, Identifiable {
    case sky, mint, peach, lilac, gold

    var id: String { rawValue }

    var name: String {
        switch self {
        case .sky: return "Sky"
        case .mint: return "Mint"
        case .peach: return "Peach"
        case .lilac: return "Lilac"
        case .gold: return "Gold"
        }
    }

    /// The main accent fill.
    var color: Color {
        switch self {
        case .sky: return Color(hex: 0x7AB8FF)
        case .mint: return Color(hex: 0x6EE7B7)
        case .peach: return Color(hex: 0xFFB59A)
        case .lilac: return Color(hex: 0xC4B5FD)
        case .gold: return Color(hex: 0xFFD27A)
        }
    }

    /// Dark ink used for text that sits on top of the accent fill.
    var ink: Color {
        switch self {
        case .sky: return Color(hex: 0x0A2540)
        case .mint: return Color(hex: 0x053B2A)
        case .peach: return Color(hex: 0x4A1E0E)
        case .lilac: return Color(hex: 0x2A1B5C)
        case .gold: return Color(hex: 0x4A3300)
        }
    }

    /// A deeper shade for gradients and pills on the accent fill.
    var deep: Color {
        switch self {
        case .sky: return Color(hex: 0x4F94E8)
        case .mint: return Color(hex: 0x34C08C)
        case .peach: return Color(hex: 0xF08A68)
        case .lilac: return Color(hex: 0x9A84F0)
        case .gold: return Color(hex: 0xF0B43C)
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: [color, deep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - Environment

private struct ThemeKey: EnvironmentKey {
    static let defaultValue: AccentTheme = .sky
}

extension EnvironmentValues {
    var nmTheme: AccentTheme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

// MARK: - Typography helpers

extension Font {
    static func nmNumber(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
