import SwiftUI

public struct SettingsGroup: View {
    public struct Setting: Identifiable {
        let title: String
        let symbol: String
        let subject: Subject
        let control: AnyView

        public var id: String { title }

        public init(title: String, symbol: String, subject: Subject, @ViewBuilder control: () -> some View) {
            self.title = title
            self.symbol = symbol
            self.subject = subject
            self.control = AnyView(control())
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let settings: [Setting]

    public init(_ title: String, settings: [Setting]) {
        self.title = title
        self.settings = settings
    }

    public var body: some View {
        AnyView(theme.settingsGroup(self))
    }
}
