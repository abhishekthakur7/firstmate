import SwiftUI

public struct EditableValue {
    public struct Option: Identifiable {
        let title: String
        let isSelected: Bool
        let choose: () -> Void

        public var id: String { title }

        public init(title: String, isSelected: Bool, choose: @escaping () -> Void) {
            self.title = title
            self.isSelected = isSelected
            self.choose = choose
        }
    }

    /// Read out by VoiceOver, and heads the options where a menu holds more than one value. The visible text is `title`.
    let name: String
    let title: String
    let options: [Option]

    public init(name: String, title: String, options: [Option]) {
        self.name = name
        self.title = title
        self.options = options
    }
}
