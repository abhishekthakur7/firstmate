import SwiftUI

private struct GlossaryKey: EnvironmentKey {
    static let defaultValue: [String: String] = [:]
}

extension EnvironmentValues {
    public var glossary: [String: String] {
        get { self[GlossaryKey.self] }
        set { self[GlossaryKey.self] = newValue }
    }
}

struct TermText: View {
    @Environment(\.theme) private var theme
    @Environment(\.glossary) private var glossary
    private let text: String
    private let isMarked: Bool

    /// - Parameter isMarked: Whether a theme that underlines terms may do so here.
    init(_ text: String, isMarked: Bool = true) {
        self.text = text
        self.isMarked = isMarked
    }

    var body: some View {
        if let definition = glossary[text] {
            Text(text)
                .underline(isMarked && theme.metrics.marksTerms, pattern: .dot, color: theme.palette.tertiaryInk)
                .help(definition)
        } else {
            Text(text)
        }
    }
}
