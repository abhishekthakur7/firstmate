import Foundation

/// An act being played since a certain date, blending out of whatever was shown before it.
nonisolated struct MascotPerformance: Sendable {
    /// Poses worth drawing. Each is shown until the date of the next, and the last until `end`.
    struct Frames {
        enum Ending {
            /// There are more to draw from `end`.
            case continues
            /// The same ones start over, for as long as the act is played.
            case repeats
            /// The last one stays, for as long as the act is played.
            case holds
        }

        let frames: [(date: Date, pose: MascotPose)]
        let end: Date
        let ending: Ending
    }

    private struct Transition {
        let previousPose: @Sendable (Date) -> MascotPose
        let duration: Double
    }

    let act: MascotAct
    /// Whether to stay in the pose in which the loop goes quiet, instead of repeating the quiet loop.
    private let holdsWhenQuiet: Bool
    private let routine: MascotRoutine
    private let startDate: Date
    /// Where in the routine the performance starts, in seconds.
    private let startTime: Double
    private let transition: Transition?

    init(_ act: MascotAct, from date: Date, holdsWhenQuiet: Bool = false) {
        self.init(
            act, from: date, startTime: act.entrance(after: nil).start, transition: nil, holdsWhenQuiet: holdsWhenQuiet
        )
    }

    private init(
        _ act: MascotAct, from date: Date, startTime: Double, transition: Transition?, holdsWhenQuiet: Bool
    ) {
        self.act = act
        self.holdsWhenQuiet = holdsWhenQuiet
        self.startTime = startTime
        self.transition = transition
        routine = act.routine
        startDate = date
    }

    /// Both acts keep moving during the blend. If this one is still blending itself, it is held still instead, which
    /// keeps transitions from nesting.
    func changing(to next: MascotAct, at date: Date) -> MascotPerformance {
        guard next != act else { return self }
        let current = pose(at: date), isBlending = isBlending(at: date)
        let (start, duration) = next.entrance(after: act)
        let transition = Transition(previousPose: { isBlending ? current : self.pose(at: $0) }, duration: duration)
        return MascotPerformance(
            next, from: date, startTime: start, transition: transition, holdsWhenQuiet: holdsWhenQuiet
        )
    }

    /// For a mascot that comes back into view: starts the loop over if it had gone quiet, without a second arrival.
    func resumed(at date: Date) -> MascotPerformance {
        guard time(at: date) >= routine.quietTime else { return self }
        return MascotPerformance(
            act, from: date, startTime: routine.settledTime, transition: nil, holdsWhenQuiet: holdsWhenQuiet
        )
    }

    func pose(at date: Date) -> MascotPose {
        let pose = routine.pose(at: time(at: date))
        guard let transition, isBlending(at: date) else { return pose }
        return transition.previousPose(date).blended(into: pose, share: elapsed(at: date) / transition.duration)
    }

    /// The next frames, leaving out those that look like the one before. Once quiet, one whole period of the loop,
    /// however long that is, or the pose that is held.
    ///
    /// - Parameters:
    ///   - span: The most seconds to look ahead.
    ///   - distance: How far something has to move to need a new frame, in units of the scene.
    func frames(from start: Date, span: Double, movingAtLeast distance: Double) -> Frames {
        let quietDate = startDate + (routine.quietTime - startTime)
        let isQuiet = start >= quietDate
        if isQuiet && holdsWhenQuiet {
            return Frames(frames: [(start, pose(at: start))], end: start + span, ending: .holds)
        }
        let end = isQuiet ? start + routine.quietPeriod : min(start + span, quietDate)
        var frames: [(date: Date, pose: MascotPose)] = [], date = start
        while date < end {
            let pose = pose(at: date)
            if !(frames.last?.pose.looksLike(pose, within: distance) ?? false) { frames.append((date, pose)) }
            date += isQuiet ? 0.1 : 1 / frameRate(at: date)
        }
        return Frames(frames: frames, end: end, ending: isQuiet ? .repeats : .continues)
    }

    private func frameRate(at date: Date) -> Double {
        isBlending(at: date) || !routine.hasArrived(at: time(at: date)) ? 60 : 30
    }

    private func isBlending(at date: Date) -> Bool { elapsed(at: date) < transition?.duration ?? 0 }
    private func time(at date: Date) -> Double {
        min(startTime + elapsed(at: date), holdsWhenQuiet ? routine.quietTime : .infinity)
    }
    private func elapsed(at date: Date) -> Double { max(date.timeIntervalSince(startDate), 0) }
}

nonisolated extension MascotPerformance: Equatable {
    static func == (one: MascotPerformance, other: MascotPerformance) -> Bool {
        one.act == other.act && one.startDate == other.startDate
    }
}
