import SwiftUI

extension Color {
    // MARK: - Backgrounds
    /// App-wide background: warm off-white #FAF9F6
    static let dsBackground = Color(hex: "#FAF9F6")
    /// Card / surface background: light sage #E8EAE3
    static let dsSurface = Color(hex: "#E8EAE3")
    /// Elevated card (quote cards): warm tan tint
    static let dsSurfaceSecondary = Color(hex: "#F2EAD8")

    // MARK: - Primary (Sage Green)
    /// Primary sage green: #8FA089
    static let dsPrimary = Color(hex: "#8FA089")
    /// Dark forest green — buttons, active states, writing streak card
    static let dsPrimaryDark = Color(hex: "#3D5244")
    /// Darker shade for pressed states
    static let dsPrimaryDeep = Color(hex: "#2A3B2E")
    /// Light sage for subtle backgrounds / tints
    static let dsPrimaryLight = Color(hex: "#C5D4BF")
    /// Very light mint for chip backgrounds
    static let dsPrimaryXLight = Color(hex: "#E4EDE1")

    // MARK: - Secondary (Warm Tan)
    /// Secondary warm tan: #D4B996
    static let dsSecondary = Color(hex: "#D4B996")
    /// Deeper tan for text on secondary surfaces
    static let dsSecondaryDark = Color(hex: "#A07D50")
    /// Light tan for backgrounds
    static let dsSecondaryLight = Color(hex: "#EDE0CC")

    // MARK: - Tertiary (Muted Sage)
    /// Tertiary muted sage: #E8EAE3
    static let dsTertiary = Color(hex: "#E8EAE3")

    // MARK: - Neutral Scale
    /// Near-black text: #1C1C19
    static let dsTextPrimary = Color(hex: "#1C1C19")
    /// Secondary text / subtitles
    static let dsTextSecondary = Color(hex: "#6B6B62")
    /// Placeholder / disabled text
    static let dsTextTertiary = Color(hex: "#A8A89F")
    /// Divider / border
    static let dsBorder = Color(hex: "#D8D8D0")
    /// Subtle divider
    static let dsBorderSubtle = Color(hex: "#EBEBE5")

    // MARK: - Semantic
    static let dsDanger = Color(hex: "#B83C2C")
    static let dsWarning = Color(hex: "#C98B2A")
    static let dsSuccess = dsPrimaryDark

    // MARK: - Theme Support
    /// Returns appropriate surface color for the active theme
    static func dsSurfaceForTheme(_ theme: AppTheme) -> Color {
        switch theme {
        case .lightSanctuary: return dsSurface
        case .twilightMist: return Color(hex: "#2E3038")
        case .deepStillness: return Color(hex: "#1A1C1E")
        }
    }

    static func dsBackgroundForTheme(_ theme: AppTheme) -> Color {
        switch theme {
        case .lightSanctuary: return dsBackground
        case .twilightMist: return Color(hex: "#23252E")
        case .deepStillness: return Color(hex: "#111214")
        }
    }

    static func dsTextPrimaryForTheme(_ theme: AppTheme) -> Color {
        switch theme {
        case .lightSanctuary: return dsTextPrimary
        case .twilightMist: return Color(hex: "#E8E8E2")
        case .deepStillness: return Color(hex: "#F0F0EA")
        }
    }
}

// MARK: - Hex Init
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch hex.count {
        case 6:
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8:
            (r, g, b, a) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - App Theme
enum AppTheme: String, CaseIterable {
    case lightSanctuary = "Light Sanctuary"
    case twilightMist = "Twilight Mist"
    case deepStillness = "Deep Stillness"

    var swatchColors: [Color] {
        switch self {
        case .lightSanctuary: return [Color(hex: "#3D5244"), Color(hex: "#8FA089")]
        case .twilightMist:   return [Color(hex: "#4A4E5C"), Color(hex: "#7B8A9A")]
        case .deepStillness:  return [Color(hex: "#2A2A2A"), Color(hex: "#C8A96E")]
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .lightSanctuary: return [Color(hex: "#E8EAE3"), Color(hex: "#FAF9F6")]
        case .twilightMist:   return [Color(hex: "#2E3038"), Color(hex: "#3A3D4A")]
        case .deepStillness:  return [Color(hex: "#1A1C1E"), Color(hex: "#2A2A2A")]
        }
    }
}
