import CoreGraphics

nonisolated extension MascotScene {
    /// The list that Biscuit ticks mice off on. It scrolls by a row after each.
    func drawCrewList(at paw: CGPoint) {
        let length = 84 * pose["list.s"]
        sketch.faded(pose["list.o"]) {
            sketch.at(paw.x - 2, paw.y + 1) {
                let sheet = Outline.rectangle(CGRect(x: -16, y: 0, width: 32, height: length))
                sketch.fill(sheet, .paper)
                sketch.fill(.rectangle(CGRect(x: 8, y: 0, width: 8, height: length)), .paperShade, opacity: 0.6)
                sketch.clipped(to: sheet, draw: drawRows)
                sketch.fill(Self.topRoll, .paperShade)
                sketch.at(0, length) {
                    sketch.fill(Self.bottomRoll, .paperShade)
                    sketch.stroke(Self.rollLine, Self.boxPaint, 1.6)
                }
            }
        }
    }

    /// The row being ticked is always at the same height, and those above it are done.
    private func drawRows() {
        let scroll = pose["list.scroll"], first = Int(scroll)
        for place in -1..<8 {
            let row = place + first, y = (Double(place + 1) - scroll + Double(first)) * 12 + 3
            sketch.at(0, y) {
                guard row >= 1 else {
                    if row == 0 { sketch.stroke(Self.title, .navyLight, 3.4) }
                    return
                }
                if !isSmall {
                    sketch.stroke(.line((-2, 0), (-2 + Self.nameLengths[row % 6], 0)), Self.namePaint, 2.8)
                    sketch.stroke(Self.box, Self.boxPaint, 1.4)
                }
                drawTick(share: place < 1 ? 1 : place == 1 ? pose["tick"] : 0)
            }
        }
    }

    private func drawTick(share: Double) {
        guard share > 0.02 else { return }
        let down = min(1, share * 2.5), up = max(0, (share - 0.4) / 0.6)
        sketch.stroke(.drawn { path in
            path.move(to: CGPoint(x: -12, y: -1))
            path.addLine(to: CGPoint(x: -12 + 3 * down, y: -1 + 3.4 * down))
            if up > 0 { path.addLine(to: CGPoint(x: -9 + 5 * up, y: 2.4 - 7 * up)) }
        }, .teal, isSmall ? 4 : 2.6)
    }

    private static let title = Outline.line((-10, 0), (10, 0))
    private static let nameLengths = [11.0, 7, 10, 6, 9, 8], namePaint = Paint.hex(0xB9AE9C)
    private static let box = Outline("M-11,-2h4v4h-4Z"), boxPaint = Paint.hex(0xCDBFA8)
    private static let topRoll = Outline(
        "M-19,-5Q-19,-7 -17,-7H17Q19,-7 19,-5V2Q19,4 17,4H-17Q-19,4 -19,2Z"
    )
    private static let bottomRoll = Outline(
        "M-18,-4Q-18,-6 -16,-6H16Q18,-6 18,-4V3Q18,5 16,5H-16Q-18,5 -18,3Z"
    )
    private static let rollLine = Outline.line((-15, 1.6), (15, 1.6))
}
