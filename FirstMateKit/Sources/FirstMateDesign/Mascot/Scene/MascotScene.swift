import CoreGraphics

/// Draws one pose of Biscuit, the boat, the crew and the weather. Coordinates are in units of ``frame``.
nonisolated struct MascotScene {
    static let frame = CGRect(x: 0, y: -6, width: 240, height: 240)
    static let waveLength = 48.0
    /// Where the middle of the boat meets the water. Everything aboard is drawn from here.
    static let boatOrigin = CGPoint(x: 120, y: 186)
    /// Below this width the scene leaves out fine lines and draws the others thicker.
    private static let smallestDetailedWidth: CGFloat = 72

    let pose: MascotPose
    let isSmall: Bool
    let sketch: Sketch

    /// Draws into the square of a width of `size` at the origin of a context whose y axis points down.
    static func draw(_ pose: MascotPose, size: CGFloat, in context: CGContext) {
        context.saveGState()
        context.clip(to: CGRect(x: 0, y: 0, width: size, height: size))
        context.scaleBy(x: size / frame.width, y: size / frame.height)
        context.translateBy(x: -frame.minX, y: -frame.minY)
        MascotScene(pose: pose, isSmall: size < smallestDetailedWidth, sketch: Sketch(context)).draw()
        context.restoreGState()
    }

    /// Draws a single mouse, with its feet at the origin.
    static func drawMouse(isSmall: Bool, in context: CGContext) {
        let scene = MascotScene(pose: MascotPose(), isSmall: isSmall, sketch: Sketch(context))
        scene.drawMouse(Mouse(shirt: .teal, x: 0, y: 0))
    }

    private func draw() {
        drawSky()
        sketch.clipped(to: Self.pool, draw: drawSeaBehind)
        sketch.clipped(to: Self.aboveSea) {
            drawPier()
            onBoat(draw: drawBehindRail)
            drawRaft()
            onBoat(draw: drawInFrontOfRail)
        }
        sketch.clipped(to: Self.pool, draw: drawSeaInFront)
        drawWake()
        drawPouredWater()
        drawSplash("splash1")
        drawSplash("splash2")
        drawCloud()
        drawFog()
        drawSnores()
    }

    private func onBoat(draw: () -> Void) {
        let scale = pose["boat.s"]
        sketch.faded(pose["boat.o"]) {
            sketch.at(
                Self.boatOrigin.x + pose["boat.x"], Self.boatOrigin.y + pose["boat.y"],
                turned: pose["boat.r"], scaled: (scale, scale), draw: draw
            )
        }
    }

    private func drawBehindRail() {
        drawHullInside()
        drawTail()
        drawCheese()
        drawCurledBody()
        sketch.clipped(to: Self.insideBoat) {
            drawBody()
            if !isHeadInFront { drawHead() }
            drawCrew("mouse1", "mouse3")
        }
        drawParasol()
        sketch.clipped(to: Self.insideBoat) { drawCrew("mouse2") }
        drawHoppingMice()
    }

    private func drawInFrontOfRail() {
        drawHull()
        drawWrappedTail()
        drawOars()
        drawArms()
        if isHeadInFront { drawHead() }
        drawSweat()
    }

    private var isHeadInFront: Bool { pose["head.inFront"] > 0.5 }

    private static let pool = Outline(
        "M30,60V160C6,168 -3,182 4,196C18,224 66,232 120,232C174,232 222,224 236,196C243,182 234,168 210,160V60Z"
    )
    private static let aboveSea = Outline(
        "M-300,-300H540V180H240C232,214 180,229 120,229C60,229 8,214 0,180H-300Z"
    )
    private static let insideBoat = Outline("M-300,-400H300V-45H91Q44,-22 0,-22Q-44,-22 -91,-45H-300Z")
}
