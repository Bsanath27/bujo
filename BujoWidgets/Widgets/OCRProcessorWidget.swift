import WidgetKit
import SwiftUI
import AppIntents

struct OCRProcessorWidgetView: View {
    var entry: BujoWidgetEntry
    @Environment(\.widgetFamily) var family

    private var theme: WidgetTheme { entry.configuration.theme }
    private var showDetails: Bool { entry.configuration.showDetails }
    private var state: OCRWidgetState? { entry.sharedData.ocrState }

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
                Image(systemName: "doc.viewfinder.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.purple)
                Spacer()
                if showDetails {
                    Text("SCANNER")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                }
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(state?.status ?? "ACTIVE")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                if showDetails {
                    Text("Queue: \(state?.queueCount ?? 2) files")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                Text("Engine: \(state?.engineStatus ?? "Ready")")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
        }
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "doc.viewfinder.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.purple)
                    Text("OCR SCANNING")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                }
                
                Spacer()
                
                Text(state?.currentFile ?? "lecture_05.pdf")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .lineLimit(1)
                
                // Progress Bar
                if showDetails {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(theme.ink.opacity(0.1))
                                .frame(height: 4)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.purple)
                                .frame(width: geo.size.width * CGFloat(state?.progress ?? 0.72), height: 4)
                        }
                    }
                    .frame(height: 4)
                    .padding(.top, 2)
                    
                    Text("\(Int((state?.progress ?? 0.72) * 100))% complete  ·  \(state?.wordCount ?? 842) words")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
            
            Spacer()
            
            if showDetails {
                VStack(alignment: .trailing, spacing: 6) {
                    Text("Confidence")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                    
                    Text(state?.confidence ?? "98.4%")
                        .font(.system(size: 18, weight: .light, design: .monospaced))
                        .foregroundStyle(.purple)
                    
                    Spacer()
                    
                    Text("Lang: \(state?.languages ?? "DE/EN")")
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(theme.inkMute)
                }
            }
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "doc.viewfinder.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.purple)
                    Text("OCR PROCESSOR MODULE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                }
                Spacer()
                Text("Phase 4")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(state?.currentFile ?? "lecture_05.pdf")
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                    if showDetails {
                        Text(state?.syncStatus ?? "Syncing extracted text blocks to Obsidian")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(theme.inkMute)
                    }
                }
                Spacer()
                Text("\(Int((state?.progress ?? 0.72) * 100))%")
                    .font(.system(size: 20, weight: .light, design: .monospaced))
            }
            
            if showDetails {
                Divider()
                
                Text("RECENTLY PROCESSED")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.inkMute)
                
                VStack(alignment: .leading, spacing: 6) {
                    if let docs = state?.recentDocs {
                        ForEach(docs, id: \.name) { doc in
                            recentDocRow(name: doc.name, words: doc.words, status: "Done", time: doc.time)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func recentDocRow(name: String, words: String, status: String, time: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "doc.plaintext")
                .font(.system(size: 11))
                .foregroundStyle(theme.inkMute)
            Text(name)
                .font(.system(size: 11, design: .monospaced))
                .lineLimit(1)
            Spacer()
            Text(words)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute.opacity(0.8))
            Text(time)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(theme.inkMute)
        }
    }
}

struct OCRProcessorWidget: Widget {
    let kind = "OCRProcessor"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: BujoWidgetConfigurationIntent.self,
            provider: BujoWidgetProvider(
                widgetTitle: "OCR Processor",
                widgetIcon: "doc.viewfinder.fill",
                widgetPhase: "Phase 4",
                widgetSubtitle: "Document scanning"
            )
        ) { entry in
            OCRProcessorWidgetView(entry: entry)
                .containerBackground(entry.configuration.theme.bg, for: .widget)
        }
        .configurationDisplayName("OCR Processor")
        .description("Document scanning and text extraction status")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
