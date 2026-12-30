import SwiftUI

extension NativeTheme {
    func flow(_ content: FlowFigures) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Figure("↓ \(content.incoming.value)", unit: " \(content.incoming.unit)", remark: content.incoming.label)
            Spacer(minLength: 4)
            Text("↑ \(content.outgoing.value) \(content.outgoing.unit)").font(typography.sectionTitle)
            Text(content.outgoing.label).font(typography.label).foregroundStyle(palette.secondaryInk)
        }
        .lineLimit(1)
    }

    func connection(_ content: ConnectionCard) -> some View {
        Card(content.title) {
            VStack(alignment: .leading, spacing: 3) {
                ForEach([content.interface, content.network, content.address].compactMap(\.self)) {
                    LabeledFigure($0.label, value: $0.value)
                }
                if let action = content.networkAction {
                    Button(action.title, action: action.perform)
                        .controlSize(.small)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                Spacer(minLength: 4)
                HStack {
                    if let signal = content.signal {
                        Label(signal, systemImage: content.symbol)
                            .font(typography.label)
                            .foregroundStyle(palette.secondaryInk)
                    }
                    Spacer()
                    ConnectionDetailsButton(details: content.details) { Text(content.details.title) }
                        .controlSize(.small)
                }
            }
        }
    }
}
