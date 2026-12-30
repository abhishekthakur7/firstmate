import SwiftUI

/// The battery level in figures, marked when it is low.
struct AccessoryCharge: View {
    @Environment(\.theme) private var theme
    let entry: AccessoryList.Entry

    var body: some View {
        HStack(spacing: 4) {
            if entry.isLow { Image(systemName: "exclamationmark.circle").imageScale(.small) }
            Text(entry.percentText)
        }
        .foregroundStyle(entry.isLow ? theme.palette.problem : theme.palette.ink)
    }
}
