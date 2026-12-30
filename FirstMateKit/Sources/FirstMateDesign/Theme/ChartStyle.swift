import SwiftUI

public struct ChartStyle: Sendable {
    public let height: CGFloat
    public let isSmooth: Bool
    public let lineWidth: CGFloat
    /// Opacity of the area below the first series.
    public let fill: (top: Double, bottom: Double)
    /// Opacity of the area between a line and its peaks.
    public let peakOpacity: Double
    public let fillsSecondSeries: Bool
    /// Fractions of the full height that get a horizontal line and a label.
    public let gridFractions: [Double]
    public let gridDash: [CGFloat]
    public let hasVerticalGrid: Bool
    public let valueAxis: HorizontalEdge
    public let labelFont: Font
}
