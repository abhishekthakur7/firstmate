import AppKit
import FirstMateReadings
import Observation

/// The state of every permission, and the only place that makes macOS ask for one. Call `ask(for:)` only when the
/// user presses a button.
@Observable
public final class PermissionCenter {
    private let gates: [any PermissionGate]
    private var states: [Permission: PermissionState] = [:]
    private var waiting: Set<Permission> = []

    /// - Parameter gates: One for each permission, in the order the interface lists them.
    public init(gates: [any PermissionGate]) {
        self.gates = gates
        Task { [weak self] in
            await self?.refresh()
            // The user may be coming back from System Settings, or have left a question unanswered.
            for await _ in NSApplication.activations {
                self?.waiting = []
                await self?.refresh()
            }
        }
    }

    var all: [Permission] { gates.map(\.permission) }

    func state(of permission: Permission) -> PermissionState { states[permission] ?? .notAsked }

    /// Whether macOS is showing its question.
    func isWaiting(for permission: Permission) -> Bool { waiting.contains(permission) }

    func ask(for permission: Permission) {
        guard let gate = gate(of: permission), waiting.insert(permission).inserted else { return }
        Task {
            states[permission] = await gate.request()
            waiting.remove(permission)
        }
    }

    func openSettings(for permission: Permission) {
        guard let gate = gate(of: permission) else { return }
        NSWorkspace.shared.open(gate.settingsPane)
    }

    func refresh() async {
        for gate in gates { states[gate.permission] = await gate.state() }
    }

    func refresh(_ permission: Permission) async {
        guard let gate = gate(of: permission) else { return }
        states[permission] = await gate.state()
    }

    private func gate(of permission: Permission) -> (any PermissionGate)? {
        gates.first { $0.permission == permission }
    }
}
