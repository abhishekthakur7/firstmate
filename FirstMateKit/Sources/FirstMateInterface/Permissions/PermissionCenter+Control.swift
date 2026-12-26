import FirstMateDesign
import FirstMateReadings

extension PermissionCenter {
    func control(for permission: Permission) -> PermissionControl {
        PermissionControl(status: status(of: permission)) { [self] in
            ask(for: permission)
        } openSettings: { [self] in
            openSettings(for: permission)
        }
    }

    private func status(of permission: Permission) -> PermissionControl.Status {
        if isWaiting(for: permission) { return .waiting }
        return switch state(of: permission) {
        case .notAsked: .notAsked
        case .granted: .allowed
        case .refused: .refused
        }
    }
}
