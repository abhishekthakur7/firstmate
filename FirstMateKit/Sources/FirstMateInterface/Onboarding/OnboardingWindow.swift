import FirstMateDesign
import FirstMateReadings
import SwiftUI

public struct OnboardingWindow: View {
    public static let id = "welcome"

    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    @State private var step = OnboardingStep.welcome
    private let look: LookPreferences
    private let permissions: PermissionCenter
    private let menuBar: MenuBarPreferences
    private let readingPages: [Page]
    private let loginItem: LoginItemPreference
    private let record: WelcomeRecord

    /// - Parameter readingPages: The pages whose readings can go in the menu bar.
    public init(
        look: LookPreferences,
        permissions: PermissionCenter,
        menuBar: MenuBarPreferences,
        readingPages: [Page],
        loginItem: LoginItemPreference,
        record: WelcomeRecord
    ) {
        self.look = look
        self.permissions = permissions
        self.menuBar = menuBar
        self.readingPages = readingPages
        self.loginItem = loginItem
        self.record = record
    }

    public var body: some View {
        OnboardingShell(
            scene: scene,
            title: wording.title(of: step),
            detail: wording.detail(
                of: step, sendsNotifications: permissions.state(of: .notifications) == .granted
            ),
            facts: step == .welcome ? wording.facts : [],
            progress: (step: step.rawValue + 1, count: OnboardingStep.allCases.count),
            back: step.previous.map { previous in .init(title: "Back") { step = previous } },
            skip: canSkipAll ? .init(title: wording.skip, perform: advance) : nil,
            next: .init(title: wording.next(after: step), perform: advance)
        ) {
            content
        }
        .look(look)
        .tracksWindowVisibility()
        .windowMinimizeBehavior(.disabled)
        .onAppear { step = .welcome }
        // Closing the window skips the remaining steps for good.
        .onDisappear { record.complete() }
    }

    private var voice: Voice { look.theme.voice }
    private var wording: OnboardingWording { OnboardingWording(voice: voice) }

    private var scene: OnboardingShell.Scene {
        switch step {
        case .welcome: .greeting
        case .gathering, .menuBar: .showcase
        case .look, .permissions: .task
        case .finish: .farewell
        }
    }

    @ViewBuilder private var content: some View {
        switch step {
        case .welcome: EmptyView()
        case .gathering: wording.gathering
        case .look: LookSettings(look: look, asksAboutMotion: false)
        case .permissions: permissionList
        case .menuBar: MenuBarStep(choices: MenuBarChoices(preferences: menuBar, pages: readingPages, theme: look.theme))
        case .finish: loginChoice
        }
    }

    private var permissionList: some View {
        let wording = PermissionWording(voice: voice)
        return SetupList(permissions.all.map { permission in
            .init(
                title: wording.title(of: permission),
                symbol: permission.symbol,
                subject: permission.subject,
                note: wording.note(for: permission, state: permissions.state(of: permission))
            ) {
                permissions.control(for: permission)
            }
        })
    }

    private var loginChoice: some View {
        let wording = LoginItemWording(voice: voice)
        return SetupList([
            .init(title: wording.title, symbol: "house", subject: .cpu, note: wording.note(for: loginItem)) {
                LoginItemControl(preference: loginItem)
            },
        ])
        .frame(maxWidth: 440)
    }

    private var canSkipAll: Bool {
        step == .permissions && permissions.all.allSatisfy {
            permissions.state(of: $0) == .notAsked && !permissions.isWaiting(for: $0)
        }
    }

    private func advance() {
        if let next = step.next {
            step = next
        } else {
            openWindow(id: MainWindow.id)
            dismissWindow(id: Self.id)
        }
    }
}
