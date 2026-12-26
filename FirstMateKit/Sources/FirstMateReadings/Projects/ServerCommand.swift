import Foundation

public struct ServerCommand: Sendable {
    /// Starts with the program itself, as it was typed.
    public let arguments: [String]

    /// - Parameter arguments: As read from the process's memory. A process that overwrites its arguments with a
    ///   title can lose track of where they end. Environment variables, which may be secret, then follow, so
    ///   everything from the first variable on is dropped.
    public init(arguments: [String]) {
        self.arguments = Array(arguments.prefix { !Self.isVariable($0) })
    }

    private static func isVariable(_ argument: String) -> Bool {
        guard let end = argument.firstIndex(of: "="), end > argument.startIndex else { return false }
        return argument[..<end].allSatisfy { $0 == "_" || $0.isLetter || $0.isNumber }
    }

    public var text: String {
        // A title that a server wrote over its arguments is a single argument with spaces.
        if arguments.count == 1 { return arguments[0] }
        return arguments.map { $0.contains(" ") ? "'\($0)'" : $0 }.joined(separator: " ")
    }

    /// A short name such as "vite" or "manage.py runserver". `nil` when the command says nothing beyond which
    /// runtime it is for.
    func title(in runtime: ServerRuntime?) -> String? {
        guard let program = arguments.first else { return nil }
        // Some servers overwrite their arguments with a title, such as "next-server (v15.1.0)".
        if arguments.count == 1, let end = program.firstRange(of: " (") { return String(program[..<end.lowerBound]) }
        guard runtime != nil else { return nil }

        var rest = arguments.dropFirst()
        while let argument = rest.popFirst() {
            if ["-m", "-jar"].contains(argument) { return rest.first?.fileName }
            if Self.optionsWithInlineCode.contains(argument) { return nil }
            if Self.optionsWithValue.contains(argument) {
                rest = rest.dropFirst()
            } else if !argument.hasPrefix("-"), !Self.launchSubcommands.contains(argument) {
                let task = rest.first.flatMap { Self.isTask($0) ? " " + $0 : nil } ?? ""
                return Self.name(ofScript: argument) + task
            }
        }
        return nil
    }

    private static let optionsWithInlineCode: Set = ["-e", "--eval", "-c", "-p", "--print"]
    private static let optionsWithValue: Set = [
        "-r", "--require", "--import", "--loader", "--experimental-loader", "-cp", "-classpath", "--class-path",
        "-W", "-X", "-I", "--env-file", "--config",
    ]
    /// Skipped, because "bun run dev" and "deno task start" are best known by what follows.
    private static let launchSubcommands: Set = ["run", "task", "serve", "exec"]

    /// A script in an installed package is named after the package, because its file is often just "cli.js".
    private static func name(ofScript path: String) -> String {
        guard let folder = path.range(of: "/node_modules/", options: .backwards) else { return path.fileName }
        let parts = path[folder.upperBound...].split(separator: "/")
        guard let first = parts.first else { return path.fileName }
        if first == ".bin" { return path.fileName }
        return first.hasPrefix("@") ? parts.prefix(2).joined(separator: "/") : String(first)
    }

    /// Whether a word after the script says what to run, as in "next dev" and "uvicorn main:app", and is not a
    /// path or a number.
    private static func isTask(_ word: String) -> Bool {
        guard word.count <= 20, word.first?.isLetter == true else { return false }
        return word.allSatisfy { $0.isLetter || $0.isNumber || "-_:.".contains($0) }
    }
}
