import SwiftUI

extension PebbleTheme {
    func gathering(_ content: GatheringPicture) -> some View {
        HStack(spacing: 0) {
            ungathered(content)
            Path { path in
                path.move(to: CGPoint(x: 8, y: 12))
                path.addLine(to: CGPoint(x: 26, y: 12))
            }
            .stroke(palette.action, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.5, 8]))
            .overlay(alignment: .trailing) {
                Image(systemName: "chevron.right").font(.system(size: 17, weight: .bold)).foregroundStyle(palette.action)
            }
            .frame(width: 42, height: 24)
            .padding(.horizontal, 5)
            .accessibilityHidden(true)
            gathered(content)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func ungathered(_ content: GatheringPicture) -> some View {
        let total = content.apps.first?.processCount ?? 0
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(content.titles.before).font(typography.emphasis)
                Text("\(total) separate processes").font(typography.label).foregroundStyle(palette.tertiaryInk)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3), spacing: 6) {
                ForEach(content.processes.indices, id: \.self) { index in
                    mouse(content.processes[index], at: index)
                }
                Text("and \(total - content.processes.count) more")
                    .font(typography.emphasis)
                    .foregroundStyle(palette.secondaryInk)
            }
        }
        .padding(EdgeInsets(top: 14, leading: 16, bottom: 12, trailing: 16))
        .frame(maxHeight: .infinity, alignment: .top)
        .background(palette.sidebar, in: .rect(cornerRadius: metrics.cardRadius))
    }

    private func mouse(_ process: GatheringPicture.Process, at index: Int) -> some View {
        // Uneven angles make the mice look scattered, unlike the gathered side.
        let tilt = [-6.0, 4, -3, 7, -9, 5][index % 6]
        return VStack(spacing: 1) {
            CrewMouse(height: 20 + 24 * process.size.squareRoot(), looksLeft: !index.isMultiple(of: 3))
                .rotationEffect(.degrees(tilt), anchor: .bottom)
                .frame(height: 44, alignment: .bottom)
            Text(process.name).font(.system(size: 11.5, weight: .semibold))
            Text(process.amount).font(.system(size: 11)).foregroundStyle(palette.tertiaryInk)
        }
        .lineLimit(1)
        .offset(x: tilt)
        .accessibilityElement(children: .combine)
    }

    private func gathered(_ content: GatheringPicture) -> some View {
        VStack(spacing: 10) {
            Text(content.titles.after).font(typography.emphasis).frame(maxWidth: .infinity, alignment: .leading)
            Mascot(.gathering, size: 150)
            if let app = content.apps.first {
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: app.symbol)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(palette.hue(of: app.subject), in: .rect(cornerRadius: 9))
                            .accessibilityHidden(true)
                        Text(app.name).font(typography.emphasis)
                        Spacer(minLength: 0)
                        Text(app.amount).font(.system(size: 19, weight: .semibold, design: .rounded))
                    }
                    Text("\(app.processCount) processes in one app")
                        .font(typography.caption)
                        .foregroundStyle(palette.secondaryInk)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .lineLimit(1)
                .padding(12)
                .background(palette.well, in: .rect(cornerRadius: 18))
            }
            Text(content.note)
                .font(typography.caption)
                .foregroundStyle(palette.secondaryInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16))
        .frame(width: 264)
        .frame(maxHeight: .infinity, alignment: .top)
        .background { PebbleCardSurface(theme: self) }
    }
}
