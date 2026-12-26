import SwiftUI

public struct TableStyle: Sendable {
    public enum ShareScale: Sendable {
        /// A full bar is the whole of what the Mac has.
        case absolute
        /// A full bar is the share of the largest row.
        case relativeToLargest
    }

    public let rowHeight: CGFloat
    public let iconSize: CGFloat
    public let nameFont: Font
    public let figureFont: Font
    public let headerFont: Font
    public let rowRadius: CGFloat
    public let hasSeparators: Bool
    public let shareWidth: CGFloat
    public let shareBarHeight: CGFloat
    public let shareScale: ShareScale
    /// Whether the share sits before the figures that some process lists leave out, or after all figures.
    public let sharePrecedesExtraFigures: Bool
    /// The width of a trailing column for the button that a row shows under the pointer, or nil to put
    /// that button after the row's name.
    public let quickCommandWidth: CGFloat?
    public let ascendingSymbol: String
    public let descendingSymbol: String
    public let chevronSize: CGFloat
}
