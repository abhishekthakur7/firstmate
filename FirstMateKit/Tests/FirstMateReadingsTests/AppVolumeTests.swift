import FirstMateReadings
import Testing

struct AppVolumeTests {
    @Test(arguments: [(0, 0.1), (0.4, 0.4)])
    func rememberedVolumeIsNeverSilent(remembered: Double, expected: Double) {
        #expect(AppVolume(remembered: remembered) == AppVolume(level: expected, isMuted: false))
    }
}
