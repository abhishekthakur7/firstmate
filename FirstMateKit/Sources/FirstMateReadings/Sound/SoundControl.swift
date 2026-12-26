public protocol SoundControl: Sendable {
    var states: AsyncStream<SoundState> { get }

    /// Call when the audio permission may have changed. Changing a volume requires it.
    func permissionChanged() async
    /// Replaces all volumes. Apps that are not listed play unchanged.
    func setVolumes(_ volumes: [AppIdentity: AppVolume]) async
    /// Set while the user is looking at the sound levels, which then update more often.
    func setWatched(_ isWatched: Bool) async
    /// Starts again after `SoundState.hasGivenUp`.
    func retry() async
    /// Returns every app to its own volume.
    func close() async
}
