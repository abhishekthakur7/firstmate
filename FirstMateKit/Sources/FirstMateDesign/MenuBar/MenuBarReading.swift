public struct MenuBarReading: Equatable, Sendable, Identifiable {
    public let id: String
    /// An abbreviation, such as "MEM".
    public let label: String
    /// The full name and the value in words, for VoiceOver.
    public let spokenText: String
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
        spokenText: String,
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
        self.spokenText = spokenText
        self.value = value
        self.showsLabelBesideValue = showsLabelBesideValue
        self.compactValue = compactValue ?? value
        self.widestValue = widestValue
        self.widestCompactValue = widestCompactValue
        self.levels = levels
        self.isProblem = isProblem
    }

    /// Whether both come out the same in a picture. The icon shows no more than whether there is a problem.
    public func looksLike(_ other: MenuBarReading, in display: MenuBarDisplay) -> Bool {
        guard isProblem == other.isProblem else { return false }
        if display == .icon { return true }
        guard id == other.id, label == other.label else { return false }
        return switch display {
        case .graphs: levels == other.levels
        case .compact: compactValue == other.compactValue && widestCompactValue == other.widestCompactValue
        case .numbers, .icon:
            value == other.value && widestValue == other.widestValue
                && showsLabelBesideValue == other.showsLabelBesideValue
        }
    }
}
