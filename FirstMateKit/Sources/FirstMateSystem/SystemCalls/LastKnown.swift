import Foundation

/// The last answer to something that may block for any length of time, or for ever. Its lookups run outside Swift's
/// cooperative pool and never beside each other, so however long one hangs, it holds one thread.
actor LastKnown<Value: Sendable> {
    private let patience: Duration
    private var value: Value?
    private var isLookingUp = false

    init(patience: Duration) {
        self.patience = patience
    }

    /// Starts `lookUp`, unless an earlier one is still out, and waits up to `patience` for the one it started. Returns
    /// the last answer there is, which is `nil` before the first. `lookUp` is given the answer before it, so that it
    /// can reuse what is slow to find out.
    func current(_ lookUp: @escaping @Sendable (Value?) -> Value) async -> Value? {
        guard !isLookingUp else { return value }
        isLookingUp = true
        let (waiting, stopWaiting) = AsyncStream.makeStream(of: Never.self)
        DispatchQueue.global(qos: .userInitiated).async { [value] in
            let answer = lookUp(value)
            Task {
                await self.keep(answer)
                stopWaiting.finish()
            }
        }
        let outOfPatience = Task { [patience] in
            try? await Task.sleep(for: patience)
            stopWaiting.finish()
        }
        for await _ in waiting {}
        outOfPatience.cancel()
        return value
    }

    private func keep(_ answer: Value) {
        value = answer
        isLookingUp = false
    }
}
