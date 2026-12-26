import SwiftUI

private struct AnswersSearchKey: ContainerValueKey {
    static let defaultValue = false
}

extension ContainerValues {
    /// Marks the parts of a page that a search applies to. While one is under way, the page shows only those.
    public var answersSearch: Bool {
        get { self[AnswersSearchKey.self] }
        set { self[AnswersSearchKey.self] = newValue }
    }
}

public struct PageLayout<Content: View>: View {
    @Environment(\.theme) private var theme
    @Environment(\.searchQuery) private var searchQuery
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.metrics.cardSpacing) {
                Group(subviews: content) { parts in
                    let isSearching = !searchQuery.isEmpty && parts.contains { $0.containerValues.answersSearch }
                    ForEach(parts) { part in
                        if !isSearching || part.containerValues.answersSearch { part }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.metrics.pagePadding)
        }
    }
}
