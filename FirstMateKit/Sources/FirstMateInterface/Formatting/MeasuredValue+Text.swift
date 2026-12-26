import FirstMateReadings

extension MeasuredValue {
    /// A dash stands for a figure macOS does not give, and a tilde marks an estimate.
    func text(_ format: (Value) -> String) -> String {
        let missing = "–"
        switch self {
        case .measured(let value): return format(value)
        case .estimated(let value):
            let text = format(value)
            return text == missing ? missing : "~" + text
        case .unavailable: return missing
        }
    }
}
