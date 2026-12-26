import CoreAudio
import FirstMateReadings
import Foundation

/// Takes over the sound of one app and plays it at another volume.
///
/// Two properties of the tap make sure the app cannot be left silent. macOS removes a private tap when the
/// process that made it ends for any reason, while a public one would remain. With `mutedWhenTapped`, the
/// app is muted only while something reads the tap.
final class AppTap {
    let output: String
    private let description: CATapDescription
    private var tap = AudioObjectID(kAudioObjectUnknown)
    private var playback: TapPlayback?
    private var pids: [Int32]
    private var lastRenderCount = 0

    init(_ request: TapRequest) throws {
        output = request.output
        pids = request.pids
        let processes = request.pids.compactMap(AudioObjectID.process)
        try CoreAudioError.check("Finding the app", processes.isEmpty ? kAudioHardwareBadObjectError : noErr)
        description = CATapDescription(stereoMixdownOfProcesses: processes)
        description.name = "First Mate"
        description.isPrivate = true
        description.muteBehavior = .mutedWhenTapped
        try CoreAudioError.check("Creating the tap", AudioHardwareCreateProcessTap(description, &tap))
        do {
            playback = try TapPlayback(of: description.uuid, to: request.output, gain: request.gain)
        } catch {
            close()
            throw error
        }
    }

    /// The request must be for the same output. A tap moved to another output delivers only silence.
    func update(to request: TapRequest) throws {
        if request.pids != pids {
            description.processes = request.pids.compactMap(AudioObjectID.process)
            var address = AudioObjectID.address(kAudioTapPropertyDescription)
            var changed = Unmanaged.passUnretained(description)
            try CoreAudioError.check("Changing the processes", AudioObjectSetPropertyData(
                tap, &address, 0, nil, UInt32(MemoryLayout.size(ofValue: changed)), &changed
            ))
            pids = request.pids
        }
        playback?.renderer.setGain(request.gain)
    }

    func takePeak() -> Double {
        playback?.renderer.takePeak() ?? 0
    }

    func hasRenderedSinceLastCheck() -> Bool {
        let count = playback?.renderer.renderCount ?? 0
        defer { lastRenderCount = count }
        return count != lastRenderCount
    }

    func returnToStandby() throws {
        try playback?.returnToStandby()
    }

    func close() {
        playback?.close()
        playback = nil
        if tap != kAudioObjectUnknown {
            AudioHardwareDestroyProcessTap(tap)
            tap = AudioObjectID(kAudioObjectUnknown)
        }
    }
}
