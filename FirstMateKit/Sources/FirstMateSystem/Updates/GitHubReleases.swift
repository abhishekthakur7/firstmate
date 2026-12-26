import FirstMateReadings
import Foundation

public struct GitHubReleases: ReleaseLookup {
    private struct Answer: Decodable {
        struct Asset: Decodable {
            let browser_download_url: URL
        }

        let tag_name: String
        let html_url: URL
        let assets: [Asset]
    }

    /// GitHub leaves drafts and pre-releases out of this answer.
    private static let newest = URL(string: "https://api.github.com/repos/abhishekthakur7/firstmate/releases/latest")!

    public init() {}

    public func newestRelease() async throws -> Release {
        // Ephemeral, so that no cookie or cached answer is written to disk.
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: URLRequest(url: Self.newest, timeoutInterval: 15))
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let answer = try JSONDecoder().decode(Answer.self, from: data)
        return Release(
            version: String(answer.tag_name.trimmingPrefix("v")),
            download: answer.assets.first?.browser_download_url ?? answer.html_url
        )
    }
}
