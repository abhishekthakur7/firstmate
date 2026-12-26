/// The four-character name of one value in the System Management Controller.
struct SMCKey: Hashable, ExpressibleByStringLiteral {
    static let systemPower: SMCKey = "PSTR"
    static let batteryTemperature: SMCKey = "TB0T"

    let code: UInt32

    init(code: UInt32) {
        self.code = code
    }

    init(stringLiteral name: StaticString) {
        precondition(name.utf8CodeUnitCount == 4)
        code = name.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } }
    }

    var name: String {
        String(decoding: withUnsafeBytes(of: code.bigEndian, Array.init), as: UTF8.self)
    }
}
