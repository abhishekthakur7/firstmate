import SwiftUI

extension PebbleTheme {
    func soundMixer(_ content: SoundMixer) -> some View {
        VStack(alignment: .leading, spacing: metrics.cardSpacing) {
            if !content.channels.isEmpty {
                if content.isAdjustable {
                    HStack(spacing: 18) {
                        opening(PageOpening(title: content.headline, detail: content.advice, mascot: .happy))
                        Spacer(minLength: 0)
                        Button(content.reset.title, action: content.reset.perform)
                            .buttonStyle(PebbleButtonStyle(theme: self, kind: .plain))
                            .disabled(!content.canReset)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(content.title).font(typography.cardTitle)
                    VStack(spacing: 0) {
                        ForEach(content.channels) { channel in
                            row(channel).overlay(alignment: .top) {
                                if channel.id != content.channels.first?.id { dottedLine }
                            }
                        }
                    }
                }
                .padding(metrics.cardPadding)
                .background { PebbleCardSurface(theme: self) }
            }
            if let output = content.output { outputCard(output) }
            HStack(spacing: 12) {
                PebbleBadge(symbol: "checkmark.shield", color: palette.hue(of: .sound), size: 34)
                Text(content.footnote)
                    .font(.system(size: 13.5))
                    .foregroundStyle(palette.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.well, in: .rect(cornerRadius: 20))
        }
    }

    private var dottedLine: some View {
        Path { path in
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: 4000, y: 0))
        }
        .stroke(palette.line, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.1, 4]))
        .frame(height: 1.5)
        .clipped()
        .accessibilityHidden(true)
    }

    private func row(_ channel: SoundMixer.Channel) -> some View {
        HStack(spacing: 16) {
            channel.icon.resizable().frame(width: 40, height: 40).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                SearchedText(channel.name).font(.system(size: 15, weight: .semibold))
                HStack(spacing: 6) {
                    if channel.isPlaying {
                        LoudnessMeter(loudness: channel.loudness, color: palette.hue(of: .sound), height: 13)
                    }
                    Text(channel.status).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
            }
            .lineLimit(1)
            .frame(width: 150, alignment: .leading)
            .accessibilityElement(children: .combine)
            if let volume = channel.volume {
                let isMuted = volume.isMuted.wrappedValue
                Group {
                    MuteButton(app: channel.name, isMuted: volume.isMuted, size: 36)
                    PebbleSlider(value: volume.level, color: palette.hue(of: .sound))
                        .opacity(isMuted ? 0.5 : 1)
                        .accessibilityLabel("Volume of \(channel.name)")
                        .accessibilityValue(volume.percent)
                    Text(volume.percent)
                        .font(typography.sectionTitle.monospacedDigit())
                        .frame(width: 52, alignment: .trailing)
                        .accessibilityHidden(true)
                }
                .disabled(!volume.isEnabled)
                .opacity(volume.isEnabled ? 1 : 0.5)
            } else {
                Spacer(minLength: 0)
            }
        }
        .frame(height: 74)
    }

    private func outputCard(_ output: SoundMixer.Output) -> some View {
        HStack(spacing: 12) {
            PebbleBadge(symbol: "hifispeaker.fill", color: palette.hue(of: .sound), size: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(output.title).font(typography.cardTitle)
                Text(output.note)
                    .font(typography.caption)
                    .foregroundStyle(palette.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Text(output.device).font(typography.emphasis).lineLimit(1)
            if let volume = output.volume {
                MeterBar(fraction: volume, color: palette.hue(of: .sound), height: 8).frame(width: 110)
                Text(volume.formatted(.percent.precision(.fractionLength(0))))
                    .font(typography.sectionTitle.monospacedDigit())
                    .frame(width: 52, alignment: .trailing)
            }
        }
        .padding(metrics.cardPadding)
        .background { PebbleCardSurface(theme: self) }
        .accessibilityElement(children: .combine)
    }

    func explanation(_ content: Explanation) -> some View {
        VStack(spacing: 6) {
            Mascot(content.mascot, size: 132)
            Text(content.title).font(.system(size: 25, weight: .semibold, design: .rounded))
            Text(content.text)
                .font(.system(size: 14.5))
                .foregroundStyle(palette.secondaryInk)
                .frame(maxWidth: 420)
                .fixedSize(horizontal: false, vertical: true)
            Button(content.action.title, action: content.action.perform)
                .buttonStyle(PebbleButtonStyle(theme: self, kind: .prominent))
                .padding(.top, 10)
            if let hint = content.hint {
                Text(hint).font(typography.caption).foregroundStyle(palette.tertiaryInk).padding(.top, 2)
            }
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}
