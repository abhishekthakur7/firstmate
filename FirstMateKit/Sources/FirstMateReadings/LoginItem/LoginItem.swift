import Foundation

public protocol LoginItem: Sendable {
    var settingsPane: URL { get }

    func state() -> LoginItemState
    func setEnabled(_ isEnabled: Bool) throws
}
