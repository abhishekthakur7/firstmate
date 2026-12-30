import FirstMateReadings

/// Assigns a small integer to each name of a reading, series or app, so that samples need not repeat the names.
final class NameTable {
    private let connection: SQLiteConnection
    private var idsByName: [String: Int] = [:]
    private var namesByID: [Int: String] = [:]
    private var idsByApp: [AppIdentity: Int] = [:]
    private var appsByID: [Int: AppIdentity] = [:]

    init(in connection: SQLiteConnection) throws {
        self.connection = connection
        try connection.execute("CREATE TABLE IF NOT EXISTS name (id INTEGER PRIMARY KEY, name TEXT UNIQUE NOT NULL)")
        try load()
    }

    /// Call this again after a transaction fails, because the IDs assigned during it were not saved, and after names
    /// are deleted.
    func load() throws {
        idsByName = [:]
        namesByID = [:]
        idsByApp = [:]
        appsByID = [:]
        try connection.run("SELECT id, name FROM name") { row in
            idsByName[row.text(1)] = row.integer(0)
            namesByID[row.integer(0)] = row.text(1)
        }
    }

    /// Call `load()` once the transaction ends.
    func delete(except used: Set<Int>) throws {
        for id in namesByID.keys where !used.contains(id) {
            try connection.run("DELETE FROM name WHERE id = ?", binding: [.integer(id)])
        }
    }

    func id(of name: String) throws -> Int {
        if let id = idsByName[name] { return id }
        try connection.run("INSERT INTO name (name) VALUES (?)", binding: [.text(name)])
        let id = connection.lastInsertedID
        idsByName[name] = id
        namesByID[id] = name
        return id
    }

    func id(of app: AppIdentity) throws -> Int {
        if let id = idsByApp[app] { return id }
        let id = try id(of: app.storedName)
        idsByApp[app] = id
        return id
    }

    func name(of id: Int) -> String? { namesByID[id] }

    func app(of id: Int) -> AppIdentity? {
        if let app = appsByID[id] { return app }
        let app = namesByID[id].flatMap(AppIdentity.init(storedName:))
        appsByID[id] = app
        return app
    }
}

extension AppIdentity {
    fileprivate var storedName: String {
        switch self {
        case .macOS: "macOS"
        case .application(let path): "app:" + path
        case .tool(let path): "tool:" + path
        }
    }

    fileprivate init?(storedName: String) {
        if storedName == "macOS" {
            self = .macOS
        } else if storedName.hasPrefix("app:") {
            self = .application(bundlePath: String(storedName.dropFirst("app:".count)))
        } else if storedName.hasPrefix("tool:") {
            self = .tool(executablePath: String(storedName.dropFirst("tool:".count)))
        } else {
            return nil
        }
    }
}
