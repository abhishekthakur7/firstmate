import SwiftUI

extension PebbleTheme {
    func onboarding(_ content: OnboardingShell) -> some View {
        VStack(spacing: 0) {
            Group {
                switch content.scene {
                case .greeting: greeting(content)
                case .task: task(content)
                case .showcase: showcase(content)
                case .farewell: farewell(content)
                }
            }
            .frame(maxHeight: .infinity)
            HStack(spacing: 12) {
                PebbleSteps(theme: self, step: content.progress.step, count: content.progress.count)
                Spacer()
                if let back = content.back { button(back, .quiet) }
                if let skip = content.skip { button(skip, .quiet) }
                button(content.next, .prominent).keyboardShortcut(.defaultAction)
            }
            .padding(EdgeInsets(top: 14, leading: 32, bottom: 24, trailing: 28))
        }
    }

    private func greeting(_ content: OnboardingShell) -> some View {
        VStack(spacing: 8) {
            Mascot(.steady, size: 270).environment(\.mascotMoment, .firstLaunch)
            Text(content.title).font(.system(size: 40, weight: .semibold, design: .rounded))
            lead(content.detail, size: 18).frame(maxWidth: 500)
        }
        .multilineTextAlignment(.center)
    }

    private func task(_ content: OnboardingShell) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                Mascot(.steady, size: 92)
                heading(content)
            }
            .frame(width: 500, alignment: .leading)
            content.content.frame(width: 500)
            Spacer(minLength: 0)
        }
        .padding(.top, 4)
    }

    private func showcase(_ content: OnboardingShell) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            heading(content)
            content.content.padding(.top, 10)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 34)
        .padding(.top, 4)
    }

    private func farewell(_ content: OnboardingShell) -> some View {
        VStack(spacing: 8) {
            Mascot(.happy, size: 200)
            Text(content.title).font(.system(size: 33, weight: .semibold, design: .rounded))
            lead(content.detail, size: 15.5).frame(maxWidth: 410)
            content.content.padding(.top, 14)
        }
        .multilineTextAlignment(.center)
    }

    private func heading(_ content: OnboardingShell) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(content.title).font(.system(size: 26, weight: .semibold, design: .rounded))
            lead(content.detail, size: 14.5)
        }
    }

    private func lead(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size))
            .lineSpacing(3)
            .foregroundStyle(palette.secondaryInk)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func button(_ action: TitledAction, _ kind: PebbleButtonStyle.Kind) -> some View {
        Button(action.title, action: action.perform)
            .buttonStyle(PebbleButtonStyle(theme: self, kind: kind, height: 40))
    }

    func setupList(_ content: SetupList) -> some View {
        VStack(spacing: 9) {
            ForEach(content.rows) { row in
                HStack(spacing: 13) {
                    PebbleBadge(symbol: row.symbol, color: palette.hue(of: row.subject), size: 38)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(row.title).font(.system(size: 14.5, weight: .semibold))
                        Text(row.note)
                            .font(typography.caption)
                            .foregroundStyle(palette.secondaryInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    row.control
                }
                .padding(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 14))
                .background { PebbleCardSurface(theme: self, radius: 20) }
            }
        }
    }

    @ViewBuilder func permissionControl(_ content: PermissionControl) -> some View {
        switch content.status {
        case .notAsked:
            Button("Allow…", action: content.ask)
                .buttonStyle(PebbleButtonStyle(theme: self, kind: .prominent, height: 28))
        case .waiting:
            Text("Waiting for your answer").font(typography.caption).foregroundStyle(palette.tertiaryInk)
        case .allowed:
            Label("Allowed", systemImage: "checkmark")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Self.goodInk)
                .padding(.horizontal, 10)
                .frame(height: 28)
                .background(Self.goodFill, in: .capsule)
        case .refused:
            VStack(alignment: .trailing, spacing: 6) {
                Text("Not allowed")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Self.cautionInk)
                    .padding(.horizontal, 9)
                    .frame(height: 20)
                    .background(Self.cautionFill, in: .capsule)
                Button("Open System Settings", action: content.openSettings).buttonStyle(PillButtonStyle())
            }
        }
    }
}
