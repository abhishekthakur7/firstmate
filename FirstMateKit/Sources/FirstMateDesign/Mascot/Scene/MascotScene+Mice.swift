import CoreGraphics
import Foundation

nonisolated extension MascotScene {
    struct Mouse {
        /// Tells which app the process belongs to that the mouse stands for.
        enum Shirt { case teal, plum }

        let shirt: Shirt
        var x: Double
        var y: Double
        var tilt = 0.0
        /// The scale of the height. A squashed mouse gets wider.
        var stretch = 1.0
        /// The scale of the width. A negative one looks the other way.
        var width = 1.0
        var opacity = 1.0
        /// In degrees: 20 hangs at the side, -130 waves.
        var arm = 20.0
        var hasShutEyes = false
        var sunglasses = 0.0
        var isEating = false
    }

    func drawCrew(_ mice: String...) {
        for name in mice {
            let isSecond = name == "mouse2"
            drawMouse(Mouse(
                shirt: isSecond ? .plum : .teal, x: pose[name + ".x"], y: pose[name + ".y"], tilt: pose[name + ".r"],
                stretch: pose[name + ".s"], width: isSecond ? 1 : -1, opacity: pose[name + ".o"],
                arm: pose[name + ".arm"], hasShutEyes: isSecond && pose["mouse2.asleep"] >= 0.5,
                sunglasses: isSecond ? pose["mouse2.sunglasses"] : 0
            ))
        }
    }

    /// Two mice that take turns to walk along the pier, crouch, jump, and land in the boat.
    func drawHoppingMice() {
        guard pose["hoppers.o"] > 0.01 else { return }
        for (shirt, offset) in [(Mouse.Shirt.teal, 0.0), (.plum, 0.5)] {
            let share = (pose["hoppers.phase"] + offset).wrapped(to: 1)
            if share <= 0.8 { drawMouse(hoppingMouse(shirt, share: share)) }
        }
    }

    private func hoppingMouse(_ shirt: Mouse.Shirt, share: Double) -> Mouse {
        let walked = ((share - 0.1) / 0.3).clamped(to: 0...1)
        var mouse = Mouse(
            shirt: shirt, x: 122 - 15 * Easing.out.value(at: walked) - 3 * sin(walked * .pi),
            y: -28 - 4 * abs(walked.swing(every: 1)), width: -1,
            opacity: pose["hoppers.o"] * share.rise(from: 0.1, to: 0.2)
        )
        if share > 0.42 {
            let jumped = ((share - 0.48) / 0.26).clamped(to: 0...1)
            mouse.stretch = 1 - 0.26 * share.swell(from: 0.42, to: 0.5, ramp: 0.03)
                + 0.16 * share.swell(from: 0.49, to: 0.62, ramp: 0.05)
                - 0.22 * share.swell(from: 0.73, to: 0.8, ramp: 0.03)
            mouse.x = 104 - 52 * jumped
            mouse.y = -28 - 264 * jumped * (1 - jumped) + 16 * jumped * jumped + 24 * share.rise(from: 0.74, to: 0.8)
            mouse.tilt = -16 * sin(jumped * .pi)
        }
        if share > 0.48, share < 0.74 { mouse.arm = -70 }
        return mouse
    }

    func drawMouse(_ mouse: Mouse) {
        guard mouse.opacity >= 0.01 else { return }
        sketch.faded(mouse.opacity) {
            sketch.at(
                mouse.x, mouse.y, turned: mouse.tilt, scaled: (mouse.width / mouse.stretch.squareRoot(), mouse.stretch)
            ) {
                let shade: Paint = mouse.shirt == .teal ? .tealShade : .plumShade
                sketch.stroke(Self.mouseTail, .mousePink, 2.4)
                sketch.fill(Self.shirt, mouse.shirt == .teal ? .teal : .plum)
                sketch.clipped(to: Self.shirt) {
                    sketch.fill(Self.shirtShade, shade)
                    sketch.stroke(isSmall ? Self.oneStripe : Self.stripes, .white, isSmall ? 3 : 2.1, opacity: 0.9)
                }
                drawMouseHead(mouse)
                sketch.at(7, -13, turned: mouse.arm) {
                    sketch.stroke(Self.mouseArm, shade, 5)
                    sketch.fill(Self.mouseHand, .mouse)
                }
            }
        }
    }

    private func drawMouseHead(_ mouse: Mouse) {
        sketch.fill(Self.mouseEars, .mouseShade)
        sketch.fill(Self.mouseInnerEars, .mousePink)
        sketch.fill(Self.mouseHead, .mouse)
        sketch.clipped(to: Self.mouseHead) {
            sketch.fill(Self.mouseHeadShade, Self.mouseHeadShadePaint, opacity: 0.55)
            sketch.fill(Self.muzzle, .mouseLight)
        }
        if mouse.hasShutEyes {
            sketch.stroke(Self.shutMouseEyes, .ink, isSmall ? 2.2 : 1.7)
        } else {
            sketch.fill(isSmall ? Self.bigMouseEyes : Self.mouseEyes, .ink)
            if !isSmall { sketch.fill(Self.mouseEyeShine, .white) }
        }
        let sunglasses = mouse.sunglasses
        sketch.at(0, -18 * (1 - sunglasses)) {
            sketch.fill(Self.sunglasses, .ink, opacity: sunglasses)
            sketch.stroke(Self.sunglassesShine, .white, 1.2, opacity: sunglasses)
        }
        if mouse.isEating {
            sketch.fill(Self.crumb, .cheese)
            sketch.fill(Self.crumbTop, .cheeseLight)
        }
        sketch.fill(Self.mouseNose, Self.mouseNosePaint)
    }

    func drawParasol() {
        let scale = pose["parasol.s"] * 0.92
        guard scale > 0.01 else { return }
        sketch.at(pose["mouse2.x"] + 7, pose["mouse2.y"] - 12, turned: 7, scaled: (scale, scale)) {
            sketch.stroke(Self.parasolPole, .woodShade, 2.8)
            sketch.fill(Self.canopy, .paper)
            sketch.fill(Self.canopyStripes, .hull)
        }
    }

    private static let mouseTail = Outline("M8,-3C17,-1 20,-8 16,-14")
    private static let shirt = Outline("M-10,0C-12.4,-13 -7,-20 0,-20C7,-20 12.4,-13 10,0Z")
    private static let shirtShade = Outline("M3,-22C9,-14 8,-4 2,1H14V-22Z")
    private static let stripes = Outline("M-13,-10Q0,-6.6 13,-10M-13,-4Q0,-.6 13,-4")
    private static let oneStripe = Outline("M-13,-7Q0,-3.4 13,-7")
    private static let mouseEars = Outline.ellipse(-10, -34, 7.6, 7.8).union(.ellipse(10, -34, 7.6, 7.8))
    private static let mouseInnerEars = Outline.ellipse(-10.6, -33.6, 4.9, 5.1).union(.ellipse(9.4, -33.6, 4.9, 5.1))
    private static let mouseHead = Outline(
        "M0,-36C7.4,-36 13,-31.4 13,-25C13,-18.6 7.4,-15.4 0,-15.4C-7.4,-15.4 -13,-18.6 -13,-25C-13,-31.4 -7.4,-36 0,-36Z"
    )
    private static let mouseHeadShade = Outline("M13,-34C12,-22 4,-16 -8,-15.6L13,-12Z")
    private static let mouseHeadShadePaint = Paint.hex(0x9C8F9A)
    private static let muzzle = Outline.ellipse(0, -18.6, 7.6, 5.2)
    private static let mouseEyes = Outline.ellipse(-5.6, -25.6, 2.1, 2.6).union(.ellipse(5.6, -25.6, 2.1, 2.6))
    private static let bigMouseEyes = Outline.ellipse(-5.6, -25.6, 2.5, 3).union(.ellipse(5.6, -25.6, 2.5, 3))
    private static let mouseEyeShine = Outline.circle(-6.3, -26.6, 0.8).union(.circle(4.9, -26.6, 0.8))
    private static let shutMouseEyes = Outline("M-8.2,-25.4Q-5.6,-23 -3.2,-25.4M3.2,-25.4Q5.6,-23 8.2,-25.4")
    private static let sunglasses = Outline(
        "M-10.6,-29.4H10.6V-25.6Q10,-21.8 6,-21.8Q2.2,-21.8 1.2,-26.4H-1.2Q-2.2,-21.8 -6,-21.8Q-10,-21.8 -10.6,-25.6Z"
    )
    private static let sunglassesShine = Outline.line((-7.8, -27.4), (-5.6, -25))
    private static let mouseNose = Outline.ellipse(0, -21.4, 2.6, 2), mouseNosePaint = Paint.hex(0xE27D7A)
    private static let mouseArm = Outline.line((0, 0), (8, 0)), mouseHand = Outline.circle(10.6, 0, 3)
    private static let crumb = Outline("M-7,-19L-16,-22V-13Z")
    private static let crumbTop = Outline("M-7,-19L-16,-22L-11,-24Z")
    private static let parasolPole = Outline.line((0, 0), (0, -52))
    private static let canopy = Outline(
        "M-36,-40Q0,-88 36,-40Q30,-45 24,-40Q18,-45 12,-40Q6,-45 0,-40Q-6,-45 -12,-40Q-18,-45 -24,-40Q-30,-45 -36,-40Z"
    )
    private static let canopyStripes = Outline(
        "M-12,-40Q-10,-58 0,-64Q10,-58 12,-40Q6,-45 0,-40Q-6,-45 -12,-40ZM-36,-40Q-22,-60 0,-64Q-20,-56 -24,-40"
            + "Q-30,-45 -36,-40ZM36,-40Q22,-60 0,-64Q20,-56 24,-40Q30,-45 36,-40Z"
    )
}
