import CoreGraphics

nonisolated extension MascotScene {
    func drawSeaBehind() {
        waves(shiftedBy: -pose["sea.phase"] / 2, at: 175) {
            sketch.fill(Self.water, .seaBehind)
            sketch.fill(Self.water, Self.farNight, opacity: pose["sky.night"] * 0.72)
            sketch.fill(Self.water, Self.farStorm, opacity: pose["sky.storm"] * 0.55)
            sketch.stroke(Self.crest, .foam, 2.4, opacity: 0.5)
        }
    }

    /// Drawn over the boat, so that it hides whatever is below the waterline.
    func drawSeaInFront() {
        waves(shiftedBy: pose["sea.phase"], at: 190) {
            sketch.fill(Self.water, Self.deep)
            sketch.fill(Self.water, Self.nearNight, opacity: pose["sky.night"] * 0.6)
            sketch.fill(Self.water, Self.nearStorm, opacity: pose["sky.storm"] * 0.4)
            sketch.stroke(Self.crest, .foam, isSmall ? 4.4 : 3.4, opacity: 0.92)
            if !isSmall { sketch.at(6, 6.4) { sketch.stroke(Self.crest, .seaBehind, 2, opacity: 0.45) } }
            sketch.stroke(Self.ripples, .seaBehind, 3, opacity: 0.5)
        }
    }

    private func waves(shiftedBy phase: Double, at waterline: Double, draw: () -> Void) {
        sketch.at(
            -phase.wrapped(to: 1) * Self.waveLength, waterline + pose["sea.y"],
            scaled: (1, pose["sea.amplitude"]), draw: draw
        )
    }

    /// Reaches a wave beyond either side of the scene, because it is shifted by up to a whole one.
    private static let crestOutline = "M-96,0" + String(repeating: "q12,-7 24,0t24,0", count: 10)
    private static let crest = Outline(crestOutline)
    private static let water = Outline(crestOutline + "V200H-96Z")
    private static let ripples = Outline(
        "M-70,18h16M-22,30h22M26,18h12M74,30h20M122,18h16M170,30h22M218,18h12M266,30h20"
    )
    private static let deep = Paint.fade(Paint.Gradient((0, 0x2F8BB0), (1, 0x1F668C)), 0, -4, 0, 46)
    private static let farNight = Paint.hex(0x2A4273), farStorm = Paint.hex(0x43607C)
    private static let nearNight = Paint.hex(0x17284C), nearStorm = Paint.hex(0x33475F)
}
