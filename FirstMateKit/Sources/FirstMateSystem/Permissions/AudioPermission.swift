import FirstMateReadings
import Foundation

/// The "System Audio Recording" permission.
///
/// macOS has no public call that reads it, and Core Audio reports no error when it is missing, so this uses
/// private calls. If a later macOS drops them the permission counts as refused, and no app is tapped.
public struct AudioPermission: PermissionGate {
    private typealias Preflight = @convention(c) (CFString, CFDictionary?) -> Int
    private typealias Answer = @Sendable @convention(block) (Bool) -> Void
    private typealias Request = @convention(c) (CFString, CFDictionary?, @escaping Answer) -> Void

    private static let service = "kTCCServiceAudioCapture"

    public let permission = Permission.audio
    public let settingsPane = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AudioCapture"
    )!

    public init() {}

    /// Asks through a new process, because macOS repeats its first answer for as long as a process runs.
    public func state() async -> PermissionState {
        let process = Process()
        process.executableURL = SoundProcess.executable
        process.arguments = [SoundProcess.Mode.permission.rawValue]
        return await withCheckedContinuation { continuation in
            process.terminationHandler = {
                continuation.resume(returning: PermissionState(exitStatus: $0.terminationStatus))
            }
            do { try process.run() } catch {
                process.terminationHandler = nil
                continuation.resume(returning: .refused)
            }
        }
    }

    /// `TCCAccessRequest` may block its thread until the user has answered.
    @concurrent public func request() async -> PermissionState {
        if await state() == .notAsked, let request: Request = Self.tccFunction("TCCAccessRequest") {
            await withCheckedContinuation { continuation in
                request(Self.service as CFString, nil) { _ in continuation.resume() }
            }
        }
        return await state()
    }

    /// Does not change while the process runs, even when the user changes the permission.
    static var stateInThisProcess: PermissionState {
        guard let preflight: Preflight = tccFunction("TCCAccessPreflight") else { return .refused }
        return switch preflight(service as CFString, nil) {
        case 0: .granted
        case 2: .notAsked
        default: .refused
        }
    }

    private static func tccFunction<Function>(_ name: String) -> Function? {
        PrivateFunction.named(name, inLibraryAt: "/System/Library/PrivateFrameworks/TCC.framework/TCC")
    }
}
