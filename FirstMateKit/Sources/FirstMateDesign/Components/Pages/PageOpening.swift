import SwiftUI

/// The verdict at the top of a page. Themes that lead with the figures draw nothing.
public struct PageOpening: View {
    @Environment(\.theme) private var theme
    let title: String
    let detail: String?
    let mascot: MascotState?

    public init(title: String, detail: String? = nil, mascot: MascotState? = nil) {
        self.title = title
        self.detail = detail
        self.mascot = mascot
    }

    public var body: some View {
        AnyView(theme.opening(self))
    }
}
