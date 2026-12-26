import SwiftUI

private struct IsPictureKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Whether the view is being drawn into an image, where controls have no use.
    var isPicture: Bool {
        get { self[IsPictureKey.self] }
        set { self[IsPictureKey.self] = newValue }
    }
}

/// The page around cards that are shared as an image.
public struct PicturePage<Content: View>: View {
    @Environment(\.theme) private var theme
    private let icon: Image
    private let title: String
    private let detail: String
    private let width: CGFloat
    private let content: Content

    public init(icon: Image, title: String, detail: String, width: CGFloat, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.title = title
        self.detail = detail
        self.width = width
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.metrics.cardSpacing) {
            HStack(spacing: 8) {
                icon.resizable().frame(width: 28, height: 28)
                Text(title).font(theme.typography.sectionTitle)
                Spacer()
                Text(detail).font(theme.typography.caption).foregroundStyle(theme.palette.secondaryInk)
            }
            content
        }
        .padding(24)
        .frame(width: width)
        .background(theme.palette.page)
        .font(theme.typography.body)
        .foregroundStyle(theme.palette.ink)
        .tint(theme.palette.action)
        .monospacedDigit()
        .environment(\.isPicture, true)
    }
}
