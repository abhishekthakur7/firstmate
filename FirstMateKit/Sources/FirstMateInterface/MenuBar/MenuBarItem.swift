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

        fileprivate func looksLike(_ other: Contents) -> Bool {
            guard display == other.display, spacing == other.spacing, themeID == other.themeID else { return false }
            // The icon stands for all readings together, however many there are.
            if display == .icon {
                return readings.contains(where: \.isProblem) == other.readings.contains(where: \.isProblem)
            }
            return readings.elementsEqual(other.readings) { $0.looksLike($1, in: display) }
        }
    }

    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let clicked: (MenuBarItem, MenuBarReading.ID?) -> Void
    private var contents: Contents?
    private var picture: MenuBarPicture?

    /// - Parameters:
    ///   - name: The name under which macOS remembers where the user dragged the item. Without one, macOS goes
    ///     by the order in which items appear.
    ///   - clicked: Receives the reading that the click is for, or `nil` if it is for none in particular.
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
        let label = Self.accessibilityLabel(for: contents.readings)
        if label != item.button?.accessibilityLabel() { item.button?.setAccessibilityLabel(label) }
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
        clicked(self, picture?.reading(at: pointerX))
    }

    /// Across the picture. The click itself always claims the middle of the item, so only the pointer tells where
    /// it was pressed. Nil when pressed without it, as by VoiceOver.
    private var pointerX: CGFloat? {
        guard let picture, let button = item.button, let window = button.window,
              window.frame.containsPointer(at: NSEvent.mouseLocation) else { return nil }
        let x = button.convert(window.convertPoint(fromScreen: NSEvent.mouseLocation), from: nil).x
        return x - (button.bounds.width - picture.size.width) / 2
    }

    private static func accessibilityLabel(for readings: [MenuBarReading]) -> String {
        let phrases = readings.map { $0.spokenText + ($0.isProblem ? ", needs attention" : "") }
        return "First Mate. " + phrases.joined(separator: ". ")
    }
}
