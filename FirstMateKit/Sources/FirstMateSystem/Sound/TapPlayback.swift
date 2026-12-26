import CoreAudio
import Foundation

/// Plays a tap to one output, starting when the tapped app makes a sound. While this plays, macOS mutes the
/// app's own sound.
final class TapPlayback {
    private enum Failure: Error {
        case outputIsGone, outputHasMicrophone, outputDoesNotPlay
    }

    /// About 5 ms. Smaller buffers shorten the delay but wake the processor more often.
    private static let framesPerBuffer: UInt32 = 256

    let renderer: TapRenderer
    private var device = AudioObjectID(kAudioObjectUnknown)
    private var callback: AudioDeviceIOProcID?

    init(of tap: UUID, to output: String, gain: Double) throws {
        renderer = TapRenderer(gain: gain)
        do {
            try start(tap, to: output)
        } catch {
            close()
            throw error
        }
    }

    private func start(_ tap: UUID, to output: String) throws {
        guard let speakers = AudioObjectID.device(output) else { throw Failure.outputIsGone }
        // Playing to a device that has a microphone opens the microphone as well. macOS then asks for access
        // to it, and everything that uses the device hangs until the user answers.
        guard speakers.objects(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput).isEmpty else {
            throw Failure.outputHasMicrophone
        }
        // Core Audio does not play to an aggregate device inside another one, so an output that is an
        // aggregate has its own composition reused here.
        var description = speakers.aggregateComposition ?? [
            kAudioAggregateDeviceMainSubDeviceKey: output,
            kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: output]],
        ]
        description[kAudioAggregateDeviceNameKey] = "First Mate"
        description[kAudioAggregateDeviceUIDKey] = "dev.firstmate.sound.\(UUID().uuidString)"
        description[kAudioAggregateDeviceIsPrivateKey] = true
        // Starts with the first sound. Running all the time would keep the Mac from going to sleep.
        description[kAudioAggregateDeviceTapAutoStartKey] = true
        description[kAudioAggregateDeviceTapListKey] = [[kAudioSubTapUIDKey: tap.uuidString]]
        try CoreAudioError.check(
            "Creating the device", AudioHardwareCreateAggregateDevice(description as CFDictionary, &device)
        )
        // Starting without an output stream would mute the app and play its sound nowhere.
        guard !device.objects(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeOutput).isEmpty else {
            throw Failure.outputDoesNotPlay
        }
        var address = AudioObjectID.address(kAudioDevicePropertyBufferFrameSize)
        var frames = Self.framesPerBuffer
        // The result is ignored because an output may refuse this size, and any size works.
        AudioObjectSetPropertyData(device, &address, 0, nil, UInt32(MemoryLayout<UInt32>.size), &frames)
        try CoreAudioError.check("Adding the callback", AudioDeviceCreateIOProcID(
            device, TapRenderer.callback, Unmanaged.passUnretained(renderer).toOpaque(), &callback
        ))
        try CoreAudioError.check("Starting", AudioDeviceStart(device, callback))
    }

    /// Stops reading until the app makes a sound again.
    func returnToStandby() throws {
        try CoreAudioError.check("Stopping", AudioDeviceStop(device, callback))
        try CoreAudioError.check("Starting", AudioDeviceStart(device, callback))
    }

    func close() {
        if let callback {
            AudioDeviceStop(device, callback)
            AudioDeviceDestroyIOProcID(device, callback)
            self.callback = nil
        }
        if device != kAudioObjectUnknown {
            AudioHardwareDestroyAggregateDevice(device)
            device = AudioObjectID(kAudioObjectUnknown)
        }
    }
}
