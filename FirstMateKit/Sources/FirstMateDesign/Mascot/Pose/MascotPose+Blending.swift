/// The change from one act's pose to another's. Most numbers are interpolated; the ones listed here are not.
nonisolated extension MascotPose {
    /// Parts that are not there in every act. One that is hidden in either pose fades where the other pose has it,
    /// rather than flying across the scene.
    private static let fadingParts = [
        "cheese", "raft", "oar", "cup", "telescope", "list", "pier", "curledBody", "mouse1", "mouse2",
        "mouse3", "tail", "armL", "armR",
    ].map { (opacity: $0 + ".o", others: namesExceptOpacity(of: $0)) }

    /// Phases with the length after which they repeat. They go forwards or backwards, whichever is shorter. The
    /// far water moves at half speed, so the sea only repeats after two waves.
    private static let phases = [
        "sea.phase": 2.0, "oar.phase": 1, "wind.phase": 1, "heat.phase": 1, "rain.phase": 1, "snore.phase": 1,
        "hoppers.phase": 1,
    ]

    private static let switches = ["head.inFront", "mouth.gritted", "mouse2.asleep", "cheeseMouse.nibbles"]

    /// Taken from the next pose at once, because interpolating from a finished one would play it backwards.
    private static let oneShots = ["splash1.progress", "splash2.progress", "pour", "sweat"]

    func blended(into next: MascotPose, share: Double) -> MascotPose {
        let share = Easing.smooth.value(at: share)
        var pose = mixed(with: next, share: share)
        func take(_ names: [String], from source: MascotPose) {
            for name in names { pose[name] = source[name] }
        }
        for (name, length) in Self.phases {
            let forwards = (next[name] - self[name]).wrapped(to: length)
            pose[name] = self[name] + (forwards > length / 2 ? forwards - length : forwards) * share
        }
        take(Self.switches, from: share < 0.5 ? self : next)
        take(Self.oneShots, from: next)
        take(["list.scroll"], from: self["list.o"] > next["list.o"] ? self : next)
        for part in Self.fadingParts {
            let isHidden = self[part.opacity] < 0.02
            if isHidden != (next[part.opacity] < 0.02) { take(part.others, from: isHidden ? next : self) }
        }
        return pose
    }
}
