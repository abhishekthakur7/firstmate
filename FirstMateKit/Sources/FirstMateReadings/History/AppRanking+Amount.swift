extension AppRanking.Entry {
    /// What the app's average rate adds up to over the samples it was ranked from.
    ///
    /// No sample says how much time it covers. The Mac's own series do: what it moved in all, divided by its average
    /// rate, is the time the readings cover. That is exact only for readings taken at an even pace, so the amount is
    /// an estimate. It is `nil` when the Mac moved nothing or the series are missing, because the time is then unknown.
    ///
    /// - Parameters:
    ///   - rates: The Mac's series of amounts per second that together make up the ranked figure.
    ///   - amounts: The matching series of amounts since the previous reading.
    public func estimatedAmount(rates: [SeriesSummary], amounts: [SeriesSummary]) -> Double? {
        let rate = rates.reduce(0) { $0 + $1.average }
        let amount = amounts.reduce(0) { $0 + $1.sum }
        guard rate > 0, amount > 0 else { return nil }
        return average * (amount / rate)
    }
}
