/// Who can see the readings at the moment.
public enum Audience: Sendable {
    /// The window or the popover is on screen.
    case watching
    /// The menu bar item is all there is to see.
    case glancing
    /// The display is asleep.
    case absent
}
