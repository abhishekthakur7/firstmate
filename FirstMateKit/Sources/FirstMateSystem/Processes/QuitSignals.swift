import Darwin
import Dispatch
import Foundation

/// Turns signals that ask First Mate to end into an ordinary quit. By default they would end it at once, with
/// no chance to resume the processes it has paused.
public final class QuitSignals {
    private let sources: [any DispatchSourceSignal]

    public init(quit: @escaping @MainActor @Sendable () -> Void) {
        sources = [SIGTERM, SIGINT, SIGHUP].map { number in
            signal(number, SIG_IGN)
            let source = DispatchSource.makeSignalSource(signal: number, queue: .main)
            // Quitting waits for work on the main queue, which this handler would block until it returns.
            // The common modes include that of an open alert, which would otherwise hold up quitting.
            source.setEventHandler {
                RunLoop.main.perform(inModes: [.common]) { MainActor.assumeIsolated { quit() } }
            }
            source.activate()
            return source
        }
    }
}
