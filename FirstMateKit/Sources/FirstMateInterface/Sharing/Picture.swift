import AppKit
import SwiftUI

/// A view as it looks at one moment, sharp enough for a Retina display.
struct Picture {
    private static let scale: CGFloat = 2

    let image: NSImage
    let png: Data

    init?(of view: some View, in scheme: ColorScheme) {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
        guard let drawing = Self.bitmap(from: renderer) else { return nil }
        let bitmap = NSBitmapImageRep(cgImage: drawing)
        bitmap.size = CGSize(width: CGFloat(drawing.width) / Self.scale, height: CGFloat(drawing.height) / Self.scale)
        guard let png = bitmap.representation(using: .png, properties: [:]) else { return nil }
        self.png = png
        image = NSImage(size: bitmap.size)
        image.addRepresentation(bitmap)
    }

    /// Plain sRGB. The renderer's own image is HDR on a display that can show it, and many apps show
    /// such a picture washed out.
    private static func bitmap(from renderer: ImageRenderer<some View>) -> CGImage? {
        var image: CGImage?
        renderer.render(rasterizationScale: scale) { size, draw in
            guard
                let space = CGColorSpace(name: CGColorSpace.sRGB),
                let context = CGContext(
                    data: nil, width: Int((size.width * scale).rounded()), height: Int((size.height * scale).rounded()),
                    bitsPerComponent: 8, bytesPerRow: 0, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                )
            else { return }
            context.scaleBy(x: scale, y: scale)
            draw(context)
            image = context.makeImage()
        }
        return image
    }

    func copy() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setData(png, forType: .png)
        pasteboard.setData(image.tiffRepresentation, forType: .tiff)
    }
}
