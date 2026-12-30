import FirstMateReadings
import Foundation
import os

/// Changes the volume of apps through a separate audio process, which runs only while at least one app has
/// a changed volume.
public actor SystemSoundControl: SoundControl {
    /// After more failures than this within `failurePeriod`, every app is left alone until `retry()`.
    private static let failuresAllowed = 3
    private static let failurePeriod = Duration.seconds(60)
    /// Multiplied by the number of recent failures.
    private static let restartDelay = Duration.seconds(1)
    private static let permissionLifetime = Duration.seconds(15)
    private static let clientsLifetime = Duration.milliseconds(900)
    private static let log = Logger(subsystem: "dev.firstmate.FirstMate", category: "sound")

    public nonisolated let states: AsyncStream<SoundState>
    private nonisolated let publish: AsyncStream<SoundState>.Continuation

    private let permission: any PermissionGate
    private let lister: any ProcessLister
    private let clock = SuspendingClock()
    private var audioSystem: AudioSystemObserver?
    private var connection: SoundProcessConnection?

    private var state = SoundState()
    private var volumes: [AppIdentity: AppVolume] = [:]
    private var isWatched = false
    private var recentFailures: [SuspendingClock.Instant] = []

    private var cachedPermission: (state: PermissionState, readAt: SuspendingClock.Instant)?
    private var clientsReadAt: SuspendingClock.Instant?
    private var cachedProcesses: (pids: Set<Int32>, records: [ProcessRecord]) = ([], [])

    private var updateLoop: Task<Void, Never>?
    private var sleep: Task<Void, Never>?
    private var needsUpdate = false

    public init(permission: any PermissionGate, lister: any ProcessLister) {
        self.permission = permission
        self.lister = lister
        (states, publish) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1))
    }

    public func permissionChanged() {
        cachedPermission = nil
        updateSoon()
    }

    public func setVolumes(_ volumes: [AppIdentity: AppVolume]) {
        self.volumes = volumes
        startOrUpdateSoon()
    }

    public func setWatched(_ isWatched: Bool) {
        self.isWatched = isWatched
        startOrUpdateSoon()
    }

    public func retry() {
        recentFailures = []
        state.hasGivenUp = false
        startOrUpdateSoon()
    }

    public func close() {
        updateLoop?.cancel()
        updateSoon()
        disconnect()
    }

    private func startOrUpdateSoon() {
        updateSoon()
        guard updateLoop == nil else { return }
        audioSystem = AudioSystemObserver { [weak self] in
            Task { await self?.audioSystemChanged() }
        }
        updateLoop = Task {
            await endLeftoverProcesses()
            while !Task.isCancelled {
                needsUpdate = false
                await update()
                if !needsUpdate, !Task.isCancelled { await sleepUntilNextUpdate() }
            }
        }
    }

    private func updateSoon() {
        needsUpdate = true
        sleep?.cancel()
    }

    private func audioSystemChanged() {
        clientsReadAt = nil
        updateSoon()
    }

    private func update() async {
        await refreshApps()
        if !volumes.isEmpty { await refreshPermission() }
        let permission = cachedPermission?.state ?? .notAsked
        let requests = state.hasGivenUp ? [] : TapRequest.requests(
            for: state.apps,
            volumes: volumes,
            output: state.output,
            permission: permission
        )
        if !Task.isCancelled { await send(requests) }
        // The interface may not have noticed yet that the permission was taken away.
        if permission != .granted { refuseAll() }
        publish.yield(state)
    }

    private func sleepUntilNextUpdate() async {
        let interval: Duration = if isWatched, state.levels.values.contains(where: { $0 > 0 }) {
            .milliseconds(70)
        } else if connection != nil || isWatched {
            .seconds(1)
        } else {
            .seconds(3600)
        }
        let sleep = Task { _ = try? await Task.sleep(for: interval, tolerance: interval / 10, clock: .suspending) }
        self.sleep = sleep
        await sleep.value
        self.sleep = nil
    }

    private func refreshPermission() async {
        if let cachedPermission, clock.now - cachedPermission.readAt <= Self.permissionLifetime { return }
        cachedPermission = (await permission.state(), clock.now)
    }

    private func refreshApps() async {
        if let clientsReadAt, clock.now - clientsReadAt < Self.clientsLifetime { return }
        guard let audioSystem else { return }
        let ownPIDs = [ProcessInfo.processInfo.processIdentifier, connection?.pid]
        let clients = audioSystem.clients().filter { !ownPIDs.contains($0.pid) }
        clientsReadAt = clock.now
        state.output = audioSystem.defaultOutput()
        let pids = Set(clients.map(\.pid))
        if pids != cachedProcesses.pids { cachedProcesses = (pids, await lister.runningProcesses()) }
        state.apps = SoundingApp.fold(clients, processes: cachedProcesses.records)
    }

    private func send(_ requests: [TapRequest]) async {
        state.levels = [:]
        state.refused = [:]
        guard !requests.isEmpty else { return disconnect() }
        do {
            let connection = try connection ?? SoundProcessConnection()
            self.connection = connection
            if let report = await connection.send(requests) {
                state.levels = report.levels
                state.refused = report.refused
                return
            }
            connection.end()
        } catch {
            Self.log.error("Could not start the audio process: \(error, privacy: .public)")
        }
        connection = nil
        if !Task.isCancelled { await recordFailure() }
    }

    private func refuseAll() {
        state.refused = volumes.mapValues { _ in .failed }
    }

    private func disconnect() {
        connection?.end()
        connection = nil
    }

    private func recordFailure() async {
        recentFailures = recentFailures.filter { clock.now - $0 < Self.failurePeriod } + [clock.now]
        state.hasGivenUp = recentFailures.count > Self.failuresAllowed
        Self.log.error("The audio process ended unexpectedly, \(self.recentFailures.count) times lately")
        needsUpdate = true
        refuseAll()
        guard !state.hasGivenUp else { return }
        publish.yield(state)
        try? await Task.sleep(for: Self.restartDelay * recentFailures.count, clock: .suspending)
    }

    /// Audio processes end with First Mate. One is left over only if both froze or crashed together.
    private func endLeftoverProcesses() async {
        let path = (try? SoundProcess.executable.resourceValues(forKeys: [.canonicalPathKey]))?.canonicalPath
        let launchd: Int32 = 1
        for process in await lister.runningProcesses()
        where process.executablePath == path && process.parent == launchd {
            kill(process.id.pid, SIGKILL)
        }
    }
}
