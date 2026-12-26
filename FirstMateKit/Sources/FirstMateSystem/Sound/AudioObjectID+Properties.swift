import CoreAudio

extension AudioObjectID {
    static let system = AudioObjectID(kAudioObjectSystemObject)

    static func address(
        _ selector: AudioObjectPropertySelector,
        _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    func number<Value: BitwiseCopyable & Numeric>(
        _ selector: AudioObjectPropertySelector,
        _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) -> Value? {
        var address = Self.address(selector, scope)
        var value = Value.zero
        var size = UInt32(MemoryLayout<Value>.size)
        let status = AudioObjectGetPropertyData(self, &address, 0, nil, &size, &value)
        return status == noErr ? value : nil
    }

    func text(_ selector: AudioObjectPropertySelector) -> String? {
        value(selector) as? String
    }

    /// `nil` for anything but an aggregate device.
    var aggregateComposition: [String: Any]? {
        value(kAudioAggregateDevicePropertyComposition) as? [String: Any]
    }

    private func value(_ selector: AudioObjectPropertySelector) -> CFTypeRef? {
        var address = Self.address(selector)
        var value: Unmanaged<CFTypeRef>?
        var size = UInt32(MemoryLayout<Unmanaged<CFTypeRef>?>.size)
        guard AudioObjectGetPropertyData(self, &address, 0, nil, &size, &value) == noErr else { return nil }
        return value?.takeRetainedValue()
    }

    func objects(
        _ selector: AudioObjectPropertySelector,
        _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) -> [AudioObjectID] {
        var address = Self.address(selector, scope)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(self, &address, 0, nil, &size) == noErr, size > 0 else { return [] }
        var objects = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(self, &address, 0, nil, &size, &objects) == noErr else { return [] }
        return Array(objects.prefix(Int(size) / MemoryLayout<AudioObjectID>.size))
    }

    /// `nil` until the process has connected to Core Audio.
    static func process(_ pid: Int32) -> AudioObjectID? {
        find(pid, by: kAudioHardwarePropertyTranslatePIDToProcessObject)
    }

    static func device(_ uid: String) -> AudioObjectID? {
        let uid = uid as CFString
        return withExtendedLifetime(uid) {
            find(Unmanaged.passUnretained(uid).toOpaque(), by: kAudioHardwarePropertyTranslateUIDToDevice)
        }
    }

    private static func find<Key: BitwiseCopyable>(
        _ key: Key,
        by selector: AudioObjectPropertySelector
    ) -> AudioObjectID? {
        var address = address(selector)
        var key = key
        var object = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        let status = AudioObjectGetPropertyData(
            system, &address, UInt32(MemoryLayout<Key>.size), &key, &size, &object
        )
        return status == noErr && object != kAudioObjectUnknown ? object : nil
    }
}
