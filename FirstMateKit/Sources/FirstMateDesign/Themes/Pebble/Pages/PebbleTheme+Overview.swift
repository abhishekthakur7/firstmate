import SwiftUI

extension PebbleTheme {
    @ViewBuilder func statusBanner(_ content: StatusBanner) -> some View {
        switch content.scale {
        case .full:
            HStack(spacing: 20) {
                Mascot(content.mascot ?? mascot(for: content.tone), size: 112)
                statusText(content, title: typography.opening, detail: typography.openingDetail)
                if let details = content.details {
                    Button(details.title, action: details.perform)
                        .buttonStyle(PebbleButtonStyle(theme: self, kind: .plain))
                        .fixedSize()
                        .padding(.trailing, content.remedy == nil ? 0 : -10)
                }
                if let remedy = content.remedy {
                    Button(remedy.title, action: remedy.perform)
                        .buttonStyle(PebbleButtonStyle(theme: self, kind: buttonKind(for: content.tone)))
                        .fixedSize()
                        .reportsPointer(to: remedy.onHover)
                }
            }
            .padding(EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 22))
            .background(fill(for: content.tone), in: .rect(cornerRadius: 26))
        case .compact:
            VStack(spacing: 7) {
                HStack(spacing: 10) {
                    Mascot(content.mascot ?? mascot(for: content.tone), size: 68)
                    statusText(
                        content, title: .system(size: 17, weight: .semibold, design: .rounded), detail: typography.label
                    )
                }
                if content.details != nil || content.remedy != nil {
                    HStack(spacing: 8) {
                        if let details = content.details {
                            Button(action: details.perform) { compactTitle(details) }
                                .buttonStyle(PebbleButtonStyle(theme: self, kind: .plain, height: 30))
                                // An app's name needs more room than a page's.
                                .fixedSize(horizontal: content.remedy != nil, vertical: false)
                        }
                        if let remedy = content.remedy {
                            Button(action: remedy.perform) { compactTitle(remedy) }
                                .buttonStyle(
                                    PebbleButtonStyle(theme: self, kind: buttonKind(for: content.tone), height: 30)
                                )
                                .reportsPointer(to: remedy.onHover)
                        }
                    }
                }
            }
            .padding(EdgeInsets(top: 10, leading: 12, bottom: 11, trailing: 12))
            .background(fill(for: content.tone), in: .rect(cornerRadius: 18))
        }
    }

    private func compactTitle(_ action: TitledAction) -> some View {
        Text(action.title).lineLimit(1).frame(maxWidth: .infinity)
    }

    private func statusText(_ content: StatusBanner, title: Font, detail: Font) -> some View {
        VStack(alignment: .leading, spacing: content.scale == .full ? 5 : 2) {
            Text(content.title).font(title)
            Text(content.detail).font(detail)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func mascot(for tone: StatusBanner.Tone) -> MascotState {
        switch tone {
        case .good: .steady
        case .neutral: .gathering
        case .busy: .busy
        case .problem: .struggling
        case .idle: .asleep
        }
    }

    private func buttonKind(for tone: StatusBanner.Tone) -> PebbleButtonStyle.Kind {
        tone == .idle ? .prominent : .destructive
    }

    private func fill(for tone: StatusBanner.Tone) -> Color {
        switch tone {
        case .good: Self.goodFill
        case .neutral: palette.well
        case .busy, .idle: Self.cautionFill
        case .problem: Self.problemFill
        }
    }

    func readingCard(_ content: ReadingCard) -> some View {
        let summary = content.summary
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                PebbleBadge(symbol: content.symbol, color: palette.hue(of: content.subject), size: 28)
                Text(content.title).font(typography.cardTitle)
                Spacer(minLength: 0)
                if let alert = summary.alert {
                    Label(alert, systemImage: "exclamationmark.circle")
                        .font(typography.caption.weight(.semibold))
                        .labelIconToTitleSpacing(4)
                        .minimumScaleFactor(0.85)
                        .foregroundStyle(palette.problem)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2)
                        .background(Self.problemFill, in: .capsule)
                }
            }
            HStack(alignment: .bottom, spacing: 8) {
                summary.figure.layoutPriority(1)
                Spacer(minLength: 0)
                summary.trend
            }
            .padding(.top, 6)
            Text(summary.verdict).font(typography.labelValue)
            Text(summary.facts.map { "\($0.label) \($0.value)" }.joined(separator: " · "))
                .font(typography.caption)
                .foregroundStyle(palette.tertiaryInk)
                .minimumScaleFactor(0.75)
        }
        .lineLimit(1)
        .padding(EdgeInsets(top: 14, leading: 16, bottom: 13, trailing: 16))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { PebbleCardSurface(theme: self) }
        .overlay {
            if summary.alert != nil {
                RoundedRectangle(cornerRadius: metrics.cardRadius)
                    .strokeBorder(Color(light: 0xF0C4B0, dark: 0x6E4334), lineWidth: 2)
            }
        }
    }
}
