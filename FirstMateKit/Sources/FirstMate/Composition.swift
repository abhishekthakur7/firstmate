import FirstMateInterface
import FirstMateMonitoring
import FirstMateReadings
import FirstMateStorage
import FirstMateSystem
import Foundation

/// New readings and pages are registered here.
final class Composition {
    let look = LookPreferences()
    let menuBarPreferences = MenuBarPreferences()
    let loginItem = LoginItemPreference(item: SystemLoginItem())
    let welcome = WelcomeRecord()
    let permissions: PermissionCenter

    let archive: StoredHistory
    let history: HistoryLibrary
    let monitor: Monitor
    let readingRates: ReadingRatePreferences
    private let audience: AudienceWatch
    let readings: OverviewReadings
    let responsiveness: LiveReading<ResponsivenessReading>
    let alerts: AlertCenter

    let processActions: ProcessActions
    /// The window and the popover have one each, so that a question appears where the user asked for the action.
    let windowActions: ActionFlow
    let popoverActions: ActionFlow
    let quitCommand: QuitCommand
    let volumeMixer: AppVolumeMixer

    /// The pages whose readings can go in the menu bar.
    let readingPages: [Page]
    let pages: [Page]
    let navigation: Navigation
    let sharing: PictureSharing

    init() {
        let folder = Self.dataFolder
        archive = StoredHistory(
            folder: folder,
            recentSpan: Monitor.liveSpan,
            retention: HistoryLibrary.savedRetention()
        )
        history = HistoryLibrary(archive: archive)

        let alertMonitor = AlertMonitor(rules: AlertRule.saved(), history: archive, log: archive)
        monitor = Monitor(
            lister: KernelProcessLister(),
            meter: KernelResourceMeter(),
            history: archive,
            alerts: alertMonitor,
            schedule: ReadingRatePreferences.savedSchedule()
        )
        readingRates = ReadingRatePreferences { [monitor] in monitor.follow($0) }
        audience = AudienceWatch { [monitor] in monitor.follow($0) }

        processActions = ProcessActions(
            rules: ActionRules(ownPID: ProcessInfo.processInfo.processIdentifier),
            lister: KernelProcessLister(),
            control: SystemProcessControl(),
            journal: PauseJournalFile(folder: folder)
        )
        quitCommand = QuitCommand(actions: processActions, look: look)
        let openFiles = OpenFilesSurvey(lister: KernelProcessLister(), lookup: KernelOpenFilesLookup())
        windowActions = ActionFlow(actions: processActions, openFiles: openFiles)
        popoverActions = ActionFlow(actions: processActions, openFiles: openFiles)

        let audioPermission = AudioPermission()
        permissions = PermissionCenter(gates: [NotificationPermission(), audioPermission, LocationPermission()])
        volumeMixer = AppVolumeMixer(
            control: SystemSoundControl(permission: audioPermission, lister: KernelProcessLister()),
            permissions: permissions
        )

        let cpu = monitor.follow(CPUProbe())
        let memory = monitor.follow(MemoryProbe())
        let disk = monitor.follow(DiskProbe())
        let network = monitor.follow(NetworkProbe())
        let gpu = monitor.follow(GPUProbe())
        let energy = monitor.follow(EnergyProbe())
        let sensors = monitor.follow(SensorProbe())
        responsiveness = monitor.follow(ResponsivenessProbe())
        let projects = ProjectBoard(monitor.follow(ProjectProbe()), processor: cpu, memory: memory)
        readings = OverviewReadings(
            cpu: cpu, memory: memory, disk: disk, network: network, gpu: gpu, energy: energy, sensors: sensors
        )

        readingPages = [
            .cpu(cpu),
            .memory(memory, processor: cpu),
            .disk(disk, processor: cpu),
            .network(network, processor: cpu),
            .gpu(gpu),
            .energy(energy),
            .sensors(sensors, processor: cpu),
        ]
        pages = [.overview(readings), .alerts()] + readingPages + [
            .sound(volumeMixer),
            .projects(projects),
            .settings(
                look, menuBar: menuBarPreferences, readingPages: readingPages, loginItem: loginItem,
                readingRates: readingRates
            ),
            .about(version: Self.version, releases: GitHubReleases(), mac: .thisMac()),
        ]
        navigation = Navigation(startingAt: pages[0].id)

        alerts = AlertCenter(
            monitor: alertMonitor,
            log: archive,
            notifier: NotificationCenterNotifier(),
            permissions: permissions,
            look: look,
            show: { [navigation] destination in
                navigation.show(destination)
                MainWindow.open()
            },
            quit: { [windowActions] app in Task { await windowActions.requestQuit(of: app) } }
        )
        sharing = PictureSharing(readings: readings, look: look, history: history, alerts: alerts)
    }

    private static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "–"
    }

    /// Launching with `-historyFolder <path>` keeps a trial run from touching the real history.
    private static var dataFolder: URL {
        UserDefaults.standard.string(forKey: "historyFolder").map { URL(filePath: $0) }
            ?? .applicationSupportDirectory.appending(path: "First Mate")
    }
}
