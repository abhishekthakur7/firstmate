import SwiftUI

struct PebbleProcessRow<Name: View>: View {
    @Environment(\.theme) private var theme
    let name: Name
    let number: String?
    let note: String?
    let figures: [(text: String, width: CGFloat)]
    var isSelected = false
    var quickCommand: TableCommand?

    var body: some View {
        HStack(spacing: 12) {
            name.frame(maxWidth: .infinity, alignment: .leading)
            // Without either, the name has their room.
            if number != nil || note != nil {
                SearchedText(number ?? "", isMarked: !isSelected).frame(width: 56, alignment: .trailing)
                Text(note ?? "").frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(figures.indices, id: \.self) { index in
                Text(figures[index].text).frame(width: figures[index].width, alignment: .trailing)
            }
            ZStack {
                if let quickCommand {
                    QuickCommandButton(
                        command: quickCommand,
                        size: 24,
                        ink: theme.palette.problem,
                        fill: theme.palette.card
                    )
                }
            }
            .frame(width: 24)
        }
        .lineLimit(1)
        .padding(EdgeInsets(top: 0, leading: 50, bottom: 0, trailing: 10))
    }
}
