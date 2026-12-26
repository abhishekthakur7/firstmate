import FirstMateReadings

extension HistoryRetention {
    var name: String { rawValue == 1 ? "1 day" : "\(rawValue) days" }
}
