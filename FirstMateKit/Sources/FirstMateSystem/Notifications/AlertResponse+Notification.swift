import FirstMateReadings
import Foundation

/// A notification may be answered after the process that sent it has quit, so its `userInfo` carries the kind
/// of alert and the app it is about.
extension AlertResponse {
    private static let kindKey = "kind"
    private static let appKey = "app"

    static func context(of notice: AlertNotice) -> [String: Any] {
        var context: [String: Any] = [kindKey: notice.kind.rawValue]
        context[appKey] = notice.app.flatMap { try? JSONEncoder().encode($0) }
        return context
    }

    init?(action: String, context: [AnyHashable: Any]) {
        guard let kind = (context[Self.kindKey] as? String).flatMap(AlertKind.init) else { return nil }
        let app = (context[Self.appKey] as? Data).flatMap { try? JSONDecoder().decode(AppIdentity.self, from: $0) }
        // A click on the notification itself arrives with an identifier that macOS defines.
        self.init(Choice(rawValue: action) ?? .show, kind: kind, app: app)
    }
}
