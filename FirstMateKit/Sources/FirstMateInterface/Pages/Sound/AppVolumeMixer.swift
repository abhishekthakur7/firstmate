import FirstMateReadings
import Foundation
import Observation

@Observable
public final class AppVolumeMixer {
    private static let key = "appVolumes"

    private let control: any SoundControl
    private let permissions: PermissionCenter
    private let defaults: UserDefaults
    /// Applies changes in order while a slider moves, and skips those that a newer one has overtaken.
    private let changes: AsyncStream<[AppIdentity: AppVolume]>.Continuation
    /// Apps that have played since First Mate started. The others stay out of the list, because most apps
    /// connect to the sound system without ever making a sound.
    private var heard: Set<AppIdentity> = []

    private(set) var volumes: [AppIdentity: AppVolume]
    /// Set by `resetAll()` until the next change, so that it can be undone.
    private var volumesBeforeReset: [AppIdentity: AppVolume]?
    private(set) var apps: [SoundingApp] = []
    private(set) var output: SoundOutput?
    private(set) var levels: [AppIdentity: Double] = [:]
    private var refused: [AppIdentity: SoundRefusal] = [:]
    private(set) var hasGivenUp = false

    public init(control: any SoundControl, permissions: PermissionCenter, defaults: UserDefaults = .standard) {
        self.control = control
        self.permissions = permissions
        self.defaults = defaults
        volumes = Self.savedVolumes(in: defaults)
        let (stream, changes) = AsyncStream.makeStream(
            of: [AppIdentity: AppVolume].self, bufferingPolicy: .bufferingNewest(1)
        )
        self.changes = changes
        Task {
            for await volumes in stream { await control.setVolumes(volumes) }
        }
        Task { [weak self] in
            for await state in control.states { self?.update(from: state) }
        }
        Task {
            for await _ in Observations({ permissions.state(of: .audio) }) { await control.permissionChanged() }
        }
        if !volumes.isEmpty { changes.yield(volumes) }
    }

    /// False while every app plays at its own volume, whatever the user has chosen.
    var isInControl: Bool { permissions.state(of: .audio) == .granted && !hasGivenUp }

    /// Why this one app plays at its own volume although others can be changed.
    func refusal(of app: AppIdentity) -> SoundRefusal? {
        isInControl ? refused[app] : nil
    }

    /// The volume the app really plays at, which is not the chosen one while that cannot be applied.
    func appliedVolume(of app: AppIdentity) -> AppVolume {
        isInControl && refused[app] == nil ? chosenVolume(of: app) : .full
    }

    func setLevel(_ level: Double, of app: AppIdentity) {
        change(app, to: AppVolume(level: level, isMuted: false))
    }

    func setMuted(_ isMuted: Bool, of app: AppIdentity) {
        change(app, to: AppVolume(level: chosenVolume(of: app).level, isMuted: isMuted))
    }

    func resetAll() {
        volumesBeforeReset = volumes
        apply([:])
    }

    var canUndoReset: Bool { volumesBeforeReset != nil }

    func undoReset() {
        guard let volumesBeforeReset else { return }
        self.volumesBeforeReset = nil
        apply(volumesBeforeReset)
    }

    /// Keeps the apps and their levels up to date until the calling task is cancelled.
    func watch() async {
        await control.setWatched(true)
        while !Task.isCancelled { try? await Task.sleep(for: .seconds(3600)) }
        await control.setWatched(false)
    }

    func retry() async {
        await control.retry()
    }

    /// Gives every app its own sound back. The app must wait for this before it quits.
    public func close() async {
        await control.close()
    }

    private func chosenVolume(of app: AppIdentity) -> AppVolume {
        volumes[app] ?? .full
    }

    private func change(_ app: AppIdentity, to volume: AppVolume) {
        volumesBeforeReset = nil
        var changed = volumes
        changed[app] = volume == .full ? nil : volume
        apply(changed)
    }

    private func apply(_ volumes: [AppIdentity: AppVolume]) {
        self.volumes = volumes
        save()
        changes.yield(volumes)
    }

    /// Assigns only what changed, because observers redraw even when the new value equals the old one.
    private func update(from state: SoundState) {
        heard.formUnion(state.apps.filter(\.isPlaying).map(\.app))
        // A reset must not take a quiet app off the list, because the offer to undo it would go with the last one.
        let adjusted = volumesBeforeReset ?? volumes
        let listed = state.apps.filter { heard.contains($0.app) || adjusted[$0.app] != nil }
        if apps != listed { apps = listed }
        if output != state.output { output = state.output }
        if levels != state.levels { levels = state.levels }
        if refused != state.refused { refused = state.refused }
        if hasGivenUp != state.hasGivenUp { hasGivenUp = state.hasGivenUp }
    }

    private func save() {
        let levels = volumes.mapValues(\.level).filter { $0.value != 1 }
        defaults.set(try? JSONEncoder().encode(levels), forKey: Self.key)
    }

    private static func savedVolumes(in defaults: UserDefaults) -> [AppIdentity: AppVolume] {
        guard
            let data = defaults.data(forKey: key),
            let levels = try? JSONDecoder().decode([AppIdentity: Double].self, from: data)
        else { return [:] }
        return levels.mapValues(AppVolume.init(remembered:))
    }
}
