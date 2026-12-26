import SwiftUI

struct PortButtons: View {
    let ports: [ProjectList.Port]
    let limit: Int
    let font: Font
    let height: CGFloat
    let ink: Color
    let fill: Color

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ports.prefix(limit)) { port in
                Button(action: port.open) { label(port.title) }
                    .buttonStyle(.plain)
                    .help("Open \(port.address)")
                    .accessibilityLabel("Open port \(String(port.id))")
                    .contextMenu { TableMenuItems(items: port.menuItems) }
            }
            if ports.count > limit {
                Menu {
                    ForEach(ports.dropFirst(limit)) { port in
                        Menu(port.title) { TableMenuItems(items: port.menuItems) }
                    }
                } label: {
                    label("+\(ports.count - limit)")
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .help("More ports")
            }
        }
        .fixedSize()
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(font)
            .foregroundStyle(ink)
            .padding(.horizontal, 8)
            .frame(height: height)
            .background(fill, in: .capsule)
            .contentShape(.capsule)
    }
}
