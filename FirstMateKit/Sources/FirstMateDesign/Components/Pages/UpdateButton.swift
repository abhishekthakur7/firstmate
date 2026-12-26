import SwiftUI

/// Without a style, which the theme adds.
struct UpdateButton: View {
    let update: UpdateAction

    var body: some View {
        Button(action: update.perform) {
            HStack(spacing: 6) {
                if update.stage == .checking { ProgressView().controlSize(.mini) }
                if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
                Text(update.title)
            }
        }
        .disabled(update.stage == .checking)
    }

    private var symbol: String? {
        switch update.stage {
        case .check, .checking: nil
        case .upToDate: "checkmark"
        case .download: "arrow.down"
        case .retry: "arrow.clockwise"
        }
    }
}
