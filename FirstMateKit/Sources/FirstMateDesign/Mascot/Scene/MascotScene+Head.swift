import CoreGraphics

nonisolated extension MascotScene {
    func drawHead() {
        sketch.at(pose["cat.x"], pose["cat.y"] - 14, turned: pose["cat.r"]) {
            sketch.at(
                pose["head.x"], 14 + pose["head.y"] - 72 * (pose["cat.sy"] - 1) - 62,
                turned: pose["head.r"], scaled: (pose["head.sx"], pose["head.sy"])
            ) {
                sketch.at(0, -24) {
                    drawEars()
                    drawSkull()
                    drawEye("L", side: -1)
                    drawEye("R", side: 1)
                    drawBrows()
                    drawWhiskers()
                    sketch.at(face.x * 1.25, face.y * 1.15) {
                        drawMouth()
                        drawNose()
                    }
                    drawTelescope()
                }
            }
        }
    }

    /// How far the face has moved for a turn or a nod. Each part moves by a multiple of this, the nose the most, which
    /// makes the head look round.
    private var face: (x: Double, y: Double) { (pose["turn"] * 7.5, pose["nod"] * 5.5) }

    private func drawEars() {
        for (side, angle, shape) in [(1.0, pose["earL.r"], Self.ear), (-1, -pose["earR.r"], Self.nickedEar)] {
            sketch.at(-face.x * 0.3, -face.y * 0.45, scaled: (side, 1)) {
                sketch.at(-26, -20, turned: angle, scaled: (1, pose["ear.s"])) {
                    sketch.at(26, 20) {
                        sketch.fill(shape, Self.earPaint)
                        sketch.fill(Self.innerEar, Self.innerEarPaint)
                    }
                }
            }
        }
    }

    private func drawSkull() {
        sketch.fill(Self.skull, .cream)
        sketch.fill(Self.skullShade, .creamShade)
        sketch.clipped(to: Self.skull) {
            sketch.at(face.x, face.y * 0.8, scaled: (1 - 0.05 * min(abs(pose["turn"]), 1), 1)) {
                sketch.fill(Self.mask, Self.maskPaint)
            }
        }
        for side in [-1.0, 1] {
            sketch.fill(
                .ellipse(side * 37 + face.x * 0.9, 15.5 + face.y, 7, 4.6), .pink, opacity: pose["blush"]
            )
        }
    }

    private func drawBrows() {
        guard pose["brow.o"] > 0.01 else { return }
        for side in [-1.0, 1] {
            sketch.at(side * 22 + face.x * 0.9, -20 + face.y - pose["brow.y"], turned: -side * pose["brow.slant"]) {
                sketch.stroke(Self.brow, .cocoa, isSmall ? 5.6 : 4.6, opacity: pose["brow.o"])
            }
        }
    }

    private func drawWhiskers() {
        guard !isSmall else { return }
        for side in [-1.0, 1] {
            for (y, angle) in [(14.0, -7.0), (19, 7)] {
                sketch.at(
                    side * 31 + face.x * 0.875, y + face.y * 0.92,
                    turned: side * (angle + pose["whiskers"]), scaled: (side, 1)
                ) {
                    sketch.stroke(Self.whisker, .creamLine, 1.8)
                }
            }
        }
    }

    private func drawNose() {
        let scale = isSmall ? 1.15 : 1
        sketch.at(0, 0, scaled: (scale, scale)) {
            sketch.fill(Self.nose, .cocoaShade)
            if !isSmall { sketch.fill(Self.noseShine, Self.noseShinePaint) }
        }
    }

    private func drawTelescope() {
        let pulled = 34 * pose["telescope.x"], glint = pose["glint"]
        sketch.faded(pose["telescope.o"]) {
            sketch.at(23 + pose["turn"] * 6.7, 1 + pose["nod"] * 5.5, turned: pose["telescope.r"] - 8) {
                sketch.at(pulled - 34, 0) {
                    sketch.fill(Self.bell, .brass)
                    sketch.fill(Self.bellShade, .brassShade)
                    sketch.fill(Self.tube, .navy)
                    sketch.fill(Self.tubeShade, Self.tubeShadePaint)
                    sketch.fill(Self.lens, Self.lensPaint)
                }
                sketch.fill(Self.sleeve, .brass)
                sketch.fill(Self.sleeveShade, .brassShade)
                sketch.fill(Self.eyepiece, .navy)
                sketch.at(16 + pulled, -2, turned: glint * 50, scaled: (0.4 + glint * 0.7, 0.4 + glint * 0.7)) {
                    sketch.fill(Self.sparkle, .white, opacity: glint)
                }
            }
        }
    }

    func drawSnores() {
        for index in 0..<2 {
            let risen = (pose["snore.phase"] + Double(index) / 2).wrapped(to: 1), scale = 0.6 + 0.6 * risen
            sketch.at(70 - 9 * risen + 4 * risen.swing(every: 1), 86 - 42 * risen, scaled: (scale, scale)) {
                sketch.stroke(
                    Self.snore, .moonlight, isSmall ? 6 : 4.4,
                    opacity: pose["snore"] * risen.swell(from: 0, to: 1, ramp: 0.3)
                )
            }
        }
    }

    private static let ear = Outline(
        "M-52,-1C-57,-20 -58,-39 -53.6,-51.6C-52,-56 -48,-57 -44,-54.8C-31,-48 -17,-40.6 -8,-30Z"
    )
    private static let nickedEar = Outline(
        "M-52,-1C-54.6,-11 -56.2,-21 -56.6,-29.6Q-52,-31 -51.4,-33.4Q-52.6,-36 -56.4,-37.4"
            + "C-56.2,-42.6 -55.2,-47.6 -53.6,-51.6C-52,-56 -48,-57 -44,-54.8C-31,-48 -17,-40.6 -8,-30Z"
    )
    private static let innerEar = Outline(
        "M-46,-12C-49.4,-25 -49.8,-36 -47.6,-43.6C-46.8,-46.2 -45,-46.6 -43,-45.6C-34.4,-41 -26,-36 -19,-29.6Z"
    )
    private static let earPaint = Paint.fade(
        Paint.Gradient((0, 0x5A3429), (0.45, 0x7B4B3C), (1, 0xCB9A74)), -49, -56, -27, -10
    )
    private static let innerEarPaint = Paint.fade(Paint.Gradient((0, 0xC9786C), (1, 0xEE9C8C)), -45, -44, -33, -18)
    private static let skull = Outline(
        "M0,-39C29,-39 49.6,-25 53,-3C54,4 58,9 63,11.5C60,15 57,16.6 53.6,17C55,19.6 56,22.4 56.2,25.4"
            + "C52,26 48,25.4 45,24C36,33 18,36.6 0,36.6C-18,36.6 -36,33 -45,24C-48,25.4 -52,26 -56.2,25.4"
            + "C-56,22.4 -55,19.6 -53.6,17C-57,16.6 -60,15 -63,11.5C-58,9 -54,4 -53,-3C-49.6,-25 -29,-39 0,-39Z"
    )
    private static let skullShade = Outline(
        "M53,-3C54,4 58,9 63,11.5C60,15 57,16.6 53.6,17C55,19.6 56,22.4 56.2,25.4C52,26 48,25.4 45,24"
            + "C36,33 18,36.6 0,36.6C-18,36.6 -36,33 -45,24C-24,31 10,32 28,24.6C45,17 51.6,4 49.6,-15"
            + "C51.4,-11 52.6,-7 53,-3Z"
    )
    private static let mask = Outline(
        "M0,-33C5,-24 8,-13 13,-5C20,4 27,10 25,19C22,29 10,32 0,32C-10,32 -22,29 -25,19C-27,10 -20,4 -13,-5"
            + "C-8,-13 -5,-24 0,-33Z"
    )
    private static let maskPaint = Paint.fade(
        Paint.Gradient(0xCB9A74, opacities: (0, 0), (0.42, 0.667), (1, 1)), 0, -33, 0, 14
    )
    private static let brow = Outline("M-7,.8Q0,-1.6 7,.8")
    private static let whisker = Outline("M0,0Q14,-2 27,1.6")
    private static let nose = Outline(
        "M-6.6,6.2C-4,4.2 4,4.2 6.6,6.2C7.4,7 6.8,8.6 5.8,9.8C4,12 1.6,12.8 0,12.8C-1.6,12.8 -4,12 -5.8,9.8"
            + "C-6.8,8.6 -7.4,7 -6.6,6.2Z"
    )
    private static let noseShine = Outline.ellipse(-1.8, 7, 2.2, 1), noseShinePaint = Paint.hex(0xA9705F)
    private static let bell = Outline("M34,-9.6Q34,-10.6 35,-10.6H48V10.6H35Q34,10.6 34,9.6Z")
    private static let bellShade = Outline("M34,3H48V10.6H35Q34,10.6 34,9.6Z")
    private static let tube = Outline("M16,-8H36V8H16Z")
    private static let tubeShade = Outline("M16,2.6H36V8H16Z"), tubeShadePaint = Paint.hex(0x1D3150)
    private static let lens = Outline.ellipse(48, 0, 3.4, 10.6), lensPaint = Paint.hex(0xDDF3F7)
    private static let sleeve = Outline("M-6,-6.6H18V6.6H-6Z")
    private static let sleeveShade = Outline("M-6,2H18V6.6H-6Z")
    private static let eyepiece = Outline("M-10,-9H-4V9H-10Z")
    private static let snore = Outline("M-6,-7H6L-6,7H6")
    private static let sparkle = Outline("M0,-17Q1.6,-1.6 17,0Q1.6,1.6 0,17Q-1.6,1.6 -17,0Q-1.6,-1.6 0,-17Z")
}
