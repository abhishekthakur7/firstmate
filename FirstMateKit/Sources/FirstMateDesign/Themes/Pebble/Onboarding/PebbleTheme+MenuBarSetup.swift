import SwiftUI

extension PebbleTheme {
    func menuBarSetup(_ content: MenuBarSetup) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            content.strip
                .background(palette.card.opacity(0.55))
                .frame(height: 72, alignment: .top)
                .background { dune }
                .clipShape(.rect(cornerRadius: 18))
            Text("Readings").font(typography.emphasis).padding(.top, 8)
            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(content.readings.options) { option in
                    let isOn = option.isOn.wrappedValue
                    Button {
                        option.isOn.wrappedValue.toggle()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: isOn ? "checkmark" : option.symbol).frame(width: 15)
                            Text(option.title)
                        }
                    }
                    .buttonStyle(PebbleButtonStyle(theme: self, kind: isOn ? .prominent : .quiet, height: 32))
                    .accessibilityAddTraits(isOn ? [.isToggle, .isSelected] : .isToggle)
                }
            }
            Text("Style").font(typography.emphasis).padding(.top, 8)
            HStack(spacing: 10) {
                ForEach(content.styles.options) { option in
                    let isSelected = option.id == content.styles.selection.wrappedValue
                    Button {
                        content.styles.selection.wrappedValue = option.id
                    } label: {
                        VStack(spacing: 5) {
                            option.picture.frame(height: 32)
                            Text(option.title).font(.system(size: 13, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 78)
                        .background { PebbleCardSurface(theme: self, radius: 18) }
                        .overlay {
                            RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(isSelected ? palette.action : .clear, lineWidth: 2.5)
                                .padding(-2.5)
                        }
                        .contentShape(.rect(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.title)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private var dune: some View {
        let sand = Color(red: 0.886, green: 0.71, blue: 0.522)
        return Canvas { context, size in
            let hill = Path { path in
                path.move(to: CGPoint(x: 0, y: size.height * 0.6))
                path.addCurve(
                    to: CGPoint(x: size.width, y: size.height * 0.35),
                    control1: CGPoint(x: size.width * 0.35, y: -size.height * 0.1),
                    control2: CGPoint(x: size.width * 0.6, y: size.height * 1.6)
                )
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.addLine(to: CGPoint(x: 0, y: size.height))
            }
            context.fill(hill, with: .color(sand.opacity(0.75)))
        }
        .background(sand.opacity(0.3))
    }
}
