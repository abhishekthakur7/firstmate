import CoreGraphics
import Foundation

nonisolated extension MascotScene {
    func drawSky() {
        let scale = pose["disc.s"]
        sketch.at(120, 100, scaled: (scale, scale)) { sketch.at(-120, -100, draw: drawDisc) }
        drawNight()
        drawRainbow()
        drawWind()
        drawHeat()
    }

    private func drawDisc() {
        for ray in 0..<12 {
            sketch.at(120, 100, turned: Double(ray) * 30 + pose["rays.r"]) {
                sketch.stroke(Self.ray, Self.rayPaint, 7, opacity: pose["rays.o"])
            }
        }
        // Skies are stacked, so nothing behind the last opaque one has to be drawn.
        let front = Self.weathers.lastIndex { pose[$0.name] >= 1 }
        if front == nil {
            sketch.fill(Self.disc, Self.calm)
            sketch.fill(Self.paleSun, Self.paleSunPaint)
        }
        for (weather, paint) in Self.weathers[(front ?? 0)...] {
            sketch.fill(Self.disc, paint, opacity: pose[weather])
        }
        sketch.fill(Self.hotSun, Self.hotSunPaint, opacity: pose["sky.hot"])
    }

    private func drawNight() {
        sketch.at(0, 26 * (1 - pose["moon"])) { sketch.fill(Self.moon, .moonlight, opacity: pose["moon"]) }
        sketch.fill(Self.stars, .moonlight, opacity: pose["moon"] * pose["stars"])
    }

    private func drawRainbow() {
        let share = pose["rainbow"], steps = 24.0
        guard share > 0.004 else { return }
        for (paint, radius) in Self.rainbow {
            let band = Outline.drawn { path in
                path.move(to: CGPoint(x: 120 - radius, y: 190))
                path.addLine(to: CGPoint(x: 120 - radius, y: 128))
                for step in stride(from: 1, through: steps * share + 0.999, by: 1) {
                    let angle = Double.pi * (1 - min(step, steps * share) / steps)
                    path.addLine(to: CGPoint(x: 120 + radius * cos(angle), y: 128 - radius * sin(angle)))
                }
                if share >= 1 { path.addLine(to: CGPoint(x: 120 + radius, y: 190)) }
            }
            sketch.stroke(band, paint, 8.4)
        }
    }

    private func drawWind() {
        for (index, gust) in Self.gusts.enumerated() {
            let share = (pose["wind.phase"] + Double(index) * 0.37).wrapped(to: 1), x = 66 - 58 * share
            sketch.stroke(
                .line((x, gust.y), (x + gust.length, gust.y)), .white, 5,
                opacity: pose["wind"] * share.swell(from: 0, to: 1, ramp: 0.3)
            )
        }
    }

    private func drawHeat() {
        for (index, place) in Self.hazePlaces.enumerated() {
            let share = (pose["heat.phase"] + Double(index) * 0.33).wrapped(to: 1)
            sketch.at(place.x, place.y - 24 * share) {
                sketch.stroke(
                    Self.haze, Self.hazePaint, 4.4, opacity: pose["heat"] * share.swell(from: 0, to: 1, ramp: 0.35) * 0.7
                )
            }
        }
    }

    private static let disc = Outline(
        "M120,14C170,12 207,48 208,98C209,152 171,186 120,186C69,186 32,152 32,100C32,50 72,16 120,14Z"
    )
    private static func sky(_ top: UInt32, _ bottom: UInt32) -> Paint {
        .fade(Paint.Gradient((0, top), (1, bottom)), 0, 14, 0, 186)
    }
    private static let calm = sky(0xA5DDE3, 0xDDF1EA)
    private static let weathers: [(name: String, paint: Paint)] = [
        ("sky.busy", sky(0x93CDE8, 0xD3ECF3)), ("sky.fog", sky(0xC3D0D6, 0xE3EAE9)),
        ("sky.storm", sky(0x76879F, 0xA9B8C6)), ("sky.hot", sky(0xF58F45, 0xFBB65C)),
        ("sky.night", sky(0x22335A, 0x40578A)),
    ]
    private static let paleSun = Outline.circle(120, 94, 62), hotSun = Outline.circle(120, 98, 60)
    private static let paleSunPaint = Paint.hex(0xFFE09A), hotSunPaint = Paint.hex(0xFFD06E)
    private static let ray = Outline.line((0, -91.5), (0, -97)), rayPaint = Paint.hex(0xF2A03A)
    private static let gusts: [(y: Double, length: Double)] = [(58, 28), (84, 18), (112, 24)]
    private static let hazePlaces: [(x: Double, y: Double)] = [(58, 92), (120, 60), (180, 86)]
    private static let haze = Outline("M0,0q-6,-7 0,-14t0,-14"), hazePaint = Paint.hex(0xD9542F)
    private static let moon = Outline("M168,34A22,22 0 1 0 184,68A18,18 0 1 1 168,34Z")
    private static let rainbow = [
        (Paint.hex(0xEB6A55), 92.0), (Paint.hex(0xF7BE4C), 84), (Paint.hex(0x63BC92), 76),
    ]
    private static let stars = Outline.drawn { path in
        for (x, y, size) in [(66.0, 58.0, 6.0), (88, 38, 4.4), (52, 92, 4.4), (122, 34, 5.2), (190, 104, 4.8)] {
            let center = CGPoint(x: x, y: y)
            path.move(to: CGPoint(x: x, y: y - size))
            path.addQuadCurve(to: CGPoint(x: x + size, y: y), control: center)
            path.addQuadCurve(to: CGPoint(x: x, y: y + size), control: center)
            path.addQuadCurve(to: CGPoint(x: x - size, y: y), control: center)
            path.addQuadCurve(to: CGPoint(x: x, y: y - size), control: center)
            path.closeSubpath()
        }
    }
}
