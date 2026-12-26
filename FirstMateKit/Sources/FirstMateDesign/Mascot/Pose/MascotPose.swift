/// Every number that decides how the scene is drawn at one moment, named `part.property`. The same names are used
/// by the keyframes of a routine and by the drawing.
///
/// `.x` and `.y` move a part, `.r` turns it in degrees, `.s` scales it, and `.o` is its opacity. A `.phase` counts
/// rounds of something that repeats, and a `.progress` goes from 0 to 1 once.
nonisolated struct MascotPose: Sendable {
    /// Biscuit sitting in a level boat, with both paws on the rail and a mouse on either side.
    private static let base: KeyValuePairs = [
        "sky.busy": 0, "sky.storm": 0, "sky.hot": 0, "sky.fog": 0, "sky.night": 0,
        "disc.s": 1, "rays.r": 0, "rays.o": 0, "moon": 0, "stars": 1, "rainbow": 0,
        "cloud.x": 0, "cloud.o": 0, "fog": 0, "fog.x": 0, "rain": 0, "rain.phase": 0,
        "wind": 0, "wind.phase": 0, "heat": 0, "heat.phase": 0,

        "sea.y": 0, "sea.amplitude": 1, "sea.speed": 7, "sea.phase": 0,
        "splash1.progress": 0, "splash1.x": 40, "splash2.progress": 0, "splash2.x": 180,
        "boat.x": 0, "boat.y": 0, "boat.r": 0, "boat.s": 1, "boat.o": 1, "peak.o": 1, "pier.x": 60, "pier.o": 0,

        "cat.x": 0, "cat.y": 0, "cat.r": 0, "cat.sx": 1, "cat.sy": 1, "body.o": 1,
        "curledBody.y": 60, "curledBody.sy": 1, "curledBody.o": 0, "scarf.front": 0, "scarf.back": 0,
        "armL.x": -24, "armL.y": -25, "armL.bow": -6, "armL.o": 1,
        "armR.x": 24, "armR.y": -25, "armR.bow": 6, "armR.o": 1,
        "tail.x": 30, "tail.lean": 30, "tail.curl": 46, "tail.length": 1, "tail.width": 13, "tail.o": 1,
        "wrappedTail.o": 0,

        "head.x": 0, "head.y": 0, "head.r": 0, "head.sx": 1, "head.sy": 1, "head.inFront": 0, "turn": 0, "nod": 0,
        "earL.r": 0, "earR.r": 0, "ear.s": 1, "whiskers": 0, "blush": 0.55, "sweat": 0, "snore": 0, "snore.phase": 0,
        "eye.s": 1, "eye.happy": 0, "eye.shut": 0, "lid.L": 1, "lid.R": 1, "lid.slant": 0,
        "look.x": 0, "look.y": 0, "pupil": 1, "brow.o": 0, "brow.slant": 0, "brow.y": 0,
        "mouth.curve": 1, "mouth.open": 0, "mouth.height": 1, "mouth.width": 1, "mouth.gritted": 0, "tongue": 0,

        "mouse1.x": -62, "mouse1.y": -27, "mouse1.r": 0, "mouse1.s": 1, "mouse1.o": 1, "mouse1.arm": 20,
        "mouse2.x": 62, "mouse2.y": -27, "mouse2.r": 0, "mouse2.s": 1, "mouse2.o": 1, "mouse2.arm": 20,
        "mouse2.asleep": 0, "mouse2.sunglasses": 0, "parasol.s": 0,
        "mouse3.x": -44, "mouse3.y": 10, "mouse3.r": 0, "mouse3.s": 1, "mouse3.o": 0, "mouse3.arm": 20,
        "hoppers.phase": 0, "hoppers.o": 0,

        "cheese.x": 0, "cheese.y": 0, "cheese.r": 0, "cheese.sx": 1, "cheese.sy": 1, "cheese.o": 0,
        "cheeseMouse.arm": 20, "cheeseMouse.nibbles": 0,
        "raft.x": 0, "raft.y": 0, "raft.r": 0, "raft.s": 1, "raft.o": 0, "raft.arm": 20,

        "oar.o": 0, "oar.phase": 0, "oar.amplitude": 1, "oar.y": 0, "grip": 0,
        "cup.o": 0, "cup.r": 0, "pour": 0,
        "telescope.x": 1, "telescope.r": 0, "telescope.o": 0, "glint": 0,
        "list.s": 1, "list.scroll": 0, "list.o": 0, "pencil": 0, "tick": 0,
    ]
    private static let indices = Dictionary(
        uniqueKeysWithValues: base.enumerated().map { ($0.element.key, $0.offset) }
    )

    private var values = Self.base.map(\.value)

    /// Traps on an unknown name, which can only be a misspelling in a routine or in the drawing.
    subscript(name: String) -> Double {
        get { values[Self.indices[name]!] }
        set { values[Self.indices[name]!] = newValue }
    }

    static var names: [String] { base.map(\.key) }

    static func namesExceptOpacity(of part: String) -> [String] {
        names.filter { $0.hasPrefix(part + ".") && $0 != part + ".o" }
    }

    /// Turns a change in a number into a distance in units of the scene, roughly. Positions and angles count as
    /// they are. Opacities, scales and phases change by small numbers with a large effect.
    private static let sceneUnits = base.map { name, _ in
        let anglesWithoutSuffix = ["tail.lean", "tail.curl", "whiskers", "scarf.front", "scarf.back"]
        let isPositionOrAngle = [".x", ".y", ".r", ".arm"].contains { name.hasSuffix($0) }
            || anglesWithoutSuffix.contains(name)
        return isPositionOrAngle ? 1.0 : 50
    }

    /// Whether no part has moved by `distance` or more, in units of the scene.
    func looksLike(_ other: MascotPose, within distance: Double) -> Bool {
        values.indices.allSatisfy { abs(values[$0] - other.values[$0]) * Self.sceneUnits[$0] < distance }
    }

    func mixed(with other: MascotPose, share: Double) -> MascotPose {
        var mix = self
        for index in values.indices { mix.values[index] += (other.values[index] - values[index]) * share }
        return mix
    }
}

nonisolated extension MascotPose {
    mutating func breathe(_ weight: Double, at time: Double, every period: Double, depth: Double = 1) {
        let breath = time.swing(every: period)
        self["cat.sy"] += weight * 0.012 * depth * breath
        self["head.y"] -= weight * 0.5 * depth * breath
        self["whiskers"] -= weight * 1.2 * breath
    }

    mutating func bob(_ weight: Double, at time: Double, every period: Double, rise: Double, tilt: Double) {
        self["boat.y"] += weight * rise * time.swing(every: period)
        self["boat.r"] += weight * tilt * time.swing(every: period * 2, phase: 0.6)
    }

    mutating func blink(_ share: Double) {
        self["lid.L"] *= 1 - share
        self["lid.R"] *= 1 - share
    }
}
