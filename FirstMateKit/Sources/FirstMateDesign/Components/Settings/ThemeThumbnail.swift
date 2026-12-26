import SwiftUI

/// Without a colour scheme it shows light and dark side by side.
public struct ThemeThumbnail: View {
    private let theme: any Theme
    private let scheme: ColorScheme?

    public init(theme: any Theme, scheme: ColorScheme?) {
        self.theme = theme
        self.scheme = scheme
    }

    public var body: some View {
        GeometryReader { area in
            if let scheme {
                window.environment(\.colorScheme, scheme)
            } else {
                window.environment(\.colorScheme, .light)
                window.environment(\.colorScheme, .dark)
                    .mask(alignment: .trailing) { Color.black.frame(width: area.size.width / 2) }
            }
        }
    }

    private var window: some View {
        HStack(spacing: 0) {
            theme.palette.sidebar.frame(width: 20)
            VStack(alignment: .leading, spacing: 4) {
                Capsule().fill(theme.palette.ink).frame(width: 22, height: 4)
                RoundedRectangle(cornerRadius: 4)
                    .fill(theme.palette.card)
                    .overlay(alignment: .bottomLeading) {
                        Capsule().fill(theme.palette.hue(of: .cpu)).frame(width: 16, height: 4).padding(5)
                    }
            }
            .padding(7)
        }
        .background(theme.palette.page)
    }
}
