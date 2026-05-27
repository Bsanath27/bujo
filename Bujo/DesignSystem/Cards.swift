import SwiftUI

// MARK: - BujoCard

/// Glass-blur card with a hairline border — the universal widget shell.
public struct BujoCard<Content: View>: View {
    @Environment(\.themeTokens) private var theme

    private let cornerRadius: CGFloat
    private let padding:      CGFloat
    private let content:      () -> Content

    public init(
        cornerRadius: CGFloat = 12,
        padding:      CGFloat = 16,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding      = padding
        self.content      = content
    }

    public var body: some View {
        content()
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(theme.highlight)
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(theme.hair, lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

// MARK: - BujoSolidCard

/// Solid (non-blur) card — use when material is visually noisy or unavailable.
public struct BujoSolidCard<Content: View>: View {
    @Environment(\.themeTokens) private var theme
    private let content: () -> Content

    public init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    public var body: some View {
        content()
            .padding(16)
            .background(theme.surface)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(theme.hair, lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - BujoDivider

/// 0.5pt hairline divider in the theme border colour.
public struct BujoDivider: View {
    @Environment(\.themeTokens) private var theme
    public init() {}

    public var body: some View {
        Rectangle()
            .fill(theme.hair)
            .frame(height: 0.5)
    }
}
