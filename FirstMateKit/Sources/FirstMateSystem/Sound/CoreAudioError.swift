import CoreAudio

struct CoreAudioError: Error, CustomStringConvertible {
    let step: String
    let status: OSStatus

    var description: String { "\(step) failed with \(status)" }

    static func check(_ step: String, _ status: OSStatus) throws {
        guard status == noErr else { throw CoreAudioError(step: step, status: status) }
    }
}
