public struct MenuBarReading: Equatable, Sendable, Identifiable {
    public let id: String
    /// An abbreviation, such as "MEM".
    public let label: String
    public let value: String
    /// False when the value explains itself, for example with arrows.
    public let showsLabelBesideValue: Bool
    /// Shown below the label, so it has to be shorter than `value`.
    public let compactValue: String
    /// The widest that `value` usually gets. Room is kept for it, so that neighbours do not shift with every reading.
    let widestValue: String
    let widestCompactValue: String
    /// From 0 to 1, oldest first.
    public let levels: [Double]
    public let isProblem: Bool

    public init(
        id: String,
        label: String,
        value: String,
        showsLabelBesideValue: Bool,
        compactValue: String?,
        widestValue: String,
        widestCompactValue: String,
        levels: [Double],
        isProblem: Bool
    ) {
        self.id = id
        self.label = label
        self.value = value
        self.showsLabelBesideValue = showsLabelBesideValue
        self.compactValue = compactValue ?? value
        self.widestValue = widestValue
        self.widestCompactValue = widestCompactValue
        self.levels = levels
        self.isProblem = isProblem
    }
}
