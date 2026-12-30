import SwiftUI

/// The heat in a word, marked when it is a problem, so that it does not take telling colours apart.
struct HeatRemark: View {
    @Environment(\.theme) private var theme
    let entry: TemperatureList.Entry

    var body: some View {
        HStack(spacing: 4) {
            if entry.heat == .hot { Image(systemName: "exclamationmark.circle").imageScale(.small) }
            Text(entry.remark)
        }
        .font(theme.typography.caption)
        .foregroundStyle(entry.heat == .hot ? theme.palette.problem : theme.palette.secondaryInk)
    }
}
