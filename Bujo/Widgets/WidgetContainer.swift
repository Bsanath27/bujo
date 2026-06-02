import SwiftUI

// MARK: - WidgetSize

/// Three canonical display sizes every Bujo widget must support.
public enum WidgetSize: String, CaseIterable, Codable {
    /// Compact card — desktop pinned or hero strip.
    case compact    = "compact"
    /// Expanded card — main dashboard grid.
    case expanded   = "expanded"
    /// Full window — detail / analytics view.
    case fullscreen = "fullscreen"
}

// MARK: - BujoWidget protocol

/// Conform to this protocol to build a Bujo widget.
/// Each size variant is a separate computed property returning `AnyView`.
public protocol BujoWidget: View {
    var compactView:    AnyView { get }
    var expandedView:   AnyView { get }
    var fullscreenView: AnyView { get }
}

// MARK: - WidgetContainer

/// Generic shell: wraps any `BujoWidget` with hover controls, size transitions,
/// opacity, and right-click context menu. Used by the dashboard grid.
struct WidgetContainer<W: BujoWidget>: View {
    @Environment(\.themeTokens) private var theme

    let widget: W
    @Binding var size: WidgetSize

    @State private var isHovering = false
    @State private var opacity: Double = 1.0

    var body: some View {
        Group {
            switch size {
            case .compact:    widget.compactView
            case .expanded:   widget.expandedView
            case .fullscreen: widget.fullscreenView
            }
        }
        .animation(
            .spring(response: 0.35, dampingFraction: 0.8),
            value: size
        )
        .opacity(opacity)
        .overlay(alignment: .topTrailing) {
            if isHovering && size != .fullscreen {
                hoverControls
                    .padding(8)
                    .transition(.opacity.animation(.easeOut(duration: 0.3)))
            }
        }
        .onHover { isHovering = $0 }
        .contextMenu { contextMenu }
    }

    // MARK: - Hover controls

    @ViewBuilder
    private var hoverControls: some View {
        HStack(spacing: 4) {
            controlButton(
                icon: size == .compact
                    ? "arrow.up.left.and.arrow.down.right"
                    : "arrow.down.right.and.arrow.up.left"
            ) {
                size = size == .compact ? .expanded : .compact
            }
            controlButton(icon: "arrow.up.backward.and.arrow.down.forward") {
                size = .fullscreen
            }
        }
        .padding(4)
        .background(theme.surface.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay {
            RoundedRectangle(cornerRadius: 6)
                .stroke(theme.hair, lineWidth: 0.5)
        }
    }

    private func controlButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundStyle(theme.inkMute)
                .frame(width: 20, height: 20)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Context menu

    @ViewBuilder
    private var contextMenu: some View {
        Button("Compact")    { size = .compact    }
        Button("Expanded")   { size = .expanded   }
        Button("Fullscreen") { size = .fullscreen }
        Divider()
        Text("Opacity")
        // Full opacity slider via NSMenu is limited; full control in Settings
        Button("50%")  { opacity = 0.5 }
        Button("75%")  { opacity = 0.75 }
        Button("100%") { opacity = 1.0 }
    }
}
