import FirstMateDesign
import FirstMateReadings
import SwiftUI

struct MacStatus: View {
    private struct Standing {
        let verdict: MacVerdict
        let memory: MemoryReading?
        let startupVolume: Volume?
    }

    @Environment(\.theme) private var theme
    @Environment(ActionFlow.self) private var actions: ActionFlow?
    let readings: OverviewReadings
    /// Nil in a picture, where nothing can be clicked.
    var show: ((ReadingID) -> Void)?

    var body: some View {
        HeldWhileHidden { standing } content: { standing in
            let words = OverviewWording(voice: theme.voice)
                .status(for: standing?.verdict ?? .gathering, freeStorage: standing?.startupVolume?.free)
            StatusBanner(
                title: words.title,
                detail: words.detail,
                tone: words.tone,
                mascot: standing.flatMap(mascot),
                details: standing.flatMap(details),
                remedy: standing.flatMap(remedy)
            )
        }
    }

    private var standing: Standing? {
        let disk = readings.disk.snapshot, memory = readings.memory.snapshot
        let verdict = MacVerdict(
            cpu: readings.cpu.snapshot.map { CPUVerdict($0) },
            memory: memory.map { MemoryVerdict($0) },
            disk: disk.map { DiskVerdict($0) },
            gpu: readings.gpu.snapshot.map { GPUVerdict($0) },
            energy: readings.energy.snapshot.map { EnergyVerdict($0) },
            sensors: readings.sensors.snapshot.map { SensorVerdict($0) }
        )
        if case .gathering = verdict { return nil }
        return Standing(verdict: verdict, memory: memory?.current, startupVolume: disk?.current.startupVolume)
    }

    private func mascot(for standing: Standing) -> MascotState? {
        if case .heat = standing.verdict.concern?.cause { .hot } else { nil }
    }

    private func details(for standing: Standing) -> TitledAction? {
        guard let show, let concern = standing.verdict.concern else { return nil }
        return TitledAction(title: OverviewWording(voice: theme.voice).detailsTitle(for: concern)) {
            show(concern.reading)
        }
    }

    /// The app is looked up in the memory reading whatever the problem is, because that one lists every
    /// running app.
    private func remedy(for standing: Standing) -> TitledAction? {
        guard
            case .inTrouble(let concern) = standing.verdict,
            let actions,
            let usage = standing.memory?.apps.first(where: { $0.app == concern.app })
        else { return nil }
        let target = ActionTarget(usage)
        guard actions.isAllowed(.quit, on: target) else { return nil }
        return TitledAction(title: "Quit \(usage.app.name)…", onHover: { actions.isPointerOnCulprit = $0 }) {
            actions.request(.quit, on: target, isCulprit: true)
        }
    }
}
