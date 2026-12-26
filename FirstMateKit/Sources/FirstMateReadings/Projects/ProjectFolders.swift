struct ProjectFolders {
    private static let repositoryMarks = [".git", ".hg", ".jj"]
    private static let manifests = [
        "package.json", "deno.json", "deno.jsonc", "pyproject.toml", "requirements.txt", "Pipfile", "manage.py",
        "Gemfile", "composer.json", "go.mod", "Cargo.toml", "pom.xml", "build.gradle", "build.gradle.kts", "mix.exs",
        "Package.swift", "Makefile", "compose.yaml", "docker-compose.yml",
    ]
    /// Folders for installed software and service data.
    private static let systemFolders = [
        "/System", "/Library", "/Applications", "/usr", "/bin", "/sbin", "/opt/homebrew", "/opt/local",
        "/private/etc", "/private/var/db", "/private/var/root",
    ]

    let home: String
    let exists: (_ path: String) -> Bool

    func mayHoldProject(_ folder: String) -> Bool {
        guard folder.hasPrefix("/"), folder != "/" else { return false }
        return !(Self.systemFolders + [home + "/Library"]).contains { folder == $0 || folder.hasPrefix($0 + "/") }
    }

    /// The repository that contains the folder, so that the packages of one repository stay together. Without
    /// a repository, the nearest folder with a package manifest.
    func root(of folder: String) -> String? {
        var nearestPackage: String?
        var candidate = folder
        // The home folder can be a repository of settings, which says nothing about the projects inside it.
        while candidate.count > 1, candidate != home {
            if Self.repositoryMarks.contains(where: { exists(candidate + "/" + $0) }) { return candidate }
            if nearestPackage == nil, Self.manifests.contains(where: { exists(candidate + "/" + $0) }) {
                nearestPackage = candidate
            }
            guard let end = candidate.lastIndex(of: "/") else { break }
            candidate = String(candidate[..<end])
        }
        return nearestPackage
    }
}
