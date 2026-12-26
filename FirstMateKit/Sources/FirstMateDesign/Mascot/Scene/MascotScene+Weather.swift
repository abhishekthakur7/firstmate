import CoreGraphics

nonisolated extension MascotScene {
    func drawCloud() {
        sketch.faded(pose["cloud.o"]) {
            sketch.at(-pose["cloud.x"] - 8, 2) {
                for (index, x) in [50.0, 62, 76, 88].enumerated() {
                    let fallen = (pose["rain.phase"] + Double(index) * 0.27).wrapped(to: 1)
                    let start = (x: x - 6 * fallen, y: 54 + 22 * fallen)
                    sketch.stroke(
                        .line(start, (start.x - 3, start.y + 8)), Self.rainPaint, 3.4,
                        opacity: pose["rain"] * fallen.swell(from: 0, to: 1, ramp: 0.25)
                    )
                }
                sketch.fill(Self.cloud, .slateLight)
                sketch.fill(Self.cloudShade, .slate)
            }
        }
    }

    func drawFog() {
        let drift = pose["fog.x"]
        for (bank, sway, opacity) in Self.fogBanks {
            sketch.at(sway * drift, 0) { sketch.fill(bank, Self.fogPaint, opacity: pose["fog"] * opacity) }
        }
    }

    private static let cloud = Outline(
        "M44,50C32,50 31,35 43,34C44,21 61,17 68,27C77,19 93,25 91,35C103,36 102,50 92,50Z"
    )
    private static let cloudShade = Outline("M44,50C36,50 33,44 35,40C44,46 74,46 98,40C100,46 97,50 92,50Z")
    private static let rainPaint = Paint.hex(0xD6E7F5)
    private static let fogBanks: [(Outline, Double, Double)] = [
        (fogBank(x: 74, y: 200, width: 150, height: 22), 8, 0.88),
        (fogBank(x: 12, y: 30, width: 108, height: 18), -7, 0.8),
        (fogBank(x: 172, y: 46, width: 56, height: 15), 6, 0.85),
    ]
    private static func fogBank(x: Double, y: Double, width: Double, height: Double) -> Outline {
        .rectangle(CGRect(x: x, y: y, width: width, height: height), corner: height / 2)
    }
    private static let fogPaint = Paint.hex(0xF6F9F8)
}
