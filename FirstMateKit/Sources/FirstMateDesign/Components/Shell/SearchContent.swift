import SwiftUI

public struct SearchContent {
    let prompt: String
    let text: Binding<String>
    /// Whether the user has asked for the field and it has not taken the focus yet.
    let isFocusRequested: Bool
    let focusAnswered: () -> Void

    public init(
        prompt: String,
        text: Binding<String>,
        isFocusRequested: Bool,
        focusAnswered: @escaping () -> Void
    ) {
        self.prompt = prompt
        self.text = text
        self.isFocusRequested = isFocusRequested
        self.focusAnswered = focusAnswered
    }
}
