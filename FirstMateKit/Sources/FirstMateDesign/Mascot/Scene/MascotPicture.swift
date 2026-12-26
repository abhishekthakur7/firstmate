import SwiftUI

struct MascotPicture: View {
    let pose: MascotPose

    var body: some View {
        Canvas { context, size in
            context.withCGContext { MascotScene.draw(pose, size: size.width, in: $0) }
        }
    }
}
