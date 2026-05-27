import SwiftUI

// MARK: - Theme

/// Available application themes.
public enum Theme: String, CaseIterable, Identifiable {
    case paper      = "paper"
    case warmPaper  = "warm-paper"
    case pureDark   = "pure-dark"
    case warmDark   = "warm-dark"
    case oledBlack  = "oled"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .paper:      return "Paper"
        case .warmPaper:  return "Warm Paper"
        case .pureDark:   return "Pure Dark"
        case .warmDark:   return "Warm Dark"
        case .oledBlack:  return "OLED Black"
        }
    }

    public var isDark: Bool {
        switch self {
        case .paper, .warmPaper: return false
        case .pureDark, .warmDark, .oledBlack: return true
        }
    }

    /// Token set for this theme.
    public var tokens: ThemeTokens { ThemeTokens(theme: self) }
}

// MARK: - ThemeTokens

/// Semantic color tokens. Exact values from the Bujo.app mockup.
public struct ThemeTokens {
    // Backgrounds
    public let bg:         Color
    public let bgDeep:     Color
    public let surface:    Color
    public let surface2:   Color
    // Ink
    public let ink:        Color
    public let inkMute:    Color
    public let inkFaint:   Color
    public let inkGhost:   Color
    // Borders
    public let hair:       Color
    public let hairStrong: Color
    // Special
    public let highlight:  Color
    public let shade:      Color

    public init(theme: Theme) {
        switch theme {

        case .paper:
            bg         = Color(hex: "#F5F2EC")
            bgDeep     = Color(hex: "#ECE7DC")
            surface    = Color(hex: "#FAF7F1")
            surface2   = Color(hex: "#F2EEE5")
            ink        = Color(hex: "#1A1814")
            inkMute    = Color(hex: "#1A1814").opacity(0.55)
            inkFaint   = Color(hex: "#1A1814").opacity(0.32)
            inkGhost   = Color(hex: "#1A1814").opacity(0.14)
            hair       = Color.black.opacity(0.08)
            hairStrong = Color.black.opacity(0.16)
            highlight  = Color.white.opacity(0.55)
            shade      = Color.black.opacity(0.04)

        case .warmPaper:
            bg         = Color(hex: "#EFE8DA")
            bgDeep     = Color(hex: "#E5DCC8")
            surface    = Color(hex: "#F4EFE3")
            surface2   = Color(hex: "#EBE3D1")
            ink        = Color(hex: "#3D2817")
            inkMute    = Color(hex: "#3D2817").opacity(0.58)
            inkFaint   = Color(hex: "#3D2817").opacity(0.34)
            inkGhost   = Color(hex: "#3D2817").opacity(0.14)
            hair       = Color(hex: "#3D2817").opacity(0.10)
            hairStrong = Color(hex: "#3D2817").opacity(0.20)
            highlight  = Color(hex: "#FFFAEB").opacity(0.55)
            shade      = Color(hex: "#3D2817").opacity(0.05)

        case .pureDark:
            bg         = Color(hex: "#0A0A0A")
            bgDeep     = Color(hex: "#050505")
            surface    = Color(hex: "#131313")
            surface2   = Color(hex: "#181818")
            ink        = Color.white
            inkMute    = Color.white.opacity(0.55)
            inkFaint   = Color.white.opacity(0.32)
            inkGhost   = Color.white.opacity(0.14)
            hair       = Color.white.opacity(0.10)
            hairStrong = Color.white.opacity(0.20)
            highlight  = Color.white.opacity(0.04)
            shade      = Color.black.opacity(0.40)

        case .warmDark:
            bg         = Color(hex: "#1A1614")
            bgDeep     = Color(hex: "#110E0C")
            surface    = Color(hex: "#221D1A")
            surface2   = Color(hex: "#2A2521")
            ink        = Color(hex: "#E8DFC9")
            inkMute    = Color(hex: "#E8DFC9").opacity(0.55)
            inkFaint   = Color(hex: "#E8DFC9").opacity(0.32)
            inkGhost   = Color(hex: "#E8DFC9").opacity(0.14)
            hair       = Color(hex: "#E8DFC9").opacity(0.10)
            hairStrong = Color(hex: "#E8DFC9").opacity(0.22)
            highlight  = Color(hex: "#E8DFC9").opacity(0.04)
            shade      = Color.black.opacity(0.35)

        case .oledBlack:
            bg         = Color.black
            bgDeep     = Color.black
            surface    = Color(hex: "#0A0A0A")
            surface2   = Color(hex: "#111111")
            ink        = Color(hex: "#B8B0A0")
            inkMute    = Color(hex: "#B8B0A0").opacity(0.55)
            inkFaint   = Color(hex: "#B8B0A0").opacity(0.32)
            inkGhost   = Color(hex: "#B8B0A0").opacity(0.14)
            hair       = Color(hex: "#B8B0A0").opacity(0.10)
            hairStrong = Color(hex: "#B8B0A0").opacity(0.22)
            highlight  = Color(hex: "#B8B0A0").opacity(0.03)
            shade      = Color.black.opacity(0.60)
        }
    }
}

// MARK: - Color + hex init

public extension Color {
    /// Create a Color from a CSS hex string: "#RRGGBB" or "#RGB".
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        let r, g, b: Double
        switch hex.count {
        case 3:
            r = Double((rgb >> 8)  & 0xF) / 15
            g = Double((rgb >> 4)  & 0xF) / 15
            b = Double( rgb        & 0xF) / 15
        default: // 6
            r = Double((rgb >> 16) & 0xFF) / 255
            g = Double((rgb >>  8) & 0xFF) / 255
            b = Double( rgb        & 0xFF) / 255
        }
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Environment

private struct ThemeTokensKey: EnvironmentKey {
    static let defaultValue = ThemeTokens(theme: .paper)
}

public extension EnvironmentValues {
    var themeTokens: ThemeTokens {
        get { self[ThemeTokensKey.self] }
        set { self[ThemeTokensKey.self] = newValue }
    }
}

// MARK: - View helper

public extension View {
    /// Inject a Bujo theme into this view subtree.
    func bujoTheme(_ theme: Theme) -> some View {
        environment(\.themeTokens, theme.tokens)
            .preferredColorScheme(theme.isDark ? .dark : .light)
    }
}
