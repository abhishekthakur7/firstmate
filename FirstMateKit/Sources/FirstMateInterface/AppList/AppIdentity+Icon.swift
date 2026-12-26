import AppKit
import FirstMateReadings
import SwiftUI

extension AppIdentity {
    private static var icons: [AppIdentity: Image] = [:]

    /// Loading an icon reads files, so each one is kept after its first use.
    var icon: Image {
        if let icon = Self.icons[self] { return icon }
        let icon = Image(nsImage: picture)
        Self.icons[self] = icon
        return icon
    }

    var largeIcon: Image { Image(largeIcon: picture) }

    /// The computer's image is copied because `NSImage(named:)` hands out a shared one, which `largeIcon` would resize.
    private var picture: NSImage {
        switch self {
        case .macOS: NSImage(named: NSImage.computerName)?.copy() as? NSImage ?? NSImage()
        case .application(let path), .tool(let path): NSWorkspace.shared.icon(forFile: path)
        }
    }
}
