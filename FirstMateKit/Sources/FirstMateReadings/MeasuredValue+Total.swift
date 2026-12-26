extension MeasuredValue where Value: Summable {
    /// Measured only when every part is, and unavailable only when every part is.
    public static func total(of parts: some Collection<Self>) -> Self {
        let known = parts.compactMap(\.value)
        guard !known.isEmpty else {
            if case .unavailable(let reason) = parts.first { return .unavailable(reason) }
            return .measured(.zero)
        }
        let isMeasured = parts.allSatisfy { if case .measured = $0 { true } else { false } }
        let sum = known.reduce(.zero, +)
        return isMeasured ? .measured(sum) : .estimated(sum)
    }
}
