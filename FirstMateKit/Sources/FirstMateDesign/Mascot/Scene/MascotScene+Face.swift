import CoreGraphics

nonisolated extension MascotScene {
    /// Works out the outline between the lids and clips the eyeball to it, so that an eye closes without being
    /// squashed or faded.
    ///
    /// - Parameter side: -1 on the left, 1 on the right.
    func drawEye(_ name: String, side: Double) {
        let squint = 1 - 0.16 * (-side * pose["turn"]).clamped(to: 0...1), size = pose["eye.s"] * (isSmall ? 1.12 : 1)
        let open = pose["lid." + name].clamped(to: 0...1.1), slant = pose["lid.slant"]
        let happy = pose["eye.happy"], shut = pose["eye.shut"]
        let upper = 10.0.mix(-17.4, open).mix(8.6, shut).mix(-13.5, happy)
        let lower = 13.6.mix(9.4, shut).mix(-12.2, happy)
        let ease = (1.5 * open - 0.15).clamped(to: 0...1)
        let outer = CGPoint(x: side * 10.8, y: (1.6.mix(-1.6, ease) + 2.6 * slant).mix(3.6, happy))
        let inner = CGPoint(x: -side * 10, y: (0.6.mix(2.4, ease) - 1.4 * slant).mix(3.6, happy))
        let tilt = (slant * 6 + 2.4 * (1 - ease)) * (1 - shut) * (1 - happy), opening = lower - upper

        func drawUpperLid(_ path: CGMutablePath) {
            path.move(to: outer)
            path.addCurve(
                to: inner,
                control1: CGPoint(x: outer.x * 0.94, y: outer.y + min(lower, upper + tilt)),
                control2: CGPoint(x: inner.x * 0.9, y: inner.y + min(lower, upper - tilt))
            )
        }
        let lid = Outline.drawn(drawUpperLid)
        sketch.at(
            side * 23.6 + pose["turn"] * 6.75, 1.8 + pose["nod"] * 5.5, scaled: (size * squint, size)
        ) {
            if opening > 2.4 {
                let gap = Outline.drawn { path in
                    drawUpperLid(path)
                    path.addCurve(
                        to: outer,
                        control1: CGPoint(x: inner.x * 0.86, y: inner.y + lower),
                        control2: CGPoint(x: outer.x * 0.9, y: outer.y + lower)
                    )
                    path.closeSubpath()
                }
                sketch.clipped(to: gap) { drawEyeball(in: gap, under: lid) }
            }
            let thickness = 2.7 + 1.3 * (1 - (opening / 14).clamped(to: 0...1))
            sketch.stroke(lid, .ink, thickness * (isSmall ? 1.3 : 1))
            if !isSmall {
                let lash = (-1.6).mix(1.4, shut).mix(1.6, happy)
                sketch.stroke(.line((outer.x, outer.y), (outer.x + side * 2.4, outer.y + lash)), .ink, 2)
            }
        }
    }

    private func drawEyeball(in gap: Outline, under lid: Outline) {
        let pupil = pose["pupil"]
        let x = pose["look.x"].clamped(to: -7...7) * 0.62, y = pose["look.y"].clamped(to: -7...7) * 0.5
        // Narrow pupils mean fright, which also shrinks the iris until there is white all around it.
        let iris = 9.9 * (pupil < 0.8 ? 0.74.mix(1, ((pupil - 0.4) / 0.4).clamped(to: 0...1)) : 1)
        sketch.fill(gap, .eyeWhite)
        sketch.fill(.ellipse(x, y, iris, iris * 1.04), .fade(Self.iris, 0, y - iris, 0, y + iris))
        sketch.fill(.ellipse(x, y, 5.5 * pupil, 7.4 * pupil), .ink)
        sketch.fill(.circle(x * 0.7 - 3.4, y * 0.7 - 3.4, isSmall ? 3.6 : 3.2), .white)
        if !isSmall { sketch.fill(.circle(x * 0.7 + 3.6, y * 0.7 + 4.4, 1.5), .white, opacity: 0.9) }
        sketch.stroke(lid, .ink, 6.5, opacity: 0.16)
    }

    func drawMouth() {
        let thickness = isSmall ? 1.4 : 1, open = pose["mouth.open"]
        let height = open * (5 + 11 * pose["mouth.height"]), width = 3 + 6 * pose["mouth.width"]
        if open > 0.02 { drawOpenMouth(width: width, height: height) }
        if pose["tongue"] > 0.02 {
            sketch.at(0, 17 + height * 0.45, scaled: (1, pose["tongue"])) {
                sketch.fill(Self.tongue, .tongue)
                sketch.stroke(Self.tongueLine, Self.tongueLinePaint, 1.5)
            }
        }
        if pose["mouth.gritted"] > 0.5 {
            sketch.stroke(Self.grittedTeeth, .ink, 2.8 * thickness)
        } else {
            let mood = (pose["mouth.curve"] + 1) / 2, corner = 20.4.mix(14.8, mood), bend = 14.0.mix(22.6, mood)
            sketch.stroke(.drawn { path in
                path.move(to: CGPoint(x: 0, y: 11))
                path.addLine(to: CGPoint(x: 0, y: 15.8))
                path.move(to: CGPoint(x: -10.6, y: corner))
                path.addQuadCurve(to: CGPoint(x: 0, y: 15.8), control: CGPoint(x: -5.4, y: bend))
                path.addQuadCurve(to: CGPoint(x: 10.6, y: corner), control: CGPoint(x: 5.4, y: bend))
            }, .ink, 2.7 * thickness)
        }
    }

    private func drawOpenMouth(width: Double, height: Double) {
        sketch.fill(.ellipse(0, 17 + height * 0.45, width + 6, 9 + height * 0.42), .toast)
        let opening = Outline.drawn { path in
            path.move(to: CGPoint(x: -width, y: 16.4))
            path.addQuadCurve(to: CGPoint(x: width, y: 16.4), control: CGPoint(x: 0, y: 14.6))
            path.addCurve(
                to: CGPoint(x: -width, y: 16.4),
                control1: CGPoint(x: width * 1.12, y: 16.4 + height * 1.28),
                control2: CGPoint(x: -width * 1.12, y: 16.4 + height * 1.28)
            )
            path.closeSubpath()
        }
        sketch.clipped(to: opening) {
            sketch.fill(opening, .mouth)
            sketch.fill(.ellipse(0, 17 + height * 0.98, width * 0.78, height * 0.42), .tongue)
            let fang = ((height - 9) / 4).clamped(to: 0...1) * 3.6
            guard fang > 0.2 else { return }
            for side in [-1.0, 1] {
                let x = side * width * 0.72
                sketch.fill(.line((x, 15), (x - side * 1.7, 16 + fang), (x - side * 3.4, 15)), .white)
            }
        }
    }

    private static let iris = Paint.Gradient((0, 0x1F5593), (0.45, 0x2F7FC4), (1, 0x8AD6F0))
    private static let tongue = Outline("M-5.4,0H5.4V8.6A5.4,5.8 0 0 1 -5.4,8.6Z")
    private static let tongueLine = Outline.line((0, 1), (0, 7)), tongueLinePaint = Paint.hex(0xCF5B56)
    private static let grittedTeeth = Outline(
        "M-11.4,20C-9,15 -7.6,15 -5.6,18.6C-3.6,22.2 -2,22 0,18.4C2,14.8 4,15 5.8,18.4C7.6,21.8 9.4,21 11.4,17.4"
    )
}

private nonisolated extension Double {
    func mix(_ other: Double, _ share: Double) -> Double {
        self + (other - self) * share
    }
}
