import CoreLocation
import FirstMateReadings

/// Needed only because macOS withholds the name of the Wi-Fi network without it. The location is never read.
@MainActor
public final class LocationPermission: NSObject, PermissionGate {
    public nonisolated let permission = Permission.location
    public nonisolated let settingsPane = URL(
        string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_LocationServices"
    )!

    private let manager = CLLocationManager()
    private var waiting: [CheckedContinuation<Void, Never>] = []

    public override init() {
        super.init()
        manager.delegate = self
    }

    public func state() async -> PermissionState {
        switch manager.authorizationStatus {
        case .notDetermined: .notAsked
        case .denied, .restricted: .refused
        default: .granted
        }
    }

    public func request() async -> PermissionState {
        if manager.authorizationStatus == .notDetermined {
            await withCheckedContinuation { continuation in
                waiting.append(continuation)
                manager.requestWhenInUseAuthorization()
            }
        }
        return await state()
    }
}

extension LocationPermission: @MainActor CLLocationManagerDelegate {
    public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // Core Location also calls this once at the start, before the user has decided.
        guard manager.authorizationStatus != .notDetermined else { return }
        waiting.forEach { $0.resume() }
        waiting = []
    }
}
