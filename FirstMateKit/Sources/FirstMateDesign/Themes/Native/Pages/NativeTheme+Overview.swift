import SwiftUI

extension NativeTheme {
    @ViewBuilder func statusBanner(_ content: StatusBanner) -> some View {
        switch content.scale {
        case .full:
            HStack(spacing: 12) {
                symbol(for: content.tone).font(.system(size: 27)).frame(width: 32).accessibilityHidden(true)
                statusText(content, title: typography.opening, detail: typography.openingDetail)
                if let details = content.details {
                    Button(details.title, action: details.perform)
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .controlSize(.large)
                        .fixedSize()
                        .padding(.trailing, content.remedy == nil ? 0 : -4)
                }
                if let remedy = content.remedy {
                    Button(remedy.title, action: remedy.perform)
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                        .controlSize(.large)
                        .fixedSize()
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(fill(for: content.tone, at: content.scale), in: .rect(cornerRadius: metrics.cardRadius))
        case .compact:
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    symbol(for: content.tone).font(.system(size: 22)).frame(width: 26).accessibilityHidden(true)
                    statusText(content, title: .system(size: 13, weight: .semibold), detail: typography.caption)
                }
                if content.details != nil || content.remedy != nil {
                    HStack(spacing: 8) {
                        if let details = content.details {
                            Button(action: details.perform) { compactTitle(details) }.buttonStyle(.bordered)
                        }
                        if let remedy = content.remedy {
                            Button(action: remedy.perform) { compactTitle(remedy) }.buttonStyle(.borderedProminent)
                        }
                    }
                    .buttonBorderShape(.capsule)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(fill(for: content.tone, at: content.scale), in: .rect(cornerRadius: 12))
        }
    }

    private func compactTitle(_ action: TitledAction) -> some View {
        Text(action.title).lineLimit(1).frame(maxWidth: .infinity)
    }

    private func statusText(_ content: StatusBanner, title: Font, detail: Font) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(content.title).font(title)
            Text(content.detail).font(detail).foregroundStyle(palette.secondaryInk)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func symbol(for tone: StatusBanner.Tone) -> some View {
        switch tone {
        case .good: Image(systemName: "checkmark.circle.fill").foregroundStyle(.white, .green)
        case .neutral: Image(systemName: "clock.arrow.circlepath").foregroundStyle(palette.secondaryInk)
        case .busy: Image(systemName: "checkmark.circle.fill").foregroundStyle(.white, palette.secondSeries)
        case .problem: Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.white, .red)
        case .idle: Image(systemName: "moon").foregroundStyle(Self.cautionInk)
        }
    }

    private func fill(for tone: StatusBanner.Tone, at scale: ContentScale) -> Color {
        switch tone {
        case .good: Color.green.opacity(0.14)
        case .neutral, .busy: scale == .full ? palette.card : Self.popoverCardFill
        case .problem: Color.red.opacity(0.13)
        case .idle: Color.orange.opacity(0.15)
        }
    }

    func readingCard(_ content: ReadingCard) -> some View {
        let summary = content.summary
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: content.symbol)
                    .font(.system(size: 12))
                    .foregroundStyle(palette.hue(of: content.subject))
                    .frame(width: 16)
                Text(content.title).font(typography.cardTitle).foregroundStyle(palette.secondaryInk)
                Spacer(minLength: 8)
                Text(summary.alert ?? summary.verdict)
                    .font(typography.caption.weight(summary.alert == nil ? .regular : .bold))
                    .foregroundStyle(summary.alert == nil ? palette.secondaryInk : palette.problem)
            }
            HStack(alignment: .center, spacing: 8) {
                summary.figure.layoutPriority(1)
                Spacer(minLength: 0)
                summary.trend
            }
            Spacer(minLength: 0)
            HStack(spacing: 3) {
                ForEach(summary.facts) { fact in
                    if fact.id != summary.facts.first?.id { Spacer(minLength: 0) }
                    Text("\(Text(fact.label).foregroundStyle(palette.secondaryInk)) \(fact.value)")
                }
            }
            .font(typography.caption)
            .minimumScaleFactor(0.75)
        }
        .lineLimit(1)
        .padding(metrics.cardPadding)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: 124)
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
    }
}
