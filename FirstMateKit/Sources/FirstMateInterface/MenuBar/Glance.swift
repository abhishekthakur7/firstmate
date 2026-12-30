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
        /// For VoiceOver in the menu bar, when `value` has symbols or units that it cannot read out well.
        var spokenValue: String?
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
        var widestValue = "100%"
        var widestCompactValue = "100%"
    }

    private let currentLabel: @MainActor () -> Label
    /// `nil` until the first reading is in.
    let menuBar: @MainActor (Voice) -> Figure?
    let row: @MainActor (Voice) -> Figure?
    let tab: () -> AnyView

    /// Can change with the readings: a Mac without a battery shows its power there.
    var label: Label { currentLabel() }

    /// - Parameter label: Evaluated anew each time it is shown.
    init<Value: Reading>(
        _ live: LiveReading<Value>,
        label: @autoclosure @escaping @MainActor () -> Label,
        menuBar: @escaping @MainActor (ReadingSnapshot<Value>, Voice) -> Figure,
        row: @escaping @MainActor (ReadingSnapshot<Value>, Voice) -> Figure,
        @ViewBuilder tab: @escaping (ReadingSnapshot<Value>) -> some View
    ) {
        currentLabel = label
        self.menuBar = { voice in live.snapshot.map { menuBar($0, voice) } }
        self.row = { voice in live.snapshot.map { row($0, voice) } }
        self.tab = { AnyView(LiveContent(live: live, content: tab)) }
    }

    init<Value: Reading>(
        _ live: LiveReading<Value>,
        label: @autoclosure @escaping @MainActor () -> Label,
        figure: @escaping @MainActor (ReadingSnapshot<Value>, Voice) -> Figure,
        @ViewBuilder tab: @escaping (ReadingSnapshot<Value>) -> some View
    ) {
        self.init(live, label: label(), menuBar: figure, row: figure, tab: tab)
    }
}
