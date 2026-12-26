import CoreGraphics
import Foundation

nonisolated extension MascotScene {
    func drawOars() {
        let oar = oar
        sketch.faded(pose["oar.o"]) {
            sketch.at(oar.pivot.x, oar.pivot.y, turned: oar.angle) {
                sketch.stroke(Self.oarShaft, .woodShade, 7)
                sketch.stroke(Self.oarShaftLight, .wood, 4.6)
                sketch.fill(Self.oarBlade, .wood)
                sketch.fill(Self.oarBladeShade, .woodShade, opacity: 0.6)
            }
        }
        for mouse in ["mouse1", "mouse3"] {
            sketch.faded(pose["oar.o"] * pose[mouse + ".o"]) {
                sketch.at(
                    pose[mouse + ".x"] - 8, pose[mouse + ".y"] - 2 + pose["oar.y"],
                    turned: (pose[mouse + ".arm"] - 20) * 0.8
                ) {
                    sketch.stroke(Self.smallOar, .woodShade, 4.4)
                    sketch.fill(Self.smallOarBlade, .wood)
                }
            }
        }
    }

    func drawArms() {
        let left = pawPosition(of: "armL", side: -1), right = pawPosition(of: "armR", side: 1)
        drawCrewList(at: left)
        drawCup(at: left)
        sketch.faded(pose["armL.o"]) {
            drawArm(from: shoulder(side: -1), to: left, bow: pose["armL.bow"])
            drawPaw(at: left)
        }
        sketch.faded(pose["armR.o"]) {
            drawArm(from: shoulder(side: 1), to: right, bow: pose["armR.bow"])
            sketch.at(right.x - 9, right.y - 1, turned: 38) {
                sketch.fill(Self.pencil, Self.pencilPaint, opacity: pose["pencil"])
                sketch.fill(Self.eraser, .pink, opacity: pose["pencil"])
                sketch.fill(Self.lead, .ink, opacity: pose["pencil"])
            }
            drawPaw(at: right)
        }
    }

    private var oar: (pivot: CGPoint, angle: Double) {
        let stroke = pose["oar.phase"], size = pose["oar.amplitude"]
        let lift = 9 * size * max(0, stroke.swing(every: 1))
        return (
            CGPoint(x: 34, y: -24 + pose["oar.y"] - lift), size * 32 * stroke.swing(every: 1, phase: .pi / 2)
        )
    }

    /// Goes from where the pose puts the arm to the oar as `grip` goes from 0 to 1.
    private func pawPosition(of arm: String, side: Double) -> CGPoint {
        let oar = oar, angle = oar.angle * .pi / 180, grip = pose["grip"]
        let hold = CGPoint(
            x: oar.pivot.x + sin(angle) * 27 + (side < 0 ? -4 : 3),
            y: oar.pivot.y - cos(angle) * 27 + (side < 0 ? 8 : -3)
        )
        let free = CGPoint(x: pose[arm + ".x"], y: pose[arm + ".y"])
        return CGPoint(x: free.x + (hold.x - free.x) * grip, y: free.y + (hold.y - free.y) * grip)
    }

    private func shoulder(side: Double) -> CGPoint {
        let angle = pose["cat.r"] * .pi / 180
        let x = side * 25 * pose["cat.sx"], y = -32 * pose["cat.sy"]
        return CGPoint(
            x: pose["cat.x"] + x * cos(angle) - y * sin(angle),
            y: pose["cat.y"] - 14 + x * sin(angle) + y * cos(angle)
        )
    }

    private func drawArm(from start: CGPoint, to end: CGPoint, bow: Double) {
        let length: Double = max(hypot(end.x - start.x, end.y - start.y), 1)
        let control = CGPoint(
            x: (start.x + end.x) / 2 + (end.y - start.y) / length * bow,
            y: (start.y + end.y) / 2 + (end.x - start.x) / length * bow
        )
        let arm = Outline.drawn { path in
            path.move(to: start)
            path.addQuadCurve(to: end, control: control)
        }
        sketch.at(1.6, 2.2) { sketch.stroke(arm, .fade(Self.sleeveShade, from: start, to: end), 18) }
        sketch.stroke(arm, .fade(Self.sleeve, from: start, to: end), 17.4)
    }

    private func drawPaw(at position: CGPoint) {
        sketch.fill(.ellipse(position.x + 0.8, position.y + 1.4, 11, 9.6), .cocoaShade)
        sketch.fill(.ellipse(position.x, position.y, 11, 9.4), .cocoa)
        if !isSmall { sketch.at(position.x, position.y) { sketch.stroke(Self.toes, .cocoaShade, 1.9) } }
    }

    private func drawCup(at paw: CGPoint) {
        sketch.faded(pose["cup.o"]) {
            sketch.at(paw.x - 8, paw.y - 9, turned: pose["cup.r"], scaled: (1.1, 1.1)) {
                sketch.stroke(Self.cupHandle, Self.chinaShade, 3.4)
                sketch.fill(Self.cup, .white)
                sketch.fill(Self.cupShade, Self.chinaShade)
                sketch.stroke(Self.cupRing, Self.cupRingPaint, 2.6)
            }
        }
    }

    private static let oarShaft = Outline.line((0, -38), (0, 44)), oarShaftLight = Outline.line((-1, -38), (-1, 44))
    private static let oarBlade = Outline("M-9,38Q0,32 9,38L10,66Q0,75 -10,66Z")
    private static let oarBladeShade = Outline("M1,35Q6,35 9,38L10,66Q6,70 1,70.6Z")
    private static let smallOar = Outline.line((0, -14), (0, 30)), smallOarBlade = Outline.ellipse(0, 32, 5.4, 8.6)
    private static let sleeve = Paint.Gradient((0, 0xFCEAD0), (0.42, 0xFCEAD0), (0.7, 0xCB9A74), (0.92, 0x7B4B3C))
    private static let sleeveShade = Paint.Gradient((0, 0xEFCFA6), (0.5, 0xEFCFA6), (0.95, 0x5A3429))
    private static let toes = Outline("M-3.6,4.4v3.4M3.6,4.4v3.4")
    private static let pencil = Outline("M-2.8,-16H2.8V6L0,12L-2.8,6Z"), pencilPaint = Paint.hex(0xF6B23C)
    private static let eraser = Outline("M-2.8,-20H2.8V-15H-2.8Z")
    private static let lead = Outline("M-1.2,9.4L0,12L1.2,9.4Z")
    private static let cup = Outline("M-12,-9H12Q12,8 4,9H-4Q-12,8 -12,-9Z")
    private static let cupShade = Outline("M4,-9H12Q12,8 4,9H1Q6,0 4,-9Z"), chinaShade = Paint.hex(0xD5DEE6)
    private static let cupHandle = Outline("M12,-5q8,0 6,6q-2,4 -8,3")
    private static let cupRing = Outline.line((-11, -3), (11, -3)), cupRingPaint = Paint.hex(0x4C93CC)
}
