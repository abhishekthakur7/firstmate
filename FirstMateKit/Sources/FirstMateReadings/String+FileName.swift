extension String {
    /// The last component of a path, whether or not a slash follows it.
    package var fileName: String {
        guard let end = lastIndex(where: { $0 != "/" }) else { return self }
        let path = self[...end]
        return String(path[(path.lastIndex(of: "/").map(path.index(after:)) ?? path.startIndex)...])
    }
}
