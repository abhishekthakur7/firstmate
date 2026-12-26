import FirstMateReadings
import Testing

@Suite struct TapRequestTests {
    private let music = AppIdentity.application(bundlePath: "/Applications/Music.app")
    private let speakers = SoundOutput(id: "speakers", name: "Speakers", volume: 0.5)

    private func requests(
        _ clients: [AudioClient],
        _ volume: AppVolume,
        permission: PermissionState = .granted
    ) -> [TapRequest] {
        TapRequest.requests(
            for: [SoundingApp(app: music, clients: clients)],
            volumes: [music: volume],
            output: speakers,
            permission: permission
        )
    }

    private let playing = [AudioClient(pid: 7, isPlaying: true, output: "headphones")]

    @Test func anAppAtFullVolumeIsLeftAlone() {
        #expect(requests(playing, .full).isEmpty)
        #expect(requests(playing, AppVolume(level: 1, isMuted: true)).map(\.gain) == [0])
    }

    @Test(arguments: [PermissionState.notAsked, .refused])
    func nothingIsTappedWithoutPermission(_ permission: PermissionState) {
        #expect(requests(playing, AppVolume(level: 0.5, isMuted: false), permission: permission).isEmpty)
    }

    @Test func requestsFollowTheOutputOfThePlayingProcess() {
        let clients = [AudioClient(pid: 6, isPlaying: false, output: nil)] + playing
        let request = requests(clients, AppVolume(level: 0.5, isMuted: false)).first
        #expect(request?.output == "headphones")
        #expect(request?.pids == [6, 7])
    }

    @Test func aQuietAppIsTappedOnTheDefaultOutput() {
        let quiet = [AudioClient(pid: 7, isPlaying: false, output: nil)]
        let request = requests(quiet, AppVolume(level: 1, isMuted: true)).first
        #expect(request?.output == "speakers")
        #expect(request?.isPlaying == false)
    }
}
