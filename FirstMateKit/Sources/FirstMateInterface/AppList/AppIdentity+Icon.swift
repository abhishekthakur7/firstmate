import AppKit
import FirstMateReadings
import SwiftUI

extension AppIdentity {
    /// Loading an icon reads files, so the ones in use are kept.
    private static let icons = {
        let icons = NSCache<NSString, NSImage>()
        icons.countLimit = 200
        return icons
    }()

    var icon: Image {
        let key = path as NSString
        if let icon = Self.icons.object(forKey: key) { return Image(nsImage: icon) }
        let icon = picture
        Self.icons.setObject(icon, forKey: key)
        return Image(nsImage: icon)
    }

    var largeIcon: Image { Image(largeIcon: picture) }

    /// The computer's image is copied because `NSImage(named:)` hands out a shared one, which `largeIcon` would resize.
    private var picture: NSImage {
        switch self {
        case .macOS: NSImage(named: NSImage.computerName)?.copy() as? NSImage ?? NSImage()
        case .application, .tool: NSWorkspace.shared.icon(forFile: path)
        }
    }

    /// Empty for macOS.
    private var path: String {
        switch self {
        case .macOS: ""
        case .application(let path), .tool(let path): path
        }
    }
}
