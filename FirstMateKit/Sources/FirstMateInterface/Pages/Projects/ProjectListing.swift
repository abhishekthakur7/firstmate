import AppKit
import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct ProjectListing: View {
    @Environment(\.theme) private var theme
    @Environment(\.contentScale) private var scale
    @Environment(ActionFlow.self) private var actions
    let projects: [ProjectStatus]
    let board: ProjectBoard

    private var wording: ProjectWording { ProjectWording(voice: theme.voice) }

    var body: some View {
        let idle = projects.flatMap(\.servers).filter { $0.isIdle && !actions.isStopping($0.server) }
        if !idle.isEmpty {
            StatusBanner(
                title: wording.idleTitle(idle, scale: scale),
                detail: wording.idleDetail(idle, scale: scale),
                tone: .idle,
                mascot: .asleep,
                remedy: .init(title: "Stop Idle…") {
                    actions.request(StopRequest(scope: .idle(isStillIdle: board.isIdle), servers: idle))
                }
            )
        } else if scale == .full {
            PageOpening(wording.opening(for: projects))
        }
        ProjectList(projects.map(entry))
    }

    private func entry(for status: ProjectStatus) -> ProjectList.Project {
        let folder = status.project.folder
        return ProjectList.Project(
            id: status.id,
            name: status.project.name,
            detail: wording.detail(of: status),
            status: wording.status(of: status),
            value: wording.memory(status.memory),
            stop: stop(status.servers, title: "Stop All…", scope: .project(status.project.name)),
            reveal: { reveal(folder) },
            menuItems: [
                TableMenuItem("Show in Finder") { reveal(folder) },
                TableMenuItem("Copy Path") { NSPasteboard.copy(folder) },
            ],
            servers: status.servers.map(entry)
        )
    }

    private func entry(for status: ServerStatus) -> ProjectList.Server {
        let server = status.server
        return ProjectList.Server(
            id: status.id,
            kind: server.kind,
            subject: server.runtime.subject,
            name: server.name,
            detail: scale == .full ? wording.detail(of: status, now: .now) : wording.shortDetail(of: status, now: .now),
            note: "\(server.command.text)\n\(server.folder.abbreviatingHome)",
            ports: server.ports.map { entry(for: $0, of: server) },
            value: wording.memory(status.memory),
            stop: stop([status], title: "Stop…", scope: .server),
            menuItems: server.ports.map { port in
                TableMenuItem("Port " + String(port), items: menuItems(for: port, of: server))
            } + [
                TableMenuItem("Show Folder in Finder") { reveal(server.folder) },
                TableMenuItem("Copy", items: [
                    TableMenuItem("Command") { NSPasteboard.copy(server.command.text) },
                    TableMenuItem("Folder") { NSPasteboard.copy(server.folder) },
                    TableMenuItem("PID") { NSPasteboard.copy(String(server.id.pid)) },
                ]),
            ]
        )
    }

    private func entry(for port: UInt16, of server: DevServer) -> ProjectList.Port {
        let address = address(of: port, on: server)
        let isDatabase = server.isDatabase
        return ProjectList.Port(
            port,
            label: isDatabase ? "Copy address of port \(String(port))" : "Open port \(String(port)) in browser",
            note: (isDatabase ? "Copy " : "Open ") + address,
            perform: { if isDatabase { NSPasteboard.copy(address) } else { open(address) } },
            menuItems: menuItems(for: port, of: server)
        )
    }

    private func menuItems(for port: UInt16, of server: DevServer) -> [TableMenuItem] {
        let address = address(of: port, on: server)
        return (server.isDatabase ? [] : [TableMenuItem("Open in Browser") { open(address) }]) + [
            TableMenuItem("Copy Address") { NSPasteboard.copy(address) },
            TableMenuItem("Copy Port") { NSPasteboard.copy(String(port)) },
        ]
    }

    private func address(of port: UInt16, on server: DevServer) -> String {
        (server.isDatabase ? "" : "http://") + "localhost:" + String(port)
    }

    private func open(_ address: String) {
        if let url = URL(string: address) { NSWorkspace.shared.open(url) }
    }

    private func stop(_ servers: [ServerStatus], title: String, scope: StopRequest.Scope) -> ProjectList.Stop {
        let isStopping = servers.contains { actions.isStopping($0.server) }
        return ProjectList.Stop(title: isStopping ? "Stopping…" : title, isEnabled: !isStopping) {
            actions.request(StopRequest(scope: scope, servers: servers))
        }
    }

    private func reveal(_ folder: String) {
        NSWorkspace.shared.activateFileViewerSelecting([URL(filePath: folder, directoryHint: .isDirectory)])
    }
}
