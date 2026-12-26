import AudioToolbox
import FirstMateReadings

final class AudioSystemObserver {
    /// Core Audio reuses the IDs of removed objects, so an object alone does not identify a process.
    private struct ObservedProcess: Hashable {
        let object: AudioObjectID
        let pid: Int32
    }

    private let queue = DispatchQueue(label: "dev.firstmate.audio-system-observer")
    private let onChange: @Sendable () -> Void
    private var observed: Set<ObservedProcess> = []

    init(onChange: @escaping @Sendable () -> Void) {
        self.onChange = onChange
        listen(to: .system, kAudioHardwarePropertyProcessObjectList)
        listen(to: .system, kAudioHardwarePropertyDefaultOutputDevice)
    }

    func clients() -> [AudioClient] {
        var current: Set<ObservedProcess> = []
        let clients = AudioObjectID.system.objects(kAudioHardwarePropertyProcessObjectList).compactMap { process in
            guard let pid: Int32 = process.number(kAudioProcessPropertyPID) else { return nil as AudioClient? }
            let client = ObservedProcess(object: process, pid: pid)
            current.insert(client)
            if !observed.contains(client) {
                // macOS never reports a change of `kAudioProcessPropertyIsRunningOutput`, but these two change
                // along with it.
                listen(to: process, kAudioProcessPropertyIsRunning)
                listen(to: process, kAudioProcessPropertyDevices, kAudioObjectPropertyScopeOutput)
            }
            let isPlaying: UInt32? = process.number(kAudioProcessPropertyIsRunningOutput)
            let output = isPlaying == 1
                ? process.objects(kAudioProcessPropertyDevices, kAudioObjectPropertyScopeOutput).first
                : nil
            return AudioClient(pid: pid, isPlaying: isPlaying == 1, output: output?.text(kAudioDevicePropertyDeviceUID))
        }
        observed = current
        return clients
    }

    func defaultOutput() -> SoundOutput? {
        guard
            let device: AudioObjectID = AudioObjectID.system.number(kAudioHardwarePropertyDefaultOutputDevice),
            let id = device.text(kAudioDevicePropertyDeviceUID),
            let name = device.text(kAudioObjectPropertyName)
        else { return nil }
        let isMuted: UInt32? = device.number(kAudioDevicePropertyMute, kAudioObjectPropertyScopeOutput)
        let volume: Float32? = device.number(
            kAudioHardwareServiceDeviceProperty_VirtualMainVolume, kAudioObjectPropertyScopeOutput
        )
        return SoundOutput(id: id, name: name, volume: isMuted == 1 ? 0 : volume.map(Double.init))
    }

    private func listen(
        to object: AudioObjectID,
        _ selector: AudioObjectPropertySelector,
        _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) {
        var address = AudioObjectID.address(selector, scope)
        AudioObjectAddPropertyListenerBlock(object, &address, queue) { [onChange] _, _ in onChange() }
    }
}
