import Foundation
import Observation

/// Launching with `-welcome YES` or `-welcome NO` decides for that run and leaves the record alone.
@Observable
public final class WelcomeRecord {
    private static let argument = "welcome"
    private static let key = "hasBeenWelcomed"

    private let defaults: UserDefaults
    private var isQuitting = false

    public private(set) var isDue: Bool

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isDue = Self.isOverridden(in: defaults)
            ? defaults.bool(forKey: Self.argument) : !defaults.bool(forKey: Self.key)
    }

    /// Quitting closes the welcome too, but the user has not finished with it: some permissions only take
    /// effect after a relaunch. Call this before the windows close.
    public func prepareToQuit() {
        isQuitting = true
    }

    /// Returns whether the user has finished with the welcome.
    func complete() -> Bool {
        guard !isQuitting else { return false }
        isDue = false
        if !Self.isOverridden(in: defaults) { defaults.set(true, forKey: Self.key) }
        return true
    }

    private static func isOverridden(in defaults: UserDefaults) -> Bool {
        defaults.object(forKey: argument) != nil
    }
}
