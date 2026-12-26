import SwiftUI

public struct SearchContent {
    let prompt: String
    let text: Binding<String>
    /// Goes up each time the keyboard shortcut asks for the field.
    let focusRequests: Int

    public init(prompt: String, text: Binding<String>, focusRequests: Int) {
        self.prompt = prompt
        self.text = text
        self.focusRequests = focusRequests
    }
}
