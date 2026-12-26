extension [ProcessRecord] {
    /// A process number can appear twice when it is reused while the list is being made. The later entry wins.
    var byPID: [Int32: ProcessRecord] {
        Dictionary(map { ($0.id.pid, $0) }, uniquingKeysWith: { $1 })
    }
}
