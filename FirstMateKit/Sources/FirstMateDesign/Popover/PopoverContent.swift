import SwiftUI

public struct PopoverContent {
    public let tabs: [PopoverTab]
    public let selection: Binding<PopoverTab.ID>
    public let page: AnyView
    public let openWindow: () -> Void
    public let openSettings: () -> Void
    public let quit: () -> Void
}
