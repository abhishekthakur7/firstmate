import SwiftUI

public struct MenuBarSetup: View {
    @Environment(\.theme) private var theme
    let preview: Image
    let readings: FlagChoices
    let styles: PictureChoice

    public init(preview: Image, readings: FlagChoices, styles: PictureChoice) {
        self.preview = preview
        self.readings = readings
        self.styles = styles
    }

    public var body: some View {
        AnyView(theme.menuBarSetup(self))
    }

    /// The right end of a menu bar, with the preview among the system's own items.
    var strip: some View {
        HStack(spacing: 14) {
            preview
            Image(systemName: "battery.75percent")
            Image(systemName: "wifi")
            Image(systemName: "switch.2")
            Text(Date.now, format: .dateTime.hour().minute())
        }
        .font(.system(size: 13))
        .fixedSize()
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, minHeight: 30, alignment: .trailing)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preview of the menu bar")
    }
}
