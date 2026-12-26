import FirstMateMonitoring
import FirstMateReadings

extension LiveReading<ResponsivenessReading> {
    func isUnresponsive(_ target: ActionTarget) -> Bool {
        snapshot?.current.isUnresponsive(target) ?? false
    }

    func badge(for target: ActionTarget) -> String? {
        isUnresponsive(target) ? "Not responding" : nil
    }
}
