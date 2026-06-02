import GRDB

/// Schema version 2: Pomodoro sessions table.
enum V2Migration {
    static func register(to migrator: inout DatabaseMigrator) {
        migrator.registerMigration("v2_pomodoro") { db in
            try db.create(table: "pomodoro_sessions", ifNotExists: true) { t in
                t.column("id",              .text).primaryKey()
                t.column("startedAt",       .datetime).notNull()
                t.column("endedAt",         .datetime)
                t.column("durationSeconds", .integer).notNull().defaults(to: 0)
                t.column("mode",            .text).notNull().defaults(to: "classic")
                t.column("phase",           .text).notNull().defaults(to: "work")
                t.column("completed",       .boolean).notNull().defaults(to: false)
            }
        }
    }
}
