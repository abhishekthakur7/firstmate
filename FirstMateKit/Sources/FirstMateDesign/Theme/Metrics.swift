import SwiftUI

public struct Metrics: Sendable {
    public let pagePadding: EdgeInsets
    public let cardSpacing: CGFloat
    public let cardRadius: CGFloat
    public let cardPadding: EdgeInsets
    public let coreBarRadius: CGFloat
    public let coreBarSpacing: CGFloat
    /// Whether each group of cores is labelled with a dot in its colour.
    public let marksCoreGroups: Bool
    /// Whether words that have an explanation under the pointer get a dotted underline.
    public let marksTerms: Bool
    /// The page width from which settings sit in two columns, or nil to keep them in one.
    public let settingsPairWidth: CGFloat?
    public let figureDecimals: Int
}
