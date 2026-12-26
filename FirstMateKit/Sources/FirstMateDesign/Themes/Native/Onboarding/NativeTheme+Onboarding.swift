import SwiftUI

extension NativeTheme {
    func onboarding(_ content: OnboardingShell) -> some View {
        VStack(spacing: 0) {
            Group {
                switch content.scene {
                case .greeting:
                    Mascot(.steady, size: 164).environment(\.mascotMoment, .firstLaunch)
                case .task, .showcase: EmptyView()
                case .farewell: Mascot(.steady, size: 164)
                }
            }
            .padding(.bottom, 6)
            Text(content.title).font(.system(size: 26, weight: .bold))
            Text(content.detail)
                .font(.system(size: 14))
                .foregroundStyle(palette.secondaryInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 480)
                .padding(.top, 6)
            if !content.facts.isEmpty { facts(content.facts).padding(.top, 30) }
            content.content.frame(width: 596).padding(.top, 24)
            Spacer(minLength: 0)
            footer(content)
        }
        .padding(.top, 16)
    }

    private func facts(_ facts: [OnboardingShell.Fact]) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(facts) { fact in
                HStack(alignment: .top, spacing: 16) {
                    Image(systemName: fact.symbol)
                        .font(.system(size: 25))
                        .foregroundStyle(palette.hue(of: fact.subject))
                        .frame(width: 34, height: 34)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(fact.title).font(typography.emphasis)
                        Text(fact.text)
                            .foregroundStyle(palette.secondaryInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .frame(width: 456, alignment: .leading)
    }

    private func footer(_ content: OnboardingShell) -> some View {
        ZStack {
            HStack(spacing: 6) {
                ForEach(1...content.progress.count, id: \.self) { step in
                    Circle()
                        .fill(step == content.progress.step ? palette.secondaryInk : palette.track)
                        .frame(width: 6, height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Step \(content.progress.step) of \(content.progress.count)")
            HStack(spacing: 8) {
                if let back = content.back { Button(back.title, action: back.perform) }
                Spacer()
                if let skip = content.skip { Button(skip.title, action: skip.perform) }
                Button(content.next.title, action: content.next.perform)
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
        }
        .padding(EdgeInsets(top: 16, leading: 24, bottom: 20, trailing: 24))
    }

    func setupList(_ content: SetupList) -> some View {
        VStack(spacing: 0) {
            ForEach(content.rows) { row in
                HStack(spacing: 12) {
                    NativeSymbolTile(
                        symbol: row.symbol, color: palette.hue(of: row.subject), size: 30, symbolSize: 15, radius: 8
                    )
                    VStack(alignment: .leading, spacing: 1) {
                        Text(row.title).font(typography.emphasis)
                        Text(row.note)
                            .font(typography.label)
                            .foregroundStyle(palette.secondaryInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    row.control
                }
                .padding(.vertical, 10)
                .frame(minHeight: 56)
                .overlay(alignment: .top) { separator(above: row, in: content.rows) }
            }
        }
        .padding(.horizontal, 14)
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
    }

    func permissionControl(_ content: PermissionControl) -> some View {
        HStack(spacing: 8) {
            switch content.status {
            case .notAsked:
                Text("Not set").foregroundStyle(palette.secondaryInk)
                Button("Allow…", action: content.ask).buttonStyle(PillButtonStyle())
            case .waiting:
                Text("Waiting for your answer").foregroundStyle(palette.secondaryInk)
            case .allowed:
                Label("Allowed", systemImage: "checkmark.circle.fill")
                    .fontWeight(.medium)
                    .foregroundStyle(Self.goodInk)
            case .refused:
                Text("Not allowed").foregroundStyle(Self.cautionInk)
                Button("Open System Settings…", action: content.openSettings).buttonStyle(PillButtonStyle())
            }
        }
        .font(typography.label)
    }
}
