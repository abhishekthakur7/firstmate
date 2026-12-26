/// Asks for one app's sound to be tapped and played at another volume. An app is tapped before it plays
/// anything, or a muted app would be heard for a moment each time it starts.
public struct TapRequest: Hashable, Codable, Sendable {
    public let app: AppIdentity
    public let pids: [Int32]
    public let isPlaying: Bool
    public let output: String
    public let gain: Double

    /// Apps at full volume get no request, because tapping them would only add delay and risk. No app gets one
    /// without permission, because macOS would still mute the tapped app but deliver only silence.
    public static func requests(
        for apps: [SoundingApp],
        volumes: [AppIdentity: AppVolume],
        output: SoundOutput?,
        permission: PermissionState
    ) -> [TapRequest] {
        guard permission == .granted else { return [] }
        return apps.compactMap { app in
            guard let volume = volumes[app.app], volume != .full, let output = app.output ?? output?.id
            else { return nil }
            return TapRequest(
                app: app.app,
                pids: app.clients.map(\.pid),
                isPlaying: app.isPlaying,
                output: output,
                gain: volume.gain
            )
        }
    }
}
