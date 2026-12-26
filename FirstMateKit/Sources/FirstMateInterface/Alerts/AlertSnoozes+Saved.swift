import FirstMateReadings
import Foundation

/// Kept as text, so a launch argument such as `-alertSnoozes none` can clear it.
extension AlertSnoozes {
    private static let key = "alertSnoozes"

    static func saved(in defaults: UserDefaults) -> AlertSnoozes {
        let text = defaults.string(forKey: key) ?? ""
        return (try? JSONDecoder().decode(AlertSnoozes.self, from: Data(text.utf8))) ?? AlertSnoozes()
    }

    func save(in defaults: UserDefaults) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(String(decoding: data, as: UTF8.self), forKey: Self.key)
    }
}
