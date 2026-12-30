extension ByteText {
    /// "20 kilobytes". Like `amount`, it leaves out the "/s" of a rate.
    var spoken: String {
        let name = switch unit.prefix(2) {
        case "KB": "kilobyte"
        case "MB": "megabyte"
        case "GB": "gigabyte"
        default: "terabyte"
        }
        return switch number {
        case "1": "1 \(name)"
        case "<1": "less than 1 \(name)"
        default: "\(number) \(name)s"
        }
    }
}
