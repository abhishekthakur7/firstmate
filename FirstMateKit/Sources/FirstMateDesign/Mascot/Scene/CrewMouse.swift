import SwiftUI

/// One of Biscuit's crew. Mice stand for processes, and the same shirt means the same app.
struct CrewMouse: View {
    private static let bounds = CGRect(x: -19, y: -43, width: 40, height: 44)

    let height: CGFloat
    var looksLeft = false

    var body: some View {
        Canvas { context, size in
            let scale = size.height / Self.bounds.height
            context.scaleBy(x: looksLeft ? -scale : scale, y: scale)
            context.translateBy(x: -(looksLeft ? Self.bounds.maxX : Self.bounds.minX), y: -Self.bounds.minY)
            context.withCGContext { MascotScene.drawMouse(isSmall: height < 40, in: $0) }
        }
        .frame(width: height * Self.bounds.width / Self.bounds.height, height: height)
        .accessibilityHidden(true)
    }
}
