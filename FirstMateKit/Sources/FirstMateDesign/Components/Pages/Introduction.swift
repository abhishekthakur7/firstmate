import SwiftUI

public struct Introduction: View {
    public struct Fact: Identifiable {
        let title: String
        let value: String

        public var id: String { title }

        public init(title: String, value: String) {
            self.title = title
            self.value = value
        }
    }

    @Environment(\.theme) private var theme
    let name: String
    let summary: String
    let version: String
    let update: UpdateAction
    let story: String
    let facts: [Fact]

    public init(
        name: String, summary: String, version: String, update: UpdateAction, story: String, facts: [Fact]
    ) {
        self.name = name
        self.summary = summary
        self.version = version
        self.update = update
        self.story = story
        self.facts = facts
    }

    public var body: some View {
        AnyView(theme.introduction(self))
    }
}
