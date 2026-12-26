import Foundation

extension Double {
    /// Degrees Celsius, written in the unit this Mac's region uses: "71°".
    var temperatureText: String {
        let local = Measurement(value: self, unit: UnitTemperature.celsius)
            .converted(to: UnitTemperature(forLocale: .current))
        return local.value.formatted(.number.precision(.fractionLength(0))) + "°"
    }
}
