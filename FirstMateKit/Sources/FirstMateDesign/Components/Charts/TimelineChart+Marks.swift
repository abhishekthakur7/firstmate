import SwiftUI

extension TimelineChart {
    /// Something that happened, marked on the time axis. Pressing it opens it.
    public struct Mark: Identifiable {
        public let id: AnyHashable
        let age: TimeInterval
        let label: String
        let isChosen: Bool
        let open: () -> Void

        /// - Parameters:
        ///   - age: No more than the chart's span.
        ///   - label: For the tooltip and VoiceOver.
        public init(id: AnyHashable, age: TimeInterval, label: String, isChosen: Bool, open: @escaping () -> Void) {
            self.id = id
            self.age = age
            self.label = label
            self.isChosen = isChosen
            self.open = open
        }
    }
}
