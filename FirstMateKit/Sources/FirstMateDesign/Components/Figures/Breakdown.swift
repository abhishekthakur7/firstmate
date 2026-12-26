import SwiftUI

public struct Breakdown: View {
    public enum Size: Sendable {
        /// Sits below the figure it explains.
        case supporting
        case card
        /// Has room for icons.
        case page
    }

    public struct Part: Identifiable {
        public let id: AnyHashable
        let label: String
        let value: String
        /// Share of the whole, from 0 to 1.
        let fraction: Double
        let color: Color
        let icon: Image?

        /// The label serves as the `id` unless two parts could share one.
        public init(id: AnyHashable? = nil, label: String, value: String, fraction: Double, color: Color, icon: Image? = nil) {
            self.id = id ?? AnyHashable(label)
            self.label = label
            self.value = value
            self.fraction = fraction
            self.color = color
            self.icon = icon
        }
    }

    @Environment(\.theme) private var theme
    let parts: [Part]
    let size: Size

    /// The fractions may add up to less than 1. The rest of the bar is drawn empty.
    public init(_ parts: [Part], size: Size = .supporting) {
        self.parts = parts
        self.size = size
    }

    public var body: some View {
        AnyView(theme.breakdown(self))
    }
}
