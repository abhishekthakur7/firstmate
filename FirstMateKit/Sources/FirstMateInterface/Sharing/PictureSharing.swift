import AppKit
import FirstMateDesign
import FirstMateReadings
import Observation
import SwiftUI
import UniformTypeIdentifiers

@Observable
public final class PictureSharing {
    struct ShareCard {
        let light: Picture
        let dark: Picture
        let date: Date
    }

    private static let shareCardWidth: CGFloat = 860
    private static let overviewWidth: CGFloat = 960

    private let readings: OverviewReadings
    private let look: LookPreferences
    private let history: HistoryLibrary
    private let alerts: AlertCenter
    private(set) var card: ShareCard?
    /// True for a moment after a picture was copied.
    private(set) var hasJustCopied = false
    private var endOfNotice: Task<Void, Never>?

    public init(
        readings: OverviewReadings,
        look: LookPreferences,
        history: HistoryLibrary,
        alerts: AlertCenter
    ) {
        self.readings = readings
        self.look = look
        self.history = history
        self.alerts = alerts
    }

    func openCard() {
        Task { await drawCard() }
    }

    private func drawCard() async {
        let date = Date.now
        let gpuHistory = await gpuHistory(at: date)
        let page = page(width: Self.shareCardWidth, at: date) {
            MacStatus(readings: readings)
            ReadingCards(readings: readings, gpuHistory: gpuHistory)
        }
        guard let light = Picture(of: page, in: .light), let dark = Picture(of: page, in: .dark) else {
            return reportFailedDrawing()
        }
        card = ShareCard(light: light, dark: dark, date: date)
    }

    func closeCard() {
        card = nil
    }

    func copyOverview() async {
        await alerts.refreshRecent()
        let gpuHistory = await gpuHistory(at: .now)
        let topApps = await TopAppsToday(from: history, at: .now)
        let isDark = NSApplication.shared.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        let page = page(width: Self.overviewWidth, at: .now) {
            OverviewCards(readings: readings, gpuHistory: gpuHistory, topApps: topApps)
        }
        guard let picture = Picture(of: page, in: isDark ? .dark : .light) else { return reportFailedDrawing() }
        copy(picture)
    }

    func copy(_ picture: Picture) {
        picture.copy()
        hasJustCopied = true
        endOfNotice?.cancel()
        endOfNotice = Task {
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled { hasJustCopied = false }
        }
        // Otherwise the closing dialog, whose focus VoiceOver reads out, would cut it short.
        var announcement = AttributedString("Copied")
        announcement.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(announcement).post()
    }

    private func reportFailedDrawing() {
        let alert = NSAlert()
        alert.messageText = "First Mate can’t draw the picture."
        alert.informativeText = "Try again in a moment."
        alert.runQuittableModal()
    }

    private func gpuHistory(at date: Date) async -> [HistoryPeriod: PeriodSummary] {
        await history.summaries(of: GPUReading.id, over: [.today], at: date)
    }

    /// Returns whether the picture was saved. The user may cancel the panel.
    func save(_ picture: Picture, from date: Date) async -> Bool {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        let time = date.formatted(.verbatim(
            "\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits) at \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)).\(minute: .twoDigits)",
            timeZone: .current, calendar: Calendar(identifier: .gregorian)
        ))
        panel.nameFieldStringValue = "First Mate \(time)"
        // AppKit otherwise refuses to quit for a logout or an update while the panel is open.
        panel.preventsApplicationTerminationWhenModal = false
        let answer = if let window = NSApplication.shared.keyWindow {
            await panel.beginSheetModal(for: window)
        } else {
            await panel.begin()
        }
        guard answer == .OK, let file = panel.url else { return false }
        do {
            try picture.png.write(to: file)
            return true
        } catch {
            NSAlert(error: error).runQuittableModal()
            return false
        }
    }

    private func page(width: CGFloat, at date: Date, @ViewBuilder content: () -> some View) -> some View {
        PicturePage(
            icon: .firstMateIcon,
            title: "First Mate",
            detail: [readings.cpu.snapshot?.current.chipName, date.formatted(date: .long, time: .shortened)]
                .compactMap(\.self).joined(separator: " · "),
            width: width,
            content: content
        )
        .look(look)
        .environment(history)
        .environment(alerts)
    }
}
