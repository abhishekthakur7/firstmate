import FirstMateDesign

enum MenuBarArrangement: String {
    /// One item that holds every reading.
    case together
    /// An item for each reading.
    case separate

    /// The readings of each item, from left to right. An item of its own is named after its reading even when it is
    /// the only one, so that it stays the same item while others come and go. The shared item has no name.
    func items(
        for readings: [MenuBarReading], display: MenuBarDisplay
    ) -> [(name: MenuBarReading.ID?, readings: [MenuBarReading])] {
        if self == .together || display == .icon || readings.isEmpty { return [(nil, readings)] }
        return readings.map { ($0.id, [$0]) }
    }
}
