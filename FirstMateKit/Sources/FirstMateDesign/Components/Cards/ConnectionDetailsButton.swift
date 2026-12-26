import SwiftUI

struct ConnectionDetailsButton<Label: View>: View {
    @Environment(\.theme) private var theme
    @State private var isOpen = false
    let details: ConnectionCard.Details
    @ViewBuilder let label: Label

    var body: some View {
        Button { isOpen.toggle() } label: { label }
            .popover(isPresented: $isOpen, arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(details.rows) { row in
                        HStack(alignment: .firstTextBaseline) {
                            TermText(row.label).foregroundStyle(theme.palette.secondaryInk)
                            Spacer(minLength: 12)
                            Text(row.value)
                                .font(theme.typography.labelValue)
                                .multilineTextAlignment(.trailing)
                                .textSelection(.enabled)
                                .layoutPriority(1)
                        }
                        .font(theme.typography.label)
                    }
                    Text(details.note)
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.tertiaryInk)
                        .padding(.top, 2)
                }
                .foregroundStyle(theme.palette.ink)
                .lineLimit(nil)
                .padding(16)
                .frame(width: 350)
            }
    }
}
