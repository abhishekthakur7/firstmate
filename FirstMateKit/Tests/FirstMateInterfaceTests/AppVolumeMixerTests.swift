import FirstMateReadings
import Foundation
import Observation
import Testing
@testable import FirstMateInterface

struct AppVolumeMixerTests {
    private static let music = AppIdentity.application(bundlePath: "/Applications/Music.app")
    private static let chess = AppIdentity.application(bundlePath: "/Applications/Chess.app")

    @Test func resetCanBeUndoneUntilNextChange() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let mixer = AppVolumeMixer(control: FakeSound(), permissions: PermissionCenter(gates: []), defaults: defaults)
        mixer.setLevel(0.4, of: Self.music)
        mixer.setMuted(true, of: Self.chess)
        let adjusted = mixer.volumes

        mixer.resetAll()
        #expect(mixer.volumes.isEmpty)
        mixer.undoReset()
        #expect(mixer.volumes == adjusted)
        #expect(!mixer.canUndoReset)

        mixer.resetAll()
        mixer.setLevel(0.7, of: Self.chess)
        #expect(!mixer.canUndoReset)
    }

    @Test func quietAppStaysListedWhileItsResetCanBeUndone() async throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let sound = FakeSound()
        let mixer = AppVolumeMixer(control: sound, permissions: PermissionCenter(gates: []), defaults: defaults)
        mixer.setLevel(0.4, of: Self.music)
        mixer.resetAll()

        var state = SoundState()
        state.apps = [SoundingApp(app: Self.music, clients: []), SoundingApp(app: Self.chess, clients: [])]
        state.output = SoundOutput(id: "speakers", name: "Speakers", volume: 1)
        sound.report.yield(state)
        for await output in Observations({ mixer.output }) where output != nil { break }

        #expect(mixer.apps.map(\.app) == [Self.music])
    }
}

private struct FakeSound: SoundControl {
    let states: AsyncStream<SoundState>
    let report: AsyncStream<SoundState>.Continuation

    init() { (states, report) = AsyncStream.makeStream() }

    func permissionChanged() async {}
    func setVolumes(_ volumes: [AppIdentity: AppVolume]) async {}
    func setWatched(_ isWatched: Bool) async {}
    func retry() async {}
    func close() async {}
}
