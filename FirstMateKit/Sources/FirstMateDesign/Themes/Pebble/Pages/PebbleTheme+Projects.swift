import SwiftUI

extension PebbleTheme {
    @ViewBuilder func projectList(_ content: ProjectList) -> some View {
        switch content.scale {
        case .full:
            VStack(spacing: metrics.cardSpacing) {
                ForEach(content.projects) { card(for: $0) }
            }
        case .compact:
            VStack(spacing: 8) {
                ForEach(content.projects) { compactCard(for: $0) }
            }
        }
    }

    private func card(for project: ProjectList.Project) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 12) {
                PebbleBadge(symbol: "folder", color: palette.hue(of: .projects), size: 36)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 8) {
                        Text(project.name).font(.system(size: 15.5, weight: .semibold))
                        RevealButton(reveal: project.reveal)
                    }
                    Text(project.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 0)
                if let status = project.status { tag(for: status) }
                Text(project.value).font(typography.emphasis).frame(minWidth: 72, alignment: .trailing)
                Button(project.stop.title, action: project.stop.perform)
                    .buttonStyle(PebbleButtonStyle(theme: self, kind: .quiet, ink: palette.problem, height: 28))
                    .disabled(!project.stop.isEnabled)
                    .frame(width: 88, alignment: .trailing)
            }
            .padding(EdgeInsets(top: 2, leading: 4, bottom: 4, trailing: 4))
            .contentShape(.rect)
            .contextMenu { TableMenuItems(items: project.menuItems) }
            ForEach(project.servers) { row(for: $0) }
        }
        .lineLimit(1)
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 10, trailing: 14))
        .background { PebbleCardSurface(theme: self) }
    }

    private func row(for server: ProjectList.Server) -> some View {
        let hue = palette.hue(of: server.subject)
        return HStack(spacing: 12) {
            Text(server.kind)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(hue.mix(with: palette.ink, by: 0.4))
                .padding(.horizontal, 6)
                .frame(width: 66, height: 22)
                .background(hue.opacity(0.2), in: .capsule)
            Text(server.name).font(typography.emphasis).frame(width: 124, alignment: .leading)
            Text(server.detail)
                .font(typography.label)
                .foregroundStyle(palette.secondaryInk)
                .frame(maxWidth: .infinity, alignment: .leading)
            portButtons(for: server, limit: server.ports.count > 2 ? 1 : 2, height: 22)
            Text(server.value).font(typography.body).frame(minWidth: 60, alignment: .trailing)
            Button(server.stop.title, action: server.stop.perform)
                .buttonStyle(PebbleButtonStyle(theme: self, kind: .plain, height: 28))
                .disabled(!server.stop.isEnabled)
                .fixedSize()
                .frame(minWidth: 66, alignment: .trailing)
        }
        .padding(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 8))
        .frame(height: 46)
        .background(palette.well, in: .rect(cornerRadius: 15))
        .help(server.note)
        .contextMenu { TableMenuItems(items: server.menuItems) }
    }

    private func compactCard(for project: ProjectList.Project) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "folder").foregroundStyle(palette.hue(of: .projects))
                Text(project.name).fontWeight(.semibold)
                Spacer(minLength: 4)
                Text(project.value).font(typography.caption).foregroundStyle(palette.secondaryInk)
            }
            .font(.system(size: 13.5))
            .contentShape(.rect)
            .contextMenu { TableMenuItems(items: project.menuItems) }
            ForEach(project.servers) { server in
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 6) {
                            Text(server.name).font(typography.label)
                            portButtons(for: server, limit: 1, height: 18)
                        }
                        Text(server.detail).font(.system(size: 12)).foregroundStyle(palette.tertiaryInk)
                    }
                    Spacer(minLength: 0)
                    Button(server.stop.title, action: server.stop.perform)
                        .buttonStyle(PebbleButtonStyle(theme: self, kind: .quiet, height: 26))
                        .disabled(!server.stop.isEnabled)
                        .fixedSize()
                }
                .frame(height: 38)
                .contentShape(.rect)
                .help(server.note)
                .contextMenu { TableMenuItems(items: server.menuItems) }
            }
        }
        .lineLimit(1)
        .padding(EdgeInsets(top: 9, leading: 12, bottom: 6, trailing: 12))
        .background(palette.card, in: .rect(cornerRadius: 18))
    }

    private func portButtons(for server: ProjectList.Server, limit: Int, height: CGFloat) -> some View {
        PortButtons(
            ports: server.ports, limit: limit, font: .system(size: 12, weight: .semibold), height: height,
            ink: Color(light: 0x1B6A64, dark: 0x93DAD0), fill: Color(light: 0xDDEFEA, dark: 0x2C4340)
        )
    }

    private func tag(for status: ProjectList.Status) -> some View {
        let colors = switch status.tone {
        case .idle: (ink: Self.cautionInk, fill: Self.cautionFill)
        case .working: (ink: Self.goodInk, fill: Color(light: 0xDFF0E6, dark: 0x2D4437))
        }
        return Text(status.text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(colors.ink)
            .padding(.horizontal, 9)
            .frame(height: 22)
            .background(colors.fill, in: .capsule)
    }
}
