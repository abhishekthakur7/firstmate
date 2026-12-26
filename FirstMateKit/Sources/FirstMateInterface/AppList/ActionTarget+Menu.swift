import AppKit
import FirstMateDesign
import FirstMateReadings

extension ActionTarget {
    init<Figures>(_ usage: AppUsage<Figures>) {
        self.init(app: usage.app, processes: usage.processes.map(\.process))
    }

    /// - Parameters:
    ///   - figure: The row's leading figure, as the list shows it.
    ///   - showOpenFiles: Left out where a long list has no room.
    func menuItems(figure: String, showOpenFiles: (() -> Void)? = nil) -> [TableMenuItem] {
        let openFiles = showOpenFiles.map { [TableMenuItem(OpenFilesWording.menuTitle, perform: $0)] } ?? []
        var copies = [
            TableMenuItem(isWholeApp ? "Name and Total" : "Name and Figure") { NSPasteboard.copy("\(name), \(figure)") },
            TableMenuItem("Name") { NSPasteboard.copy(name) },
        ]
        if processes.count == 1, let process = processes.first {
            copies.append(TableMenuItem("PID") { NSPasteboard.copy(String(process.id.pid)) })
        }
        guard let path else { return openFiles + [TableMenuItem("Copy", items: copies)] }
        copies.append(TableMenuItem("Path") { NSPasteboard.copy(path) })
        return [
            TableMenuItem("Show in Finder") {
                NSWorkspace.shared.activateFileViewerSelecting([URL(filePath: path)])
            },
        ] + openFiles + [TableMenuItem("Copy", items: copies)]
    }

    /// `nil` for macOS as a whole, and for a process whose path macOS withholds.
    private var path: String? {
        let path = switch app {
        case _ where !isWholeApp: processes.first?.executablePath ?? ""
        case .application(let path), .tool(let path): path
        case .macOS: ""
        }
        return path.isEmpty ? nil : path
    }
}
