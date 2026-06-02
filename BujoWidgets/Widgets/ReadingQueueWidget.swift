import WidgetKit
import SwiftUI
import AppIntents

struct ReadingQueueWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: ReadingWidgetState? { entry.sharedData.readingState }

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                smallView
            case .systemMedium:
                mediumView
            case .systemLarge:
                largeView
            @unknown default:
                smallView
            }
        }
        .environment(\.colorScheme, theme.isDark ? .dark : .light)
        .foregroundStyle(theme.ink)
    }

    private var smallView: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: "books.vertical.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.orange)
                Spacer()
                if showDetails {
                    Text("READING")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                }
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 2) {
                Text(state?.currentTitle ?? "Designing UI")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                
                if showDetails {
                    Text("p. \(state?.currentPage ?? 142) / \(state?.totalPages ?? 350)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                Text("\(state?.progressPercent ?? 42)% complete")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(.green)
            }
        }
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(.orange)
                    Text("CURRENT READING")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                }
                
                Spacer()
                
                Text(state?.currentTitle ?? "Designing Interfaces")
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .lineLimit(1)
                
                // Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(theme.ink.opacity(0.1))
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.orange)
                            .frame(width: geo.size.width * CGFloat(Double(state?.progressPercent ?? 42) / 100.0), height: 4)
                    }
                }
                .frame(height: 4)
                .padding(.top, 2)
                
                if showDetails {
                    Text("\(state?.progressPercent ?? 42)%  ·  p. \(state?.currentPage ?? 142)/\(state?.totalPages ?? 350)  ·  \(state?.pagesLeft ?? 208)p left")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                VStack(alignment: .leading, spacing: 5) {
                    Text("UP NEXT")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                        .padding(.bottom, 2)
                    
                    if let next = state?.upNext {
                        ForEach(Array(next.enumerated()), id: \.offset) { index, book in
                            nextBookRow(num: index + 1, title: book)
                        }
                    }
                }
                .frame(width: 120)
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.orange)
                    Text("READING QUEUE SYSTEM")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.orange)
                }
                Spacer()
                if showDetails {
                    Text("Phase 5")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(state?.currentTitle ?? "Designing Interfaces")
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                    if showDetails {
                        Text(state?.daysLeftStr ?? "Est. 12 days left at current velocity")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(theme.inkMute)
                    }
                }
                Spacer()
                Text("\(state?.progressPercent ?? 42)%")
                    .font(.system(size: 20, weight: .light, design: .monospaced))
            }
            
            if showDetails {
                Divider()
                
                Text("NEXT IN QUEUE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                
                VStack(alignment: .leading, spacing: 6) {
                    if let books = state?.queue {
                        ForEach(books, id: \.title) { book in
                            queueBookItem(title: book.title, author: book.author, length: book.length)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func nextBookRow(num: Int, title: String) -> some View {
        HStack(spacing: 6) {
            Text("\(num).")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(theme.inkMute)
            Text(title)
                .font(.system(size: 11, design: .monospaced))
                .lineLimit(1)
        }
    }
    
    private func queueBookItem(title: String, author: String, length: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "book")
                .font(.system(size: 11))
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 11, design: .monospaced))
                    .lineLimit(1)
                Text(author)
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            Spacer()
            Text(length)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute.opacity(0.8))
        }
    }
}

struct ReadingQueueWidget: Widget {
    let kind = "ReadingQueue"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "Reading Queue",
                widgetIcon: "books.vertical.fill",
                widgetPhase: "Phase 5",
                widgetSubtitle: "Reading list progress"
            )
        ) { entry in
            ReadingQueueWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("Reading Queue")
        .description("Track your reading list and progress")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
