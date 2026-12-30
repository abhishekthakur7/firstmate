import SwiftUI

public struct SoundMixer: View {
    public struct Channel: Identifiable {
        public struct Volume {
            /// From 0 to 1.
            let level: Binding<Double>
            let isMuted: Binding<Bool>
            let isEnabled: Bool

            /// - Parameter isEnabled: False while this one app’s volume cannot be changed.
            public init(level: Binding<Double>, isMuted: Binding<Bool>, isEnabled: Bool) {
                self.level = level
                self.isMuted = isMuted
                self.isEnabled = isEnabled
            }

            var percent: String { level.wrappedValue.formatted(.percent.precision(.fractionLength(0))) }
        }

        public let id: AnyHashable
        let icon: Image
        let name: String
        let status: String
        let isPlaying: Bool
        /// From 0 to 1. Nil when that is not known.
        let loudness: () -> Double?
        /// Nil while no volume can be changed.
        let volume: Volume?

        public init(
            id: AnyHashable,
            icon: Image,
            name: String,
            status: String,
            isPlaying: Bool,
            loudness: @escaping () -> Double?,
            volume: Volume?
        ) {
            self.id = id
            self.icon = icon
            self.name = name
            self.status = status
            self.isPlaying = isPlaying
            self.loudness = loudness
            self.volume = volume
        }
    }

    public struct Output {
        let title: String
        let note: String
        let device: String
        /// From 0 to 1. Nil for a device without a volume.
        let volume: Double?

        public init(title: String, note: String, device: String, volume: Double?) {
            self.title = title
            self.note = note
            self.device = device
            self.volume = volume
        }
    }

    @Environment(\.theme) private var theme
    let title: String
    let headline: String
    let advice: String
    let channels: [Channel]
    let output: Output?
    let footnote: String
    let reset: TitledAction
    /// False while there is nothing to reset.
    let canReset: Bool

    var isAdjustable: Bool { channels.contains { $0.volume != nil } }

    /// - Parameter headline: Says what is going on, for themes that open the page with a sentence.
    public init(
        title: String,
        headline: String,
        advice: String,
        channels: [Channel],
        output: Output?,
        footnote: String,
        reset: TitledAction,
        canReset: Bool
    ) {
        self.title = title
        self.headline = headline
        self.advice = advice
        self.channels = channels
        self.output = output
        self.footnote = footnote
        self.reset = reset
        self.canReset = canReset
    }

    public var body: some View {
        AnyView(theme.soundMixer(self))
    }
}
