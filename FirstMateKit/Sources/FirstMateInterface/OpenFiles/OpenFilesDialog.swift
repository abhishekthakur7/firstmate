import AppKit
import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct OpenFilesDialog: View {
    @Environment(\.theme) private var theme
    /// Nil while First Mate is still looking.
    let report: OpenFilesReport?
    let target: ActionTarget
    let actions: ActionFlow

    private var wording: OpenFilesWording { OpenFilesWording(voice: theme.voice) }

    var body: some View {
        Group {
            if let report { found(report) } else { looking }
        }
        .onChange(of: report == nil) { if let report { announce(report) } }
    }

    private func announce(_ report: OpenFilesReport) {
        // Otherwise the new buttons, whose focus VoiceOver reads out, would cut it short.
        var announcement = AttributedString(wording.title(for: report, on: target))
        announcement.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(announcement).post()
    }

    private var looking: some View {
        Dialog(
            icon: target.app.icon,
            title: wording.lookingTitle(for: target),
            message: "This can take a moment.",
            choices: [.init("Cancel", role: .cancel) { actions.closePrompt() }]
        ) {
            ProgressView().controlSize(.small).frame(maxWidth: .infinity).accessibilityLabel("Looking")
        }
    }

    private func found(_ report: OpenFilesReport) -> some View {
        let groups = report.entries
            .filter { !$0.files.paths.isEmpty || !$0.files.sockets.isEmpty }
            .map(group)
        return Dialog(
            icon: target.app.icon,
            title: wording.title(for: report, on: target),
            message: wording.message(for: report),
            choices: report.entries.isEmpty ? [done] : [lookAgain, done]
        ) {
            if !groups.isEmpty { OpenFilesList(groups) }
        }
    }

    private var done: Dialog.Choice { .init("Done", role: .standard) { actions.closePrompt() } }
    private var lookAgain: Dialog.Choice {
        .init("Look Again", role: .other) { actions.lookAgain(atOpenFilesOf: target) }
    }

    private func group(for entry: OpenFilesReport.Entry) -> OpenFilesList.Group {
        let files = entry.files
        return OpenFilesList.Group(
            id: entry.process.id,
            name: entry.process.name,
            number: String(entry.process.id.pid),
            detail: wording.summary(of: files),
            sections: [
                .init(title: "Network", count: files.socketCount, rows: files.sockets.map(row)),
                .init(title: "Files", count: files.paths.count, rows: files.paths.map(row)),
            ],
            note: wording.note(forOthers: files.otherCount)
        )
    }

    private func row(for path: String) -> OpenFilesList.Row {
        let url = URL(filePath: path)
        // The Finder does not show devices.
        let isDevice = path.hasPrefix("/dev/")
        return OpenFilesList.Row(
            id: path,
            title: url.lastPathComponent,
            detail: url.deletingLastPathComponent().path.abbreviatingHome,
            copyTitle: "Copy Path",
            copy: { NSPasteboard.copy(path) },
            reveal: isDevice ? nil : { NSWorkspace.shared.activateFileViewerSelecting([url]) }
        )
    }

    private func row(for group: OpenFiles.SocketGroup) -> OpenFilesList.Row {
        let copied: (title: String, text: String) = switch group.socket.purpose {
        case .listening(let port, _): ("Copy Port", String(port))
        case .connected(let remote), .connecting(let remote), .closing(let remote): ("Copy Address", remote.description)
        }
        return OpenFilesList.Row(
            id: group.socket,
            title: wording.title(of: group.socket),
            detail: wording.detail(of: group),
            copyTitle: copied.title,
            copy: { NSPasteboard.copy(copied.text) }
        )
    }
}
