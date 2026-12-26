import SwiftUI

public struct EmptyState: View {
    @Environment(\.theme) private var theme
    @Environment(\.contentScale) private var scale
    private let mascot: MascotState
    private let title: String
    private let detail: String?

    public init(mascot: MascotState, title: String, detail: String? = nil) {
        self.mascot = mascot
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        VStack(spacing: 8) {
            Mascot(mascot, size: scale == .full ? 104 : 68)
            Text(title)
                .font(theme.typography.sectionTitle)
                .foregroundStyle(detail == nil ? theme.palette.secondaryInk : theme.palette.ink)
            if let detail {
                Text(detail)
                    .font(theme.typography.body)
                    .foregroundStyle(theme.palette.secondaryInk)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 420)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
