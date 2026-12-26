import AppKit
import SwiftUI

extension Image {
    /// At its usual size an icon is drawn from its smallest version, which is too coarse for a picture that
    /// leaves the app.
    init(largeIcon icon: NSImage) {
        icon.size = NSSize(width: 128, height: 128)
        self.init(nsImage: icon)
    }

    /// Read from the bundle because `NSApplication.applicationIconImage` comes out torn when SwiftUI resizes it.
    static var firstMateIcon: Image {
        Image(largeIcon: NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath))
    }
}
