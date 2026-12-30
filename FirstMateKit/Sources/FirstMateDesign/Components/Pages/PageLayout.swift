import SwiftUI

private struct AnswersSearchKey: ContainerValueKey {
    static let defaultValue = false
}

private struct IsRevealedOnRequestKey: ContainerValueKey {
    static let defaultValue = false
}

private struct RevealRequestsKey: EnvironmentKey {
    static let defaultValue = 0
}

extension EnvironmentValues {
    /// Counts the requests to scroll to the part of the page that is marked `isRevealedOnRequest`.
    public var revealRequests: Int {
        get { self[RevealRequestsKey.self] }
        set { self[RevealRequestsKey.self] = newValue }
    }
}

extension ContainerValues {
    /// Marks the part of a page that comes into view when `revealRequests` goes up.
    public var isRevealedOnRequest: Bool {
        get { self[IsRevealedOnRequestKey.self] }
        set { self[IsRevealedOnRequestKey.self] = newValue }
    }

    /// Marks the parts of a page that a search applies to. While one is under way, the page shows only those.
    public var answersSearch: Bool {
        get { self[AnswersSearchKey.self] }
        set { self[AnswersSearchKey.self] = newValue }
    }
}

private struct PageScrollKey: EnvironmentKey {
    static var defaultValue: ScrollViewProxy? { nil }
}

extension EnvironmentValues {
    /// Scrolls the page to a view inside it. Nil where there is no page around the view.
    var pageScroll: ScrollViewProxy? {
        get { self[PageScrollKey.self] }
        set { self[PageScrollKey.self] = newValue }
    }
}

public struct PageLayout<Content: View>: View {
    @Environment(\.theme) private var theme
    @Environment(\.searchQuery) private var searchQuery
    @Environment(\.revealRequests) private var revealRequests
    @Environment(\.reducesMotion) private var reducesMotion
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                Group(subviews: content) { parts in
                    let isSearching = !searchQuery.isEmpty && parts.contains { $0.containerValues.answersSearch }
                    VStack(alignment: .leading, spacing: theme.metrics.cardSpacing) {
                        ForEach(parts) { part in
                            if !isSearching || part.containerValues.answersSearch { part.id(part.id) }
                        }
                    }
                    .onChange(of: revealRequests) {
                        guard let part = parts.first(where: \.containerValues.isRevealedOnRequest) else { return }
                        withAnimation(reducesMotion ? nil : .smooth) { scroll.scrollTo(part.id) }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(theme.metrics.pagePadding)
            }
            .environment(\.pageScroll, scroll)
        }
    }
}
