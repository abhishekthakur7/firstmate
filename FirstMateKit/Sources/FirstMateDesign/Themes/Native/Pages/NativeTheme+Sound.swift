import SwiftUI

extension NativeTheme {
    func soundMixer(_ content: SoundMixer) -> some View {
        VStack(alignment: .leading, spacing: metrics.cardSpacing) {
            if !content.channels.isEmpty {
                VStack(spacing: 0) {
                    HStack {
                        Text(content.title).font(typography.cardTitle).foregroundStyle(palette.secondaryInk)
                        Spacer()
                        if content.isAdjustable {
                            Button(content.reset.title, action: content.reset.perform)
                                .buttonStyle(PillButtonStyle())
                                .disabled(!content.canReset)
                                .opacity(content.canReset ? 1 : 0.5)
                        }
                    }
                    .frame(height: 42)
                    ForEach(content.channels) { channel in
                        row(channel).overlay(alignment: .top) { palette.line.frame(height: 1) }
                    }
                }
                .padding(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 14))
                .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
            }
            if let output = content.output { outputCard(output) }
            Text(content.footnote)
                .font(typography.label)
                .foregroundStyle(palette.secondaryInk)
                .padding(.horizontal, 6)
        }
    }

    private func row(_ channel: SoundMixer.Channel) -> some View {
        HStack(spacing: 12) {
            channel.icon.resizable().frame(width: 32, height: 32).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                SearchedText(channel.name).font(typography.emphasis)
                HStack(spacing: 4) {
                    if channel.isPlaying {
                        LoudnessMeter(loudness: channel.loudness, color: palette.hue(of: .sound), height: 11)
                    }
                    Text(channel.status).font(typography.caption).foregroundStyle(palette.secondaryInk)
                }
            }
            .lineLimit(1)
            .frame(width: 190, alignment: .leading)
            .accessibilityElement(children: .combine)
            if let volume = channel.volume {
                Group {
                    MuteButton(app: channel.name, isMuted: volume.isMuted, size: 30)
                    Slider(value: volume.level, in: 0...1)
                        .controlSize(.small)
                        .tint(volume.isMuted.wrappedValue ? palette.tertiaryInk : palette.action)
                        .accessibilityLabel("Volume of \(channel.name)")
                        .accessibilityValue(volume.percent)
                    Text(volume.percent)
                        .font(typography.body.monospacedDigit())
                        .foregroundStyle(palette.secondaryInk)
                        .frame(width: 46, alignment: .trailing)
                        .accessibilityHidden(true)
                }
                .disabled(!volume.isEnabled)
                .opacity(volume.isEnabled ? 1 : 0.5)
            } else {
                Spacer(minLength: 0)
            }
        }
        .frame(height: 56)
    }

    private func outputCard(_ output: SoundMixer.Output) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "hifispeaker.fill")
                .font(.system(size: 15))
                .foregroundStyle(palette.secondaryInk)
                .frame(width: 18)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(output.title).font(typography.body)
                Text(output.note).font(typography.caption).foregroundStyle(palette.secondaryInk)
            }
            Spacer()
            Text(output.device).font(typography.body)
            if let volume = output.volume {
                MeterBar(fraction: volume, color: palette.tertiaryInk, height: 4).frame(width: 130)
                Text(volume.formatted(.percent.precision(.fractionLength(0))))
                    .font(typography.body.monospacedDigit())
                    .foregroundStyle(palette.secondaryInk)
                    .frame(width: 46, alignment: .trailing)
            }
        }
        .lineLimit(1)
        .padding(metrics.cardPadding)
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
        .accessibilityElement(children: .combine)
    }

    func explanation(_ content: Explanation) -> some View {
        VStack(spacing: 4) {
            NativeSymbolTile(
                symbol: content.symbol, color: palette.hue(of: content.subject), size: 52, symbolSize: 25, radius: 13
            )
            Text(content.title).font(.system(size: 17, weight: .semibold)).padding(.top, 8)
            Text(content.text)
                .font(typography.body)
                .foregroundStyle(palette.secondaryInk)
                .frame(maxWidth: 360)
                .fixedSize(horizontal: false, vertical: true)
            Button(content.action.title, action: content.action.perform)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .padding(.top, 12)
            if let hint = content.hint {
                Text(hint).font(typography.caption).foregroundStyle(palette.secondaryInk).padding(.top, 4)
            }
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}
