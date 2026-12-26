import CoreGraphics
import CoreVideo
import Foundation
import IOSurface

/// A short stretch of a performance, drawn ahead of time.
nonisolated struct MascotClip: Sendable {
    /// In pixels. A smaller movement cannot be seen.
    private static let smallestMovement = 0.3

    /// In pixels. Above this size, the frames for a whole period of the quiet loop take too much memory, so a clip never
    /// repeats and the mascot is redrawn for as long as it is visible. That is acceptable because a mascot this large
    /// has a window to itself that is soon closed.
    private static let largestRepeatingSize: CGFloat = 320

    /// Each is shown until the date of the next, and the last until `end`.
    let frames: [(date: Date, image: IOSurface)]
    let end: Date
    let repeats: Bool

    @concurrent
    static func drawing(
        _ performance: MascotPerformance, from start: Date, size: CGFloat, scale: CGFloat
    ) async -> MascotClip {
        let pixels = size * scale, isLarge = pixels > largestRepeatingSize
        let upcoming = performance.frames(
            from: start, span: isLarge ? 0.3 : 1, repeatsWhenQuiet: !isLarge,
            movingAtLeast: smallestMovement * MascotScene.frame.width / pixels
        )
        return MascotClip(
            frames: upcoming.frames.map { ($0.date, image(of: $0.pose, size: size, scale: scale)) },
            end: upcoming.end, repeats: upcoming.repeats
        )
    }

    /// Draws into an IOSurface because the window server reads it directly. Any other image would be copied for it,
    /// frame by frame.
    static func image(of pose: MascotPose, size: CGFloat, scale: CGFloat) -> IOSurface {
        let pixels = Int((size * scale).rounded(.up))
        let image = IOSurface(properties: [
            .width: pixels, .height: pixels, .bytesPerElement: 4, .pixelFormat: kCVPixelFormatType_32BGRA,
        ])!
        let colors = CGColorSpace(name: CGColorSpace.sRGB)!
        IOSurfaceSetValue(image, kIOSurfaceColorSpace, colors.name!)
        image.lock(options: [], seed: nil)
        defer { image.unlock(options: [], seed: nil) }
        let context = CGContext(
            data: image.baseAddress, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: image.bytesPerRow,
            space: colors,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        )!
        context.translateBy(x: 0, y: CGFloat(pixels))
        context.scaleBy(x: scale, y: -scale)
        MascotScene.draw(pose, size: size, in: context)
        return image
    }
}
