import SwiftUI

/// How a reading's figure for one app is shown, in a ranking and as a line of its own.
struct AppFigure {
    let rankingTitle: String
    let color: Color
    let format: (Double) -> String
    let axisLabel: (Double) -> String
    /// The top of the axis for a line with the given highest value.
    let ceiling: (Double) -> Double
}
