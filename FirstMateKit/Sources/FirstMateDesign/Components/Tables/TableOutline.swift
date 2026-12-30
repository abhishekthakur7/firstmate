import SwiftUI

/// The rows on show, from top to bottom, and where the keys of a list lead among them.
struct TableOutline {
    struct Line {
        enum Kind { case plain, closed, open, more }

        let id: AnyHashable
        var parent: AnyHashable?
        var kind = Kind.plain
    }

    struct Step: Equatable {
        let selection: AnyHashable
        /// The row to open or close.
        var toggled: AnyHashable?
    }

    let lines: [Line]

    /// - Parameter selected: `nil` when nothing on show is selected.
    func step(for key: KeyEquivalent, from selected: AnyHashable?) -> Step? {
        guard let index = lines.firstIndex(where: { $0.id == selected }) else {
            return switch key {
            case .downArrow: lines.first.map { Step(selection: $0.id) }
            case .upArrow: lines.last.map { Step(selection: $0.id) }
            default: nil
            }
        }
        let line = lines[index]
        switch (key, line.kind) {
        case (.downArrow, _): return Step(selection: lines[min(index + 1, lines.count - 1)].id)
        case (.upArrow, _): return Step(selection: lines[max(index - 1, 0)].id)
        case (.rightArrow, .closed), (.leftArrow, .open): return Step(selection: line.id, toggled: line.id)
        case (.rightArrow, .more), (.space, .more), (.return, .more):
            // The row may be gone afterwards. From the one before it, Down leads to the first row it revealed.
            return Step(selection: lines[max(index - 1, 0)].id, toggled: line.id)
        case (.leftArrow, _): return Step(selection: line.parent ?? line.id)
        case (.rightArrow, _): return Step(selection: line.id)
        default: return nil
        }
    }
}
