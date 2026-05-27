import GRDB

/// Schema version 1: settings key-value store.
/// Tables for habits, pomodoro, etc. are added in Phase 2–5 migrations.
enum V1Migration {
    static func register(to migrator: inout DatabaseMigrator) {
        migrator.registerMigration("v1_settings") { db in
            try db.create(table: "settings", ifNotExists: true) { t in
                t.column("key",   .text).primaryKey()
                t.column("value", .text).notNull()
            }
        }
    }
}
