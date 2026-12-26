import CoreGraphics
import Foundation

nonisolated extension MascotScene {
    func drawWake() {
        sketch.at(184 + pose["boat.x"], 186 + 1.5 * pose["wind.phase"].swing(every: 1)) {
            sketch.stroke(Self.wake, .white, 4.4, opacity: pose["wind"])
        }
    }

    func drawSweat() {
        let fallen = pose["sweat"]
        guard fallen > 0, fallen < 1 else { return }
        sketch.at(pose["cat.x"] + pose["head.x"] + 47, pose["cat.y"] + pose["head.y"] - 98 + 30 * fallen) {
            sketch.fill(Self.drop, .drop, opacity: fallen.swell(from: 0, to: 1, ramp: 0.2))
        }
    }

    /// The water that Biscuit bails out with the cup.
    func drawPouredWater() {
        let share = pose["pour"]
        guard share > 0, share < 1 else { return }
        let angle = pose["boat.r"] * .pi / 180, x = pose["armL.x"] - 23, y = pose["armL.y"] - 14
        let cupX = Self.boatOrigin.x + pose["boat.x"] + x * cos(angle) - y * sin(angle)
        let cupY = Self.boatOrigin.y + pose["boat.y"] + x * sin(angle) + y * cos(angle)
        for (index, size) in [1, 0.8, 0.65].enumerated() {
            let fallen = (share * 1.5 - Double(index) * 0.25).clamped(to: 0...1)
            guard fallen > 0, fallen < 0.97 else { continue }
            sketch.at(
                cupX - 10 * fallen - Double(index) * 3, cupY + (194 - cupY) * fallen * fallen, scaled: (size, size)
            ) {
                sketch.fill(Self.drop, .drop)
            }
        }
    }

    func drawSplash(_ splash: String) {
        let share = pose[splash + ".progress"]
        guard share > 0, share < 1 else { return }
        for (index, drop) in Self.splashDrops.enumerated() {
            let x = pose[splash + ".x"] + drop.x * share * 1.25
            let y = 190 - drop.height * 4 * share * (1 - share) + 10 * share
            sketch.fill(
                .circle(x, y, drop.radius * (1 - 0.3 * share)),
                index.isMultiple(of: 2) ? .drop : .foam, opacity: 1 - share.rise(from: 0.7, to: 1)
            )
        }
    }

    private static let wake = Outline("M0,0q8,-12 18,-5M6,5q9,-6 16,0")
    private static let drop = Outline("M0,-7C4,-1 5.4,1.6 5.4,4.2A5.4,5.4 0 0 1 -5.4,4.2C-5.4,1.6 -4,-1 0,-7Z")
    private static let splashDrops: [(x: Double, height: Double, radius: Double)] = [
        (-34, 34, 4.6), (-20, 58, 3.6), (-7, 74, 4.2), (8, 66, 3.2), (21, 52, 3.8), (35, 36, 3.2),
    ]
}
