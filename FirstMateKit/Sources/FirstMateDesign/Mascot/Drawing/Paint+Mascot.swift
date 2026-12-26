/// The mascot's colours, the same in light and dark. Light comes from the upper left, so most things have a base
/// colour, a `Shade` for the side away from it, and sometimes a `Light` for the edge towards it.
nonisolated extension Paint {
    static let white = hex(0xFFFFFF)
    static let cream = hex(0xFCEAD0), creamLight = hex(0xFFF8EC), creamShade = hex(0xEFCFA6), creamLine = hex(0xD9AC7E)
    static let toast = hex(0xCB9A74), cocoa = hex(0x7B4B3C), cocoaShade = hex(0x5A3429), ink = hex(0x33201E)
    static let eyeWhite = hex(0xFFFDF6), pink = hex(0xEE9C8C), mouth = hex(0x5B2327), tongue = hex(0xEE7F72)
    static let hull = hex(0xE8604C), hullLight = hex(0xF58A72), hullShade = hex(0xC94733), hullInside = hex(0x9A3424)
    static let hullEdge = hex(0xFFD8C6), seaBehind = hex(0x79C3D3), foam = hex(0xEEFAF9), drop = hex(0x8CD0E4)
    static let navy = hex(0x2A4468), navyLight = hex(0x3C608C)
    static let cheese = hex(0xFFD258), cheeseLight = hex(0xFFE695), cheeseShade = hex(0xF2B136)
    static let cheeseHole = hex(0xD98F22)
    static let teal = hex(0x2F9A8E), tealShade = hex(0x21776E), plum = hex(0x9564B4), plumShade = hex(0x734A90)
    static let mouse = hex(0xB3A7B0), mouseLight = hex(0xDDD3D6), mouseShade = hex(0x8D808B), mousePink = hex(0xF2B0AA)
    static let paper = hex(0xFFFBF2), paperShade = hex(0xE8DCC6), wood = hex(0xC48A54), woodShade = hex(0x8F5E38)
    static let brass = hex(0xE8B44A), brassShade = hex(0xB57E22), moonlight = hex(0xFFE7A6)
    static let slate = hex(0x5F7088), slateLight = hex(0x7C8DA5)
}
