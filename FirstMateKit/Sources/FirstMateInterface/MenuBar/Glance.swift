import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

/// What the menu bar and its popover show of a page.
struct Glance {
    struct Figure {
        let value: String
        /// For the menu bar, when `value` is too wide to sit below its label.
        var compactValue: String?
        /// For the popover.
        var remark = ""
        let trend: Trend
        var isProblem = false
    }

    struct Label {
        /// "MEM"
        let short: String
        /// "Memory"
        let name: String
        /// False when the value explains itself.
        var isShownBesideValue = true
        /// The widest the values usually get, so that the menu bar can keep room for them.
        var widestValue = "88%"
        var widestCompactValue = "88%"
    }

    let label: Label
    /// `nil` until the first reading is in.
    let menuBar: @MainActor (Voice) -> Figure?
    let row: @MainActor (Voice) -> Figure?
    let tab: () -> AnyView

    init<Value: Reading>(
        _ live: LiveReading<Value>,
        label: Label,
        menuBar: @escaping @MainActor (ReadingSnapshot<Value>, Voice) -> Figure,
        row: @escaping @MainActor (ReadingSnapshot<Value>, Voice) -> Figure,
        @ViewBuilder tab: @escaping (ReadingSnapshot<Value>) -> some View
    ) {
        self.label = label
        self.menuBar = { voice in live.snapshot.map { menuBar($0, voice) } }
        self.row = { voice in live.snapshot.map { row($0, voice) } }
        self.tab = { AnyView(LiveContent(live: live, content: tab)) }
    }

    init<Value: Reading>(
        _ live: LiveReading<Value>,
        label: Label,
        figure: @escaping @MainActor (ReadingSnapshot<Value>, Voice) -> Figure,
        @ViewBuilder tab: @escaping (ReadingSnapshot<Value>) -> some View
    ) {
        self.init(live, label: label, menuBar: figure, row: figure, tab: tab)
    }
}
