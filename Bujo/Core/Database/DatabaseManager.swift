import Foundation
import GRDB
import OSLog

private let logger = Logger(subsystem: "com.bujo.app", category: "DatabaseManager")

/// Manages the SQLite database. All GRDB access goes through this class.
/// Call `setup()` once during app launch; then use `dbPool` for read/write.
final class DatabaseManager {

    static let shared = DatabaseManager()

    /// The GRDB database pool — safe to use from multiple threads.
    private(set) var dbPool: DatabasePool!

    private init() {}

    // MARK: - Setup

    func setup() throws {
        let url = try databaseURL()
        logger.info("Database: \(url.path(percentEncoded: false))")

        var config = Configuration()
        config.prepareDatabase { db in
            db.trace { logger.debug("SQL | \($0)") }
        }

        dbPool = try DatabasePool(path: url.path(percentEncoded: false), configuration: config)
        try migrate()
        logger.info("Database ready")
    }

    // MARK: - Private

    private func databaseURL() throws -> URL {
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let dir = appSupport.appendingPathComponent("Bujo", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("bujo.sqlite")
    }

    private func migrate() throws {
        var migrator = DatabaseMigrator()
        V1Migration.register(to: &migrator)
        try migrator.migrate(dbPool)
    }
}
