import Foundation
import WidgetKit
import OSLog

@MainActor
public final class WidgetDataExporter {
    public static let shared = WidgetDataExporter()
    private let logger = Logger(subsystem: "com.bujo.app", category: "WidgetDataExporter")
    
    private let widgetBundleID = "com.bujo.app.widgets"
    
    private init() {}
    
    /// The local sandbox container path for the widget extension.
    /// Because the main app is currently unsandboxed, it can write to this directory.
    private var widgetContainerURL: URL? {
        let fileManager = FileManager.default
        let libraryURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first!
        let containerURL = libraryURL.appendingPathComponent("Containers/\(widgetBundleID)/Data/Documents")
        
        // Ensure the directory exists
        if !fileManager.fileExists(atPath: containerURL.path) {
            do {
                try fileManager.createDirectory(at: containerURL, withIntermediateDirectories: true)
            } catch {
                logger.error("Failed to create widget container directory: \(error.localizedDescription)")
                return nil
            }
        }
        return containerURL
    }
    
    /// Serializes the provided data and writes it to the widget container.
    /// Then forces WidgetKit to reload timelines to update the UI.
    public func exportData(_ data: SharedWidgetData) {
        guard let containerURL = widgetContainerURL else {
            logger.error("Widget container URL not found.")
            return
        }
        
        let fileURL = containerURL.appendingPathComponent("BujoWidgetData.json")
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let jsonData = try encoder.encode(data)
            try jsonData.write(to: fileURL, options: .atomic)
            logger.info("Successfully exported widget data to \(fileURL.path)")
            
            // Tell WidgetKit to reload timelines
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            logger.error("Failed to export widget data: \(error.localizedDescription)")
        }
    }
}
