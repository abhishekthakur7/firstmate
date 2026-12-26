public protocol ReleaseLookup: Sendable {
    func newestRelease() async throws -> Release
}
