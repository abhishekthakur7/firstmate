import SwiftUI

extension NativeTheme {
    @ViewBuilder func projectList(_ content: ProjectList) -> some View {
        switch content.scale {
        case .full:
            VStack(spacing: metrics.cardSpacing) {
                ForEach(content.projects) { card(for: $0) }
            }
        case .compact:
            PopoverCard {
                VStack(spacing: 0) {
                    ForEach(content.projects) { project in
                        ForEach(project.servers) { server in
                            compactRow(for: server, in: project)
                                .overlay(alignment: .top) {
                                    let isFirst = project.id == content.projects.first?.id
                                        && server.id == project.servers.first?.id
                                    if !isFirst { palette.line.frame(height: 1) }
                                }
                        }
                    }
                }
            }
        }
    }

    private func card(for project: ProjectList.Project) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                folder(size: 17)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 6) {
                        Text(project.name).font(typography.emphasis)
                        RevealButton(reveal: project.reveal).font(typography.caption)
                    }
                    Text(project.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 0)
                if let status = project.status { badge(for: status) }
                Text(project.value).fontWeight(.semibold).frame(minWidth: 70, alignment: .trailing)
                stopButton(project.stop).frame(width: 82, alignment: .trailing)
            }
            .frame(height: 50)
            .contentShape(.rect)
            .contextMenu { TableMenuItems(items: project.menuItems) }
            ForEach(project.servers) { row(for: $0) }
        }
        .font(typography.body)
        .lineLimit(1)
        .padding(EdgeInsets(top: 4, leading: 14, bottom: 2, trailing: 14))
        .background(palette.card, in: .rect(cornerRadius: metrics.cardRadius))
    }

    private func row(for server: ProjectList.Server) -> some View {
        HStack(spacing: 10) {
            Text(server.kind)
                .font(.system(size: 11, weight: .semibold))
                .padding(.horizontal, 6)
                .frame(width: 62, height: 18)
                .background(palette.hue(of: server.subject).opacity(0.18), in: .capsule)
            VStack(alignment: .leading, spacing: 0) {
                Text(server.name)
                Text(server.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
            }
            Spacer(minLength: 0)
            portButtons(for: server, limit: server.ports.count > 2 ? 1 : 2)
            Text(server.value).frame(minWidth: 70, alignment: .trailing)
            stopButton(server.stop).frame(width: 82, alignment: .trailing)
        }
        .padding(.leading, 30)
        .frame(height: 44)
        .contentShape(.rect)
        .overlay(alignment: .top) { palette.line.frame(height: 1) }
        .help(server.note)
        .contextMenu { TableMenuItems(items: server.menuItems) }
    }

    private func compactRow(for server: ProjectList.Server, in project: ProjectList.Project) -> some View {
        HStack(spacing: 8) {
            folder(size: 15)
            VStack(alignment: .leading, spacing: 0) {
                Text(project.name)
                Text(server.detail).font(typography.caption).foregroundStyle(palette.secondaryInk)
            }
            Spacer(minLength: 0)
            portButtons(for: server, limit: 1)
            Text(server.value).font(typography.label).frame(minWidth: 48, alignment: .trailing)
            Button(action: server.stop.perform) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(palette.secondaryInk)
                    .frame(width: 20, height: 20)
                    .background(controls.fill, in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .disabled(!server.stop.isEnabled)
            .opacity(server.stop.isEnabled ? 1 : 0.45)
            .help(server.stop.title)
            .accessibilityLabel(server.stop.title)
        }
        .lineLimit(1)
        .frame(height: 48)
        .contentShape(.rect)
        .help(server.note)
        .contextMenu { TableMenuItems(items: server.menuItems) }
    }

    private func folder(size: CGFloat) -> some View {
        Image(systemName: "folder.fill")
            .font(.system(size: size))
            .foregroundStyle(palette.hue(of: .projects))
            .frame(width: size + 4)
    }

    private func stopButton(_ stop: ProjectList.Stop) -> some View {
        Button(stop.title, action: stop.perform)
            .buttonStyle(PillButtonStyle())
            .disabled(!stop.isEnabled)
            .opacity(stop.isEnabled ? 1 : 0.45)
    }

    private func portButtons(for server: ProjectList.Server, limit: Int) -> some View {
        PortButtons(
            ports: server.ports, limit: limit, font: .system(size: 12, weight: .semibold), height: 18,
            ink: palette.secondaryInk, fill: controls.fill
        )
    }

    private func badge(for status: ProjectList.Status) -> some View {
        let color = switch status.tone {
        case .idle: (ink: Self.cautionInk, fill: Color.orange)
        case .working: (ink: Self.goodInk, fill: Color.green)
        }
        return Text(status.text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(color.ink)
            .padding(.horizontal, 8)
            .frame(height: 18)
            .background(color.fill.opacity(0.15), in: .capsule)
    }
}
