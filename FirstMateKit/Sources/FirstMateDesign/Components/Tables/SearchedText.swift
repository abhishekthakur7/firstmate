import SwiftUI

private struct SearchQueryKey: EnvironmentKey {
    static let defaultValue = ""
}

extension EnvironmentValues {
    public var searchQuery: String {
        get { self[SearchQueryKey.self] }
        set { self[SearchQueryKey.self] = newValue }
    }
}

struct SearchedText: View {
    @Environment(\.theme) private var theme
    @Environment(\.searchQuery) private var query
    private let text: String
    private let isMarked: Bool

    /// - Parameter isMarked: False on a selected row, where the highlight would hide the light text.
    init(_ text: String, isMarked: Bool = true) {
        self.text = text
        self.isMarked = isMarked
    }

    var body: some View {
        Text(highlighted)
    }

    private var highlighted: AttributedString {
        var highlighted = AttributedString(text)
        let query = query.trimmingCharacters(in: .whitespaces)
        if isMarked, let range = highlighted.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) {
            highlighted[range].backgroundColor = theme.palette.highlight
        }
        return highlighted
    }
}
