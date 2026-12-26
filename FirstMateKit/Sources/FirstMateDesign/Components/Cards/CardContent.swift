import SwiftUI

public struct CardContent {
    let title: String
    /// Further identification, such as the chip's name.
    let detail: String?
    /// Replaces the title on cards that can show more than one thing.
    let switcher: AnyView?
    let accessory: AnyView?
    let content: AnyView
}
