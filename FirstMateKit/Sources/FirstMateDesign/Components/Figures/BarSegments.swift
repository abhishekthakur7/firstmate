import CoreGraphics

/// Divides a bar among its parts. Every part gets a minimum width so that small ones stay visible, and
/// the gaps come out of the bar so that it never outgrows its frame.
struct BarSegments {
    struct Segment {
        let part: Breakdown.Part?
        let x: CGFloat
        let width: CGFloat
    }

    /// Left to right. A segment without a part is the remainder that the parts leave empty.
    let segments: [Segment]

    init(_ parts: [Breakdown.Part], width: CGFloat, gap: CGFloat, minimum: CGFloat) {
        let visible = parts.filter { $0.fraction > 0 }
        let sum = visible.reduce(0) { $0 + $1.fraction }
        var pieces: [(part: Breakdown.Part?, fraction: Double)] = visible.map { ($0, $0.fraction / max(sum, 1)) }
        if sum < 0.995 { pieces.append((nil, 1 - sum)) }

        let gaps = gap * CGFloat(max(0, pieces.count - 1))
        let shared = max(0, width - gaps - minimum * CGFloat(pieces.count))
        var x: CGFloat = 0
        segments = pieces.map { piece in
            let segment = Segment(part: piece.part, x: x, width: minimum + shared * piece.fraction)
            x += segment.width + gap
            return segment
        }
    }
}
