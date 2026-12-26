import CoreGraphics

nonisolated extension MascotScene {
    func drawPier() {
        sketch.faded(pose["pier.o"]) {
            sketch.at(pose["pier.x"], 0) {
                sketch.fill(Self.posts, .woodShade)
                sketch.fill(Self.planks, .wood)
                sketch.fill(Self.planksShade, .woodShade)
            }
        }
    }

    func drawHullInside() {
        sketch.fill(Self.hullInside, .hullInside)
        sketch.faded(pose["peak.o"]) {
            sketch.fill(Self.peak, .hullLight)
            sketch.fill(Self.peakShade, .hull)
        }
    }

    func drawHull() {
        sketch.fill(Self.hull, Self.hullPaint)
        sketch.stroke(Self.hull, .hull, 4)
        sketch.fill(Self.fold, Self.foldPaint, opacity: 0.5)
        sketch.fill(Self.bow, .hullLight)
        sketch.fill(Self.stern, .hullShade)
        sketch.stroke(Self.rail, .hullEdge, isSmall ? 5 : 3.8)
    }

    private static let railOutline = "M-91,-45Q-44,-26 0,-26Q44,-26 91,-45"
    private static let rail = Outline(railOutline)
    private static let hull = Outline(railOutline + "L59,13Q0,20 -59,13Z")
    private static let hullPaint = Paint.fade(Paint.Gradient((0, 0xEE6B55), (1, 0xE8604C)), -60, -40, 50, 20)
    private static let bow = Outline("M-91,-45Q-62,-33.4 -37,-28.8L-59,13Z").rounded(by: 4)
    private static let stern = Outline("M91,-45Q62,-33.4 37,-28.8L59,13Z").rounded(by: 4)
    private static let fold = Outline("M-37,-28.8L0,17L37,-28.8Q18,-26 0,-26Q-18,-26 -37,-28.8Z")
    private static let foldPaint = Paint.hex(0xD9523F)
    private static let hullInside = Outline(
        "M-91,-45Q0,-55 91,-45Q44,-26 0,-26Q-44,-26 -91,-45Z"
    ).rounded(by: 4)
    private static let peak = Outline("M-40,-34Q-3,-70 0,-82Q3,-70 40,-34Z").rounded(by: 3)
    private static let peakShade = Outline("M0,-82Q3,-70 40,-34H7Z")
    private static let posts = Outline("M202,166h7v60h-7ZM222,166h7v60h-7Z")
    private static let planks = Outline(
        "M196,159H233Q236,159 236,162V167Q236,170 233,170H196Q193,170 193,167V162Q193,159 196,159Z"
    )
    private static let planksShade = Outline("M193,166H236V167Q236,170 233,170H196Q193,170 193,167Z")
}
