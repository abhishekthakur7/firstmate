import SwiftUI

extension PebbleTheme {
    func introduction(_ content: Introduction) -> some View {
        VStack(spacing: 0) {
            Mascot(.steady, size: 250)
            Text(content.name)
                .font(.system(size: 46, weight: .semibold, design: .rounded))
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 2)
            Text(content.summary).font(.system(size: 17)).padding(.top, 6)
            Text(content.version)
                .font(typography.body)
                .foregroundStyle(palette.secondaryInk)
                .textSelection(.enabled)
                .padding(.top, 3)
            UpdateButton(update: content.update)
                .buttonStyle(PebbleButtonStyle(theme: self, kind: buttonKind(for: content.update.stage)))
                .padding(.top, 14)
            Text(content.story)
                .font(.system(size: 15))
                .lineSpacing(4)
                .foregroundStyle(palette.secondaryInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 470)
                .padding(.top, 16)
            facts(content.facts).padding(.top, 20)
        }
        .padding(EdgeInsets(top: 26, leading: 0, bottom: 10, trailing: 0))
        .frame(maxWidth: .infinity)
    }

    private func facts(_ facts: [Introduction.Fact]) -> some View {
        VStack(spacing: 10) {
            ForEach(facts) { fact in
                HStack(spacing: 12) {
                    Text(fact.title).foregroundStyle(palette.secondaryInk)
                    Spacer(minLength: 0)
                    Text(fact.value).font(typography.labelValue).textSelection(.enabled)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .font(typography.label)
        .padding(metrics.cardPadding)
        .frame(maxWidth: 470)
        .background { PebbleCardSurface(theme: self) }
    }

    private func buttonKind(for stage: UpdateAction.Stage) -> PebbleButtonStyle.Kind {
        switch stage {
        case .check, .checking: .plain
        case .upToDate: .good
        case .download: .prominent
        case .retry: .caution
        }
    }
}
