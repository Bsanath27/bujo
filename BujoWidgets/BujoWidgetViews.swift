import SwiftUI
import WidgetKit

// MARK: - Widget Entry View

/// Shared view used by every Bujo widget. Adapts layout to the widget family.
/// Uses system monospaced fonts to echo the main app's JetBrains Mono aesthetic.
struct BujoWidgetEntryView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .systemLarge:
            largeView
        default:
            smallView
        }
    }

    // MARK: - Small

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: entry.widgetIcon)
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(.secondary)

            Spacer()

            Text(entry.widgetTitle)
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            Text(entry.widgetPhase)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.tertiary)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Medium

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: entry.widgetIcon)
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(.secondary)

                Spacer()

                Text(entry.widgetTitle)
                    .font(.system(size: 15, weight: .medium, design: .monospaced))
                    .foregroundStyle(.primary)

                Text(entry.widgetSubtitle)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text(entry.widgetPhase)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(.quaternary)
                    .clipShape(RoundedRectangle(cornerRadius: 4))

                Spacer()

                Text("b.")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(.quaternary)
            }
        }
    }

    // MARK: - Large

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: entry.widgetIcon)
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(.secondary)

                Spacer()

                Text(entry.widgetPhase)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.quaternary)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }

            Text(entry.widgetTitle)
                .font(.system(size: 17, weight: .medium, design: .monospaced))
                .foregroundStyle(.primary)

            Text(entry.widgetSubtitle)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(.secondary)

            Divider()
                .padding(.vertical, 4)

            Text("Widget data coming soon")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)

            Spacer()

            HStack {
                Text("b.")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.quaternary)
                Spacer()
                Text(entry.date, style: .time)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.quaternary)
            }
        }
    }
}
