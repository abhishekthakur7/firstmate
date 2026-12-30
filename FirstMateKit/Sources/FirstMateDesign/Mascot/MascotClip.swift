import CoreGraphics
import CoreVideo
import Foundation
import IOSurface

/// A short stretch of a performance, drawn ahead of time.
nonisolated struct MascotClip: Sendable {
    /// In pixels. A smaller movement cannot be seen.
    private static let smallestMovement = 0.3

    /// In points. Above this size, the frames for a whole period of the quiet loop take too much memory on a Retina
    /// display, so the mascot has to hold still instead.
    static let largestRepeatingSize: CGFloat = 160

    /// Each is shown until the date of the next, and the last until `end`.
    let frames: [(date: Date, image: IOSurface)]
    let end: Date
    let ending: MascotPerformance.Frames.Ending

    @concurrent
    static func drawing(
        _ performance: MascotPerformance, from start: Date, size: CGFloat, scale: CGFloat
    ) async -> MascotClip {
        let upcoming = performance.frames(
            from: start, span: size > largestRepeatingSize ? 0.3 : 1,
            movingAtLeast: smallestMovement * MascotScene.frame.width / (size * scale)
        )
        return MascotClip(
            frames: upcoming.frames.map { ($0.date, image(of: $0.pose, size: size, scale: scale)) },
            end: upcoming.end, ending: upcoming.ending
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
