import CoreGraphics
import Foundation

nonisolated extension MascotScene {
    func drawBody() {
        sketch.faded(pose["body.o"]) {
            sketch.at(
                pose["cat.x"], pose["cat.y"] - 14, turned: pose["cat.r"], scaled: (pose["cat.sx"], pose["cat.sy"])
            ) {
                sketch.at(0, 14) {
                    sketch.fill(Self.feetShade, .cocoaShade)
                    sketch.fill(Self.feet, .cocoa)
                    sketch.fill(Self.body, .cream)
                    sketch.fill(Self.bodyShade, .creamShade)
                    drawScarf()
                }
            }
        }
    }

    private func drawScarf() {
        sketch.fill(Self.bib, .creamLight)
        sketch.at(0, -43, turned: pose["scarf.back"]) { sketch.fill(Self.backEnd, .navyLight) }
        sketch.at(0, -43, turned: pose["scarf.front"]) { sketch.fill(Self.frontEnd, .navy) }
        sketch.fill(Self.scarf, .navy)
        sketch.stroke(Self.scarfStripe, Self.stripePaint, 2.3)
        sketch.fill(Self.knot, .navyLight)
    }

    func drawTail() {
        let radian = Double.pi / 180, length = 92 * pose["tail.length"], width = pose["tail.width"]
        let lean = pose["tail.lean"] * radian
        let bend = (pose["tail.lean"] * 2.1).clamped(to: -100...100) * radian
        let curl = (pose["tail.lean"] * 0.4 + pose["tail.curl"] * 1.3) * radian
        let root = CGPoint(x: pose["tail.x"] + pose["cat.x"] * 0.8, y: -20 + pose["cat.y"] * 0.7)
        let tip = CGPoint(x: root.x + sin(lean) * length, y: root.y - cos(lean) * length)
        let curve = [
            root,
            CGPoint(x: root.x + sin(bend) * length * 0.62, y: root.y - cos(bend) * length * 0.5),
            CGPoint(x: tip.x - sin(curl) * length * 0.42, y: tip.y + cos(curl) * length * 0.42),
            tip,
        ]
        // Above a width of 14 the tail is frightened: the extra goes into hair that stands up.
        let fur = max(0, width - 14) * 0.55
        drawTail(
            along: curve,
            width: (min(width, 14) * 0.92 + fur * 0.6, min(width, 14) * 1.18 + fur * 1.1),
            fur: fur, rings: fur < 0.4 ? [0.66...0.72, 0.8...0.86] : [], shadow: (1.8, 1.8), opacity: pose["tail.o"]
        )
    }

    /// The sleeping cat's tail, hanging around the front of the boat.
    func drawWrappedTail() {
        let share = pose["wrappedTail.o"]
        guard share > 0.01 else { return }
        drawTail(
            along: [CGPoint(x: 67, y: -36), CGPoint(x: 84, y: -4), CGPoint(x: 44, y: 4), CGPoint(x: 2, y: -10)],
            width: (13, 16), share: share,
            rings: [0.66...0.73, 0.82...0.89].filter { share > $0.upperBound }, shadow: (1.4, 2)
        )
    }

    private func drawTail(
        along curve: [CGPoint], width: (Double, Double), fur: Double = 0, share: Double = 1, rings: [ClosedRange<Double>],
        shadow: (x: Double, y: Double), opacity: Double = 1
    ) {
        guard opacity > 0.01 else { return }
        let tail = Outline.ribbon(along: curve, width: width, fur: fur, part: 0...share)
        sketch.faded(opacity) {
            sketch.at(shadow.x, shadow.y) { sketch.fill(tail, .cocoaShade) }
            sketch.fill(tail, .cocoa)
            for ring in rings { sketch.fill(.ribbon(along: curve, width: width, part: ring), .cocoaShade) }
        }
    }

    func drawCurledBody() {
        sketch.faded(pose["curledBody.o"]) {
            sketch.at(0, pose["curledBody.y"] - 6, scaled: (1, pose["curledBody.sy"])) {
                sketch.at(0, 6) {
                    sketch.fill(Self.curl, .cream)
                    sketch.fill(Self.curlShade, .creamShade)
                    sketch.stroke(Self.haunch, .creamLine, 2.6)
                }
            }
        }
    }

    private static let feet = Outline.ellipse(-20, 2.4, 13, 8.6).union(.ellipse(20, 2.4, 13, 8.6))
    private static let feetShade = Outline.ellipse(-19.2, 3.4, 13, 9).union(.ellipse(20.8, 3.4, 13, 9))
    private static let body = Outline("M-35,-4C-43,-26 -33,-65 0,-66C33,-65 43,-26 35,-4C30,4 -30,4 -35,-4Z")
    private static let bodyShade = Outline(
        "M35,-4C43,-26 33,-65 6,-66C24,-54 30,-22 8,-2C16,2 31,2 35,-4Z"
    )
    private static let bib = Outline(
        "M-21,-52C-23,-40 -19,-31 -15,-26L-10.5,-29.6L-7,-19.6L-1.6,-25L2.6,-17L7,-25.4L12,-20.4L14.4,-29.6"
            + "C19,-34 23,-42 21,-52Z"
    )
    private static let scarf = Outline(
        "M-32,-61Q0,-47 32,-61C34,-57 33.6,-52 31,-49Q0,-33 -31,-49C-33.6,-52 -34,-57 -32,-61Z"
    )
    private static let scarfStripe = Outline("M-30.6,-53.6Q0,-39 30.6,-53.6"), stripePaint = Paint.hex(0xF4F7FA)
    private static let knot = Outline.ellipse(0, -42.6, 6.4, 5.4)
    private static let frontEnd = Outline("M-1,-1C-8,2 -15,7 -19,17L-7,20.4C-5,12 -3,6 1,1Z")
    private static let backEnd = Outline("M1,-1C8,2 14,8 17,18.6L5.6,20.4C5,12 3,6 -1,1Z")
    private static let curl = Outline("M-54,-6C-60,-34 -32,-62 8,-64C48,-65 74,-42 70,-10C60,4 -46,6 -54,-6Z")
    private static let curlShade = Outline(
        "M70,-10C74,-42 52,-64 14,-64C42,-54 52,-32 34,-14C22,-3 -30,-4 -53,-10C-48,6 60,4 70,-10Z"
    )
    private static let haunch = Outline("M30,-50C44,-44 52,-32 50,-20")
}
