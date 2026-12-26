import FirstMateReadings
import Testing

@Suite struct AppVolumeTests {
    @Test func aRememberedVolumeIsNeverSilent() {
        #expect(AppVolume(remembered: 0) == AppVolume(level: 0.1, isMuted: false))
        #expect(AppVolume(remembered: 0.4) == AppVolume(level: 0.4, isMuted: false))
    }
}
