extension [ReadingSample] {
    /// The samples verdicts are based on. Half a minute is long enough that a short burst does not change them.
    func latestHalfMinute() -> [ReadingSample] {
        guard let latest = last?.date else { return [] }
        let start = latest.addingTimeInterval(-30)
        return Array(self[(lastIndex { $0.date <= start }.map { $0 + 1 } ?? startIndex)...])
    }
}
