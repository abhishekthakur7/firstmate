import FirstMateDesign
import Foundation
import Observation

/// Where the pointer is on a chart. Only a view that reads `age` is updated when the pointer moves, so the chart's
/// card must not.
@Observable
final class ChartPointer {
    let region = PointerRegion.Reference()
    private var latestAge: TimeInterval?

    /// Seconds from the pointed point to the end of the period.
    var age: TimeInterval? {
        // Reads the latest age even if the pointer is elsewhere, or a view would not hear of its return.
        get { latestAge.flatMap { region.containsPointer ? $0 : nil } }
        set { latestAge = newValue }
    }
}
