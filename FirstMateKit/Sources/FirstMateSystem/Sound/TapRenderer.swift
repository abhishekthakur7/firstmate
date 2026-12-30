import CoreAudio
import Synchronization

/// Copies the sound of a tap to the output at a chosen gain. `render` runs on Core Audio's real-time thread,
/// where taking a lock or allocating memory could make the sound stutter, so state is shared as atomics.
final class TapRenderer: Sendable {
    /// The share of the remaining distance to `target` covered per frame. A new gain takes about 10 ms.
    private static let smoothing: Float = 0.01

    private let target: Atomic<UInt32>
    private let peak = Atomic<UInt32>(0)
    private let renders = Atomic<Int>(0)
    /// Approaches `target` gradually, because a jump would be heard as a click. Only `render` uses it.
    nonisolated(unsafe) private var gain: Float

    init(gain: Double) {
        self.gain = Float(gain)
        target = Atomic(Float(gain).bitPattern)
    }

    var renderCount: Int { renders.load(ordering: .relaxed) }

    func setGain(_ gain: Double) {
        target.store(Float(gain).bitPattern, ordering: .relaxed)
    }

    /// The loudest sample played since the last call, from 0 to 1. Apps may play samples beyond that, even infinite
    /// ones.
    func takePeak() -> Double {
        min(Double(Float(bitPattern: peak.exchange(0, ordering: .relaxed))), 1)
    }

    static let callback: AudioDeviceIOProc = { _, _, input, _, output, _, client in
        guard let client else { return noErr }
        Unmanaged<TapRenderer>.fromOpaque(client)._withUnsafeGuaranteedRef { renderer in
            renderer.render(
                from: UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input)),
                to: UnsafeMutableAudioBufferListPointer(output)
            )
        }
        return noErr
    }

    private func render(
        from input: UnsafeMutableAudioBufferListPointer,
        to output: UnsafeMutableAudioBufferListPointer
    ) {
        renders.wrappingAdd(1, ordering: .relaxed)
        for buffer in output {
            if let data = buffer.mData { memset(data, 0, Int(buffer.mDataByteSize)) }
        }
        guard let tapped = input.first, let source = tapped.mData?.assumingMemoryBound(to: Float.self) else { return }
        let sourceChannels = Int(tapped.mNumberChannels)
        guard sourceChannels > 0 else { return }
        let sourceFrames = Int(tapped.mDataByteSize) / MemoryLayout<Float>.size / sourceChannels
        let target = Float(bitPattern: target.load(ordering: .relaxed))
        let start = gain
        var end = start
        var loudest: Float = 0
        for buffer in output {
            guard let destination = buffer.mData?.assumingMemoryBound(to: Float.self) else { continue }
            let channels = Int(buffer.mNumberChannels)
            guard channels > 0 else { continue }
            let frames = min(sourceFrames, Int(buffer.mDataByteSize) / MemoryLayout<Float>.size / channels)
            var gain = start
            for frame in 0..<frames {
                gain += (target - gain) * Self.smoothing
                if channels == 1 {
                    var sum: Float = 0
                    for channel in 0..<sourceChannels { sum += source[frame * sourceChannels + channel] }
                    let sample = sum / Float(sourceChannels) * gain
                    destination[frame] = sample
                    loudest = max(loudest, abs(sample))
                } else {
                    for channel in 0..<min(channels, sourceChannels) {
                        let sample = source[frame * sourceChannels + channel] * gain
                        destination[frame * channels + channel] = sample
                        loudest = max(loudest, abs(sample))
                    }
                }
            }
            end = gain
        }
        gain = end
        if loudest > Float(bitPattern: peak.load(ordering: .relaxed)) {
            peak.store(loudest.bitPattern, ordering: .relaxed)
        }
    }
}
