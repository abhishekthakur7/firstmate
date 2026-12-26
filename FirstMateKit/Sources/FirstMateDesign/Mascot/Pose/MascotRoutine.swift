/// What the mascot does in one act: an arrival that ends in the settled pose, then a loop of small movements on top
/// of that pose. After a while the loop goes quiet and only breathing, blinking and bobbing are left.
nonisolated struct MascotRoutine: Sendable {
    /// Adds the loop to a pose.
    ///
    /// - `time`: Seconds since the arrival ended, negative before that.
    /// - `weight`: Goes from 0 to 1 as the loop sets in.
    /// - `liveliness`: Goes from 1 to 0 as the loop goes quiet.
    /// - `playTime`: The same as `time` until the loop goes quiet, then slows to a stop. Phases that follow it come
    ///   to rest gently.
    typealias Loop = @Sendable (
        _ pose: inout MascotPose, _ time: Double, _ weight: Double, _ liveliness: Double, _ playTime: Double
    ) -> Void

    private static let quieteningDuration = 4.0

    let arrivalDuration: Double
    /// The moment that shows the state best in a still picture.
    private let stillTime: Double
    private let livelyDuration: Double
    /// Seconds after which the pose repeats exactly once the loop is quiet.
    let quietPeriod: Double
    private let keyframes: [String: Keyframes]
    private let seaSpeed: Keyframes
    private let loop: Loop

    /// - Parameter previous: The routine this one continues. Numbers without keyframes here keep its last values.
    init(
        arrivalDuration: Double, stillTime: Double? = nil, livelyDuration: Double = 20, quietPeriod: Double,
        after previous: MascotRoutine? = nil, keyframes: [String: String], loop: @escaping Loop
    ) {
        self.arrivalDuration = arrivalDuration
        self.stillTime = stillTime ?? arrivalDuration
        self.livelyDuration = livelyDuration
        self.quietPeriod = quietPeriod
        self.keyframes = (previous?.keyframes.mapValues(\.heldAtEnd) ?? [:])
            .merging(keyframes.mapValues { Keyframes($0) }) { $1 }
        seaSpeed = self.keyframes["sea.speed"] ?? Keyframes("0:\(MascotPose()["sea.speed"])")
        self.loop = loop
    }

    var stillPose: MascotPose { pose(at: stillTime) }

    /// Where to start when the arrival is skipped. The loop has fully set in by then.
    var settledTime: Double { arrivalDuration + 1 }

    func hasArrived(at time: Double) -> Bool { time >= arrivalDuration }

    var quietTime: Double { arrivalDuration + livelyDuration + Self.quieteningDuration }

    /// - Parameter time: Seconds since the start of the arrival.
    func pose(at time: Double) -> MascotPose {
        var pose = MascotPose()
        for (name, track) in keyframes { pose[name] = track.value(at: time) }
        if time < arrivalDuration + 0.3 { followThrough(&pose, at: time) }
        let settled = time - arrivalDuration, playTime = playTime(at: settled)
        let sailed = seaSpeed.distance(at: min(time, arrivalDuration)) + max(playTime, 0) * pose["sea.speed"]
        pose["sea.phase"] = sailed / MascotScene.waveLength
        loop(
            &pose, settled, time.rise(from: arrivalDuration - 0.5, to: arrivalDuration + 0.5),
            1 - settled.rise(from: livelyDuration, to: livelyDuration + Self.quieteningDuration), playTime
        )
        return pose
    }

    private func playTime(at settled: Double) -> Double {
        guard settled > livelyDuration else { return settled }
        let share = min((settled - livelyDuration) / Self.quieteningDuration, 1)
        let slowing = share - share * share * share + share * share * share * share / 2
        return livelyDuration + Self.quieteningDuration * slowing
    }

    /// Makes the ears, whiskers, scarf and tail trail behind the body, by comparing where it is now with where it was
    /// a moment ago.
    private func followThrough(_ pose: inout MascotPose, at time: Double) {
        let now = bodyOffset(at: time), before = bodyOffset(at: time - 0.1), earlier = bodyOffset(at: time - 0.18)
        let down = now.down - before.down, side = now.side - before.side
        let slowDown = now.down - earlier.down, slowSide = now.side - earlier.side
        pose["earL.r"] += (down * 0.7).clamped(to: -16...12)
        pose["earR.r"] -= (down * 0.7).clamped(to: -16...12)
        pose["whiskers"] -= (down * 0.8).clamped(to: -16...16)
        pose["scarf.front"] += (side * 1.3).clamped(to: -34...34) + (down * 1.1).clamped(to: 0...30)
        pose["scarf.back"] += (slowSide * 1.1).clamped(to: -40...40) - (slowDown * 0.9).clamped(to: 0...34)
        pose["tail.curl"] -= (slowSide * 0.7).clamped(to: -22...22) - (slowDown * 0.4).clamped(to: -14...14)
    }

    /// How far the body has moved, with every movement that carries it weighed in.
    private func bodyOffset(at time: Double) -> (down: Double, side: Double) {
        func value(_ name: String) -> Double { keyframes[name]?.value(at: time) ?? 0 }
        return (
            value("cat.y") + value("head.y") * 0.8,
            value("cat.x") + value("head.x") * 0.6 + value("cat.r") * 0.8 + value("boat.x") * 0.5
        )
    }
}
