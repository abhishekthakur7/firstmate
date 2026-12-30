import FirstMateDesign
import FirstMateReadings

struct OnboardingWording {
    let voice: Voice

    func title(of step: OnboardingStep) -> String {
        switch step {
        case .welcome: voice.pick(plain: "Meet your Mac.", terse: "Welcome to First Mate")
        case .gathering:
            voice.pick(plain: "One app can be dozens of small processes.", terse: "Many processes, one app")
        case .look: voice.pick(plain: "How should it look?", terse: "Choose a look")
        case .permissions: voice.pick(plain: "A few things to ask for.", terse: "A few permissions")
        case .menuBar: voice.pick(plain: "What should sit in the menu bar?", terse: "Choose what the menu bar shows")
        case .finish: voice.pick(plain: "That’s everything.", terse: "All set")
        }
    }

    func detail(of step: OnboardingStep, sendsNotifications: Bool) -> String {
        switch step {
        case .welcome:
            voice.pick(
                plain: """
                    First Mate tells you what is keeping it busy, which app is behind it, and what you can do. \
                    In plain words.
                    """,
                terse: "See what your Mac is busy with, and which app to thank for it."
            )
        case .gathering:
            voice.pick(
                plain: """
                    Your Mac lists every one on its own line. First Mate gathers them under the app that started them, \
                    so you get one name and one total.
                    """,
                terse: "A browser alone can run dozens of helpers. First Mate counts them all as one."
            )
        case .look:
            voice.pick(
                plain: "Pick what you like. You can change it later in Settings.",
                terse: "The figures are the same in every theme. Change it later in Settings."
            )
        case .permissions:
            voice.pick(
                plain: """
                    Say yes to what you find useful. First Mate works without the rest. You can allow more later in \
                    Settings, or turn any off in System Settings.
                    """,
                terse: """
                    Each one switches on a single feature, and all are optional. Allow them later in Settings, or turn \
                    them off in System Settings.
                    """
            )
        case .menuBar:
            voice.pick(
                plain: "Pick the readings you care about. Click them in the menu bar any time for the full story.",
                terse: "The menu bar above is already showing your choice."
            )
        case .finish where sendsNotifications:
            voice.pick(
                plain: """
                    First Mate is keeping watch from the menu bar. You will hear from it only when something \
                    needs you.
                    """,
                terse: "First Mate is watching quietly. It will speak up if an app needs your attention."
            )
        case .finish:
            voice.pick(
                plain: "First Mate is keeping watch from the menu bar. Anything that needs you is listed on Overview.",
                terse: "First Mate is watching quietly. Alerts are listed on Overview."
            )
        }
    }

    func next(after step: OnboardingStep) -> String {
        switch step {
        case .welcome: voice.pick(plain: "Show Me How", terse: "Continue")
        case .gathering: voice.pick(plain: "Got It", terse: "Continue")
        case .look, .permissions, .menuBar: "Continue"
        case .finish: "Open First Mate"
        }
    }

    var skip: String { "Skip Setup" }

    /// Made-up apps, not what this Mac runs.
    var gathering: GatheringPicture {
        let megabyte = 1_048_576.0
        let processes = [
            ("Main window", 820.0), ("GPU helper", 610), ("Tab", 740), ("Tab", 520), ("Extension", 120), ("Network", 160),
            ("Tab", 430), ("Storage", 70), ("Tab", 260), ("Audio", 40), ("Tab", 210),
        ]
        let memory = MemoryWording(voice: voice)
        func app(_ name: String, _ symbol: String, _ subject: Subject, _ count: Int, _ size: Double) -> GatheringPicture.App {
            .init(
                name: name, symbol: symbol, subject: subject, processCount: count, amount: memory.amount(size * megabyte).text
            )
        }
        return GatheringPicture(
            titles: voice == .plain
                ? ("What your Mac lists", "What you see here")
                : ("What macOS runs", "What First Mate shows"),
            apps: [
                app("Web Browser", "globe", .cpu, 41, 5550),
                app("Code Editor", "chevron.left.forwardslash.chevron.right", .gpu, 21, 2365),
                app("Team Chat", "ellipsis.message.fill", .energy, 11, 1106),
            ],
            processes: processes.map {
                .init(name: $0.0, amount: memory.amount($0.1 * megabyte).text, size: $0.1 / 820)
            },
            note: """
                This example is memory. The same goes for processor, disk, network, graphics and battery. \
                Open an app to see each process.
                """
        )
    }

    var facts: [OnboardingShell.Fact] {
        [
            .init(
                title: "One name, one total",
                text: "Every helper process is counted toward the app that started it.",
                symbol: "gauge.with.dots.needle.50percent",
                subject: .overview
            ),
            .init(
                title: "Told once, in plain words",
                text: "When something is wrong, First Mate names the app and suggests what to do.",
                symbol: "bell",
                subject: .sensors
            ),
            .init(
                title: "\(HistoryRetention.standard.name) to look back on",
                text: "Readings are kept on this Mac, so you can check what happened yesterday.",
                symbol: "clock.arrow.circlepath",
                subject: .memory
            ),
        ]
    }
}
