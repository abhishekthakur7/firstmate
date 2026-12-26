import CoreGraphics

nonisolated extension MascotScene {
    func drawCheese() {
        let isNibbling = pose["cheeseMouse.nibbles"] > 0.5
        sketch.faded(pose["cheese.o"]) {
            sketch.at(
                pose["cheese.x"] - 44, pose["cheese.y"] - 14, turned: pose["cheese.r"],
                scaled: (pose["cheese.sx"], pose["cheese.sy"])
            ) {
                sketch.at(44, 14) {
                    drawWedge(isDetailed: !isSmall)
                    drawMouse(Mouse(
                        shirt: .plum, x: -50, y: -92, tilt: 8 - pose["cheese.r"] / 2, stretch: 1.12, width: 1.12 * 1.06,
                        arm: pose["cheeseMouse.arm"], hasShutEyes: isNibbling, isEating: isNibbling
                    ))
                }
            }
        }
    }

    /// The cheese and the mouse on it, once they are overboard.
    func drawRaft() {
        let scale = pose["raft.s"]
        sketch.faded(pose["raft.o"]) {
            sketch.at(34 + pose["raft.x"], 186 + pose["raft.y"], turned: pose["raft.r"], scaled: (scale, scale)) {
                sketch.at(18.5, 14.3, scaled: (0.42, 0.42)) { drawWedge(isDetailed: false) }
                drawMouse(Mouse(shirt: .plum, x: -6, y: -27, stretch: 0.72, width: 0.72 * 0.85, arm: pose["raft.arm"]))
            }
        }
    }

    private func drawWedge(isDetailed: Bool) {
        sketch.fill(Self.side, Self.sidePaint)
        sketch.stroke(Self.side, .cheese, 5)
        sketch.fill(Self.top, .cheeseLight)
        sketch.stroke(Self.edge, .creamLight, 2, opacity: 0.8)
        sketch.fill(Self.foot, .cheeseShade)
        for hole in isDetailed ? Self.holes : Self.bigHoles {
            sketch.fill(hole.shape, .cheeseHole)
            sketch.clipped(to: hole.shape) { sketch.fill(hole.floor, .cheeseShade) }
        }
        sketch.at(-48, -84, turned: -12) { sketch.fill(Self.topHole, .cheeseShade) }
    }

    private struct Hole {
        let shape: Outline
        let floor: Outline

        init(_ x: Double, _ y: Double, _ radius: Double) {
            shape = .ellipse(x, y, radius, radius * 1.03)
            floor = .circle(x + radius * 0.3, y + radius * 0.34, radius * 0.98)
        }
    }

    private static let holes = [Hole(-66, -54, 10), Hole(-40, -38, 7.4), Hole(-69, -31, 5.4), Hole(-15, -31, 4.8)]
    private static let bigHoles = [Hole(-64, -53, 11), Hole(-34, -34, 8)]
    private static let topHole = Outline.ellipse(0, 0, 7.4, 3.7)
    private static let side = Outline("M-88,-14V-80L2,-44V-14Z")
    private static let sidePaint = Paint.fade(Paint.Gradient((0, 0xFFD258), (1, 0xF9C445)), -60, -80, -30, -10)
    private static let top = Outline("M-88,-80L-50,-103L2,-44Z").rounded(by: 5)
    private static let edge = Outline.line((-88, -79), (2, -43))
    private static let foot = Outline("M-90.5,-20H4.5V-14Q4.5,-11.5 2,-11.5H-88Q-90.5,-11.5 -90.5,-14Z")
}
