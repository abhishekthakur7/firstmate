import FirstMateDesign
import SwiftUI

extension View {
    /// Has the mascots inside react when the user quits the app behind the trouble or dismisses an alert.
    func mascotMoments(from actions: ActionFlow, alerts: AlertCenter? = nil) -> some View {
        modifier(MascotMoments(actions: actions, alerts: alerts))
    }
}

private struct MascotMoments: ViewModifier {
    let actions: ActionFlow
    let alerts: AlertCenter?

    func body(content: Content) -> some View {
        content.environment(\.mascotMoment, moment)
    }

    private var moment: MascotMoment? {
        if actions.isAboutToQuitCulprit { return .aboutToQuit }
        let quit = actions.culpritQuitDate, dismissal = alerts?.dismissalDate
        if let quit, quit >= dismissal ?? .distantPast { return .quit(quit) }
        return dismissal.map(MascotMoment.alertDismissed)
    }
}
