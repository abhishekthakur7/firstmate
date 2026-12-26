/// An app that keeps the Mac or its display from going to sleep when idle.
public struct SleepBlocker: Equatable, Sendable, Identifiable {
    public let app: AppIdentity
    public let processes: Set<ProcessIdentity>
    /// `nil` when none was given that would mean anything to a person.
    public let reason: SleepReason?

    public var id: AppIdentity { app }

    /// One for each app, in the order of the assertions.
    static func all<Figures>(behind assertions: [SleepAssertion], among apps: [AppUsage<Figures>]) -> [SleepBlocker] {
        var blockers: [SleepBlocker] = []
        for assertion in assertions {
            guard let (app, process) = culprit(of: assertion, among: apps) else { continue }
            let reason = assertion.reason == .stated(app.name) ? nil : assertion.reason
            if let index = blockers.firstIndex(where: { $0.app == app }) {
                let known = blockers[index]
                blockers[index] = SleepBlocker(
                    app: app, processes: known.processes.union([process]), reason: known.reason ?? reason
                )
            } else {
                blockers.append(SleepBlocker(app: app, processes: [process], reason: reason))
            }
        }
        return blockers
    }

    /// macOS is named only when neither side of the assertion belongs to an app.
    private static func culprit<Figures>(
        of assertion: SleepAssertion,
        among apps: [AppUsage<Figures>]
    ) -> (app: AppIdentity, process: ProcessIdentity)? {
        let candidates = [assertion.beneficiary, assertion.holder].compactMap(\.self).compactMap { pid in
            apps.lazy.compactMap { usage in
                usage.processes.first { $0.process.id.pid == pid }.map { (app: usage.app, process: $0.process.id) }
            }.first
        }
        return candidates.first { $0.app != .macOS } ?? candidates.first
    }
}
