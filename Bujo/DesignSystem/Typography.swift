import SwiftUI
import AppKit

// MARK: - JetBrains Mono helper

public extension Font {
    /// JetBrains Mono at the given point size and weight.
    /// Falls back to the system monospaced font if the font is not bundled yet.
    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .light:  name = "JetBrainsMono-Light"
        case .medium: name = "JetBrainsMono-Medium"
        case .bold:   name = "JetBrainsMono-Bold"
        default:      name = "JetBrainsMono-Regular"
        }
        if NSFont(name: name, size: size) != nil {
            return .custom(name, size: size)
        }
        return .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Type scale

/// Semantic font scale for Bujo. All sizes are in points.
public enum BujoType {
    /// 32pt light  — Pomodoro timer digits
    public static let displayLarge = Font.mono(32, weight: .light)
    /// 20pt regular — section headlines
    public static let displayMed   = Font.mono(20)
    /// 15pt medium  — widget titles, top bar
    public static let titleLarge   = Font.mono(15, weight: .medium)
    /// 13pt regular — body copy
    public static let body         = Font.mono(13)
    /// 13pt medium  — emphasized body
    public static let bodyMed      = Font.mono(13, weight: .medium)
    /// 11pt regular — row labels, form labels
    public static let label        = Font.mono(11)
    /// 10pt regular — timestamps, captions, hint text
    public static let caption      = Font.mono(10)
}
