import SwiftUI

extension PebbleTheme {
    func flow(_ content: FlowFigures) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            flowFigure(content.incoming)
            flowFigure(content.outgoing)
        }
    }

    private func flowFigure(_ flow: FlowFigures.Flow) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            LabeledFigure(flow.label, value: "", marker: flow.color)
            Text("\(flow.value) \(flow.unit)").font(.system(size: 22, weight: .semibold, design: .rounded))
        }
        .accessibilityElement(children: .combine)
    }

    func connection(_ content: ConnectionCard) -> some View {
        Card(content.title) {
            HStack(spacing: 10) {
                PebbleBadge(symbol: content.symbol, color: palette.hue(of: .network), size: 38)
                VStack(alignment: .leading, spacing: 1) {
                    HStack {
                        Text(content.interface.value).font(typography.emphasis)
                        Spacer(minLength: 4)
                        if let signal = content.signal {
                            Text(signal)
                                .font(typography.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 1)
                                .background(palette.hue(of: .network).opacity(0.18), in: .capsule)
                        }
                    }
                    if let network = content.network {
                        Text(network.value).font(typography.caption).foregroundStyle(palette.secondaryInk)
                    }
                }
                .lineLimit(1)
            }
            if let action = content.networkAction {
                Button(action: action.perform) {
                    Text(action.title).frame(maxWidth: .infinity)
                }
                .buttonStyle(PebbleButtonStyle(theme: self, kind: .quiet, height: 28))
            }
            LabeledFigure(content.address.label, value: content.address.value)
            ConnectionDetailsButton(details: content.details) {
                Text(content.details.title)
                    .font(typography.labelValue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 30)
                    .background(palette.well, in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
        }
    }
}
