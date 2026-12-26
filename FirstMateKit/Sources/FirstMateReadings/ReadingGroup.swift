/// Readings that are taken equally often. The raw value is saved in the user's settings.
public enum ReadingGroup: String, CaseIterable, Sendable {
    case activity
    case sensors
    case projects
}
