import Combine
import SwiftUI

/// Biscuit, the ship's cat, in a paper boat. Decorative: the words beside it always carry the message.
public struct Mascot: View {
    private struct MomentExpiry: Equatable {
        let end: Date?
        let isWindowVisible: Bool
    }

    @Environment(\.reducesMotion) private var reducesMotion
    @Environment(\.isWindowVisible) private var isWindowVisible
    @Environment(\.rehearsedMascotState) private var rehearsedState
    @Environment(\.mascotMoment) private var requestedMoment
    @State private var performance: MascotPerformance?
    @State private var currentMoment: MascotMoment?
    @State private var isSavingPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    private let givenState: MascotState
    private let size: CGFloat

    public init(_ state: MascotState, size: CGFloat) {
        givenState = state
        self.size = size
    }

    public var body: some View {
        ZStack {
            if let performance, !isStill {
                MascotPlayer(performance: performance, isPaused: !isWindowVisible)
            } else {
                MascotPicture(pose: isStill ? state.routine.stillPose : opening.pose(at: .now))
                    .id(state)
                    .transition(.opacity)
            }
        }
        .animation(isStill ? .easeInOut(duration: 0.24) : nil, value: state)
        .frame(width: size, height: size)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: isWindowVisible, initial: true) {
            if isWindowVisible { performance = performance?.resumed(at: .now) }
            perform()
        }
        .onChange(of: state) { perform() }
        .onChange(of: requestedMoment) { perform() }
        .onChange(of: currentMoment) { perform() }
        .onReceive(powerStateChanges) { _ in isSavingPower = ProcessInfo.processInfo.isLowPowerModeEnabled }
        .task(id: MomentExpiry(end: currentMoment?.end, isWindowVisible: isWindowVisible)) { await expireMoment() }
    }

    private var isStill: Bool { reducesMotion || isSavingPower }

    /// The system posts these on a thread of its own.
    private var powerStateChanges: some Publisher<Notification, Never> {
        NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange).receive(on: DispatchQueue.main)
    }

    private var opening: MascotPerformance {
        MascotPerformance(act, from: .now, holdsWhenQuiet: size > MascotClip.largestRepeatingSize)
    }

    private var state: MascotState { rehearsedState ?? givenState }

    /// Moments are about the readings on show, so there is nothing to answer while there are none.
    private var answersMoments: Bool {
        rehearsedState == nil && state != .gathering && state != .asleep
    }

    private var act: MascotAct {
        let moment = answersMoments ? nextMoment(at: .now) : nil
        return moment?.act ?? .state(state)
    }

    private func nextMoment(at date: Date) -> MascotMoment? {
        MascotMoment.next(after: currentMoment, requested: requestedMoment, at: date)
    }

    /// Does nothing while the window is hidden, so that an arrival is played once somebody can see it.
    private func perform() {
        guard isWindowVisible else { return }
        performance = performance?.changing(to: act, at: .now) ?? opening
        currentMoment = nextMoment(at: .now)
    }

    /// Clears the current moment when it is over, or on return to the window if that is later. The change calls
    /// `perform()` through the view, which has the latest state. The one captured here may be out of date.
    private func expireMoment() async {
        guard isWindowVisible, let end = currentMoment?.end else { return }
        while end > .now {
            do { try await Task.sleep(for: .seconds(end.timeIntervalSinceNow)) } catch { return }
        }
        currentMoment = nil
    }
}

extension MascotState {
    /// For places that take an image but no view, such as notifications.
    var picture: Image {
        Image(size: MascotScene.frame.size) { context in
            context.withCGContext { MascotScene.draw(routine.stillPose, size: MascotScene.frame.width, in: $0) }
        }
    }

    fileprivate var routine: MascotRoutine { MascotAct.state(self).routine }
}

private struct RehearsedMascotStateKey: EnvironmentKey {
    static let defaultValue: MascotState? = nil
}

private struct MascotMomentKey: EnvironmentKey {
    static let defaultValue: MascotMoment? = nil
}

extension EnvironmentValues {
    /// Overrides the state of every mascot, to preview how it looks.
    public var rehearsedMascotState: MascotState? {
        get { self[RehearsedMascotStateKey.self] }
        set { self[RehearsedMascotStateKey.self] = newValue }
    }

    public var mascotMoment: MascotMoment? {
        get { self[MascotMomentKey.self] }
        set { self[MascotMomentKey.self] = newValue }
    }
}
