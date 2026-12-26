import SwiftUI

public struct TableFilter {
    let title: String
    let hint: String
    let isOn: Binding<Bool>

    public init(title: String, hint: String, isOn: Binding<Bool>) {
        self.title = title
        self.hint = hint
        self.isOn = isOn
    }
}
