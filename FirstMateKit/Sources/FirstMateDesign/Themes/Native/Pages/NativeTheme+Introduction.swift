import SwiftUI

extension NativeTheme {
    func introduction(_ content: Introduction) -> some View {
        VStack(spacing: 0) {
            Mascot(.steady, size: 172)
            Text(content.name)
                .font(.system(size: 28, weight: .bold))
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 8)
            Group {
                Text(content.summary).font(.system(size: 14)).padding(.top, 4)
                Text(content.version).font(typography.label).textSelection(.enabled).padding(.top, 4)
            }
            .foregroundStyle(palette.secondaryInk)
            updateButton(content.update)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .padding(.top, 14)
            facts(content.facts).padding(.top, 20)
            Text(content.story)
                .font(typography.body)
                .lineSpacing(3)
                .foregroundStyle(palette.secondaryInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)
        }
        .frame(width: 440)
        .padding(.top, 40)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private func updateButton(_ update: UpdateAction) -> some View {
        let button = UpdateButton(update: update)
        switch update.stage {
        case .check, .checking: button.buttonStyle(.bordered)
        case .upToDate: button.buttonStyle(.bordered).tint(Self.goodInk)
        case .download: button.buttonStyle(.borderedProminent)
        case .retry: button.buttonStyle(.bordered).tint(Self.cautionInk)
        }
    }

    private func facts(_ facts: [Introduction.Fact]) -> some View {
        VStack(spacing: 0) {
            ForEach(facts) { fact in
                HStack(spacing: 12) {
                    Text(fact.title)
                    Spacer(minLength: 0)
                    Text(fact.value).foregroundStyle(palette.secondaryInk).textSelection(.enabled)
                }
                .frame(minHeight: 38)
                .overlay(alignment: .top) { separator(above: fact, in: facts) }
                .accessibilityElement(children: .combine)
            }
        }
        .font(typography.body)
        .padding(.horizontal, 14)
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
    }
}
