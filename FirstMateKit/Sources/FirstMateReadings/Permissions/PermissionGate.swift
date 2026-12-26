import Foundation

public protocol PermissionGate: Sendable {
    var permission: Permission { get }
    var settingsPane: URL { get }

    /// Never prompts the user.
    func state() async -> PermissionState
    /// Prompts the user and waits for the answer. macOS prompts only once; after that, this returns the earlier
    /// answer.
    func request() async -> PermissionState
}
