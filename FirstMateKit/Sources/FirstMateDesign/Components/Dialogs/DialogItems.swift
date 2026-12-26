import SwiftUI

/// Scrolls once there are more than `maximumVisibleRows`, so that the buttons stay in reach.
struct DialogItems<Row: View>: View {
    private static var maximumVisibleRows: Int { 6 }

    let items: [Dialog.Item]
    let rowHeight: CGFloat
    @ViewBuilder let row: (Dialog.Item) -> Row

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(items) { row($0).lineLimit(1).frame(height: rowHeight) }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: rowHeight * CGFloat(min(items.count, Self.maximumVisibleRows)))
    }
}
