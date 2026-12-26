import FirstMateDesign
import Foundation

/// An amount of data, with number and unit apart so they can be set in different type.
struct ByteText {
    let number: String
    let unit: String

    var text: String { "\(number) \(unit)" }

    /// Leaves out the "/s" of a rate, for places where an arrow already says that it is one.
    var amount: String { "\(number) \(unit.prefix(2))" }

    /// "3.4M"
    var compact: String { "\(number)\(unit.prefix(1))" }

    /// Memory is counted in powers of 1,024, like the memory a Mac is sold with.
    static func memory(_ bytes: Double, decimals: Int) -> ByteText {
        ByteText(bytes, base: 1024) { $0 < gigabytes ? 0 : decimals }
    }

    static func memory(_ bytes: Double, in voice: Voice) -> ByteText {
        memory(bytes, decimals: voice == .plain ? 1 : 2)
    }

    /// Storage is counted in powers of 1,000, the way the Finder does.
    static func storage(_ bytes: Double, decimals: Int = 0) -> ByteText {
        ByteText(bytes, base: 1000) { $0 < gigabytes ? 0 : $0 == gigabytes ? decimals : 2 }
    }

    /// Transfers are watched as they grow, so they show more digits than stored data.
    static func transfer(_ bytes: Double) -> ByteText {
        ByteText(bytes, base: 1000) { scale in
            switch scale {
            case ..<megabytes: 0
            case megabytes: bytes < 99_950_000 ? 1 : 0
            default: 2
            }
        }
    }

    static func rate(_ bytesPerSecond: Double) -> ByteText {
        let amount = transfer(bytesPerSecond)
        return ByteText(number: amount.number, unit: amount.unit + "/s")
    }

    /// For lists and charts, where a unit beside every zero is only noise.
    static func rateText(_ bytesPerSecond: Double) -> String {
        bytesPerSecond == 0 ? "0" : rate(bytesPerSecond).text
    }

    /// Axis marks sit on round values, where a trailing ".0" is only noise.
    static func axisRate(_ bytesPerSecond: Double) -> String {
        guard bytesPerSecond > 0 else { return "0" }
        return ByteText(bytesPerSecond, base: 1000, trimsZeros: true) { $0 < megabytes ? 0 : 1 }.text + "/s"
    }

    private static let units = ["KB", "MB", "GB", "TB"]
    private static let megabytes = 1
    private static let gigabytes = 2

    private init(number: String, unit: String) {
        self.number = number
        self.unit = unit
    }

    private init(_ bytes: Double, base: Double, trimsZeros: Bool = false, decimals: (Int) -> Int) {
        var amount = bytes / base
        var scale = 0
        while amount >= base - 0.5, scale < Self.units.count - 1 {
            amount /= base
            scale += 1
        }
        let isTraceAmount = bytes > 0 && amount < 0.5
        let places = decimals(scale)
        self.init(
            number: isTraceAmount
                ? "<1"
                : amount.formatted(.number.precision(.fractionLength((trimsZeros ? 0 : places)...places))),
            unit: Self.units[scale]
        )
    }
}
