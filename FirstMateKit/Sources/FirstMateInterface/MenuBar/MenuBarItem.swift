import AppKit
import FirstMateDesign

/// One item in the menu bar, showing one or more readings. SwiftUI's own menu bar scene cannot tell
/// which reading was clicked, so this one is built on AppKit.
final class MenuBarItem: NSObject {
    struct Contents: Equatable {
        let readings: [MenuBarReading]
        let display: MenuBarDisplay
        let spacing: Double
        let themeID: String

        /// The icon shows no figures, only whether any of them is a problem.
        fileprivate func looksLike(_ other: Contents) -> Bool {
            if self == other { return true }
            return display == .icon && other.display == .icon && spacing == other.spacing && themeID == other.themeID
                && readings.contains(where: \.isProblem) == other.readings.contains(where: \.isProblem)
        }
    }

    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let clicked: (MenuBarItem, MenuBarReading.ID?) -> Void
    private var contents: Contents?
    private var picture: MenuBarPicture?

    /// - Parameters:
    ///   - name: The name under which macOS remembers where the user dragged the item. Without one, macOS goes
    ///     by the order in which items appear.
    ///   - clicked: Receives the reading under the pointer, or `nil` if there is none.
    init(name: String?, clicked: @escaping (MenuBarItem, MenuBarReading.ID?) -> Void) {
        self.clicked = clicked
        super.init()
        if let name { item.autosaveName = name }
        item.button?.target = self
        item.button?.action = #selector(click)
    }

    /// Every new picture costs macOS a redraw of the menu bar, so one that would look the same is skipped.
    func show(_ contents: Contents, style: MenuBarStyle) {
        guard contents != self.contents else { return }
        let looksTheSame = self.contents.map(contents.looksLike) ?? false
        self.contents = contents
        item.button?.setAccessibilityLabel(Self.accessibilityLabel(for: contents.readings))
        if looksTheSame { return }
        let picture = MenuBarPicture(
            readings: contents.readings, display: contents.display, spacing: contents.spacing, style: style
        )
        self.picture = picture
        if item.length != picture.size.width { item.length = picture.size.width }
        item.button?.image = picture.image
    }

    func remove() {
        NSStatusBar.system.removeStatusItem(item)
    }

    /// In screen coordinates.
    var frame: CGRect? { item.button?.window?.frame }

    var isHighlighted = false {
        didSet {
            // The button drops its highlight once the click that led here is over.
            Task { item.button?.highlight(isHighlighted) }
        }
    }

    @objc private func click() {
        clicked(self, readingUnderPointer)
    }

    private var readingUnderPointer: MenuBarReading.ID? {
        guard let contents, let picture, let button = item.button else { return nil }
        if contents.readings.count == 1 { return contents.readings[0].id }
        // The click itself always claims the middle of the item. Pressed without the pointer, as by
        // VoiceOver, the item has no reading to offer.
        guard let window = button.window, window.frame.contains(NSEvent.mouseLocation) else { return nil }
        let x = button.convert(window.convertPoint(fromScreen: NSEvent.mouseLocation), from: nil).x
        return picture.reading(at: x - (button.bounds.width - picture.size.width) / 2)
    }

    private static func accessibilityLabel(for readings: [MenuBarReading]) -> String {
        let phrases = readings.map { "\($0.label) \($0.value)\($0.isProblem ? ", under pressure" : "")" }
        return "First Mate. " + phrases.joined(separator: ". ")
    }
}
