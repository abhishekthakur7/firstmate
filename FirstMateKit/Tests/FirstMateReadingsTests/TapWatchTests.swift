import FirstMateReadings
import Testing

struct TapWatchTests {
    private let start = SuspendingClock().now

    private func verdict(
        of watch: inout TapWatch, at milliseconds: Int, isPlaying: Bool, isRunning: Bool
    ) -> TapWatch.Verdict {
        watch.check(isPlaying: isPlaying, isRunning: isRunning, now: start + .milliseconds(milliseconds))
    }

    // Checks of an idle app are about 1100 ms apart, longer than the stall timeout.
    @Test func stallTimeoutStartsAtFirstSilentCheckOfPlayingApp() {
        var watch = TapWatch(isPlaying: false, now: start)
        #expect(verdict(of: &watch, at: 1100, isPlaying: false, isRunning: false) == .healthy)
        #expect(verdict(of: &watch, at: 2200, isPlaying: true, isRunning: false) == .healthy)
        #expect(verdict(of: &watch, at: 3300, isPlaying: true, isRunning: true) == .healthy)
        #expect(verdict(of: &watch, at: 4400, isPlaying: true, isRunning: false) == .healthy)
        #expect(verdict(of: &watch, at: 5500, isPlaying: true, isRunning: false) == .stalled)
    }

    @Test func tapMadeForPlayingAppStallsAfterOneTimeout() {
        var watch = TapWatch(isPlaying: true, now: start)
        #expect(verdict(of: &watch, at: 900, isPlaying: true, isRunning: false) == .healthy)
        #expect(verdict(of: &watch, at: 1100, isPlaying: true, isRunning: false) == .stalled)
    }

    @Test func idleTapReturnsToStandbyOncePerIdleTimeout() {
        var watch = TapWatch(isPlaying: true, now: start)
        #expect(verdict(of: &watch, at: 1000, isPlaying: true, isRunning: true) == .healthy)
        // A pause between two songs.
        #expect(verdict(of: &watch, at: 6000, isPlaying: false, isRunning: true) == .healthy)
        #expect(verdict(of: &watch, at: 6100, isPlaying: false, isRunning: true) == .idle)
        #expect(verdict(of: &watch, at: 11100, isPlaying: false, isRunning: true) == .healthy)
        #expect(verdict(of: &watch, at: 11200, isPlaying: false, isRunning: true) == .idle)
    }
}
