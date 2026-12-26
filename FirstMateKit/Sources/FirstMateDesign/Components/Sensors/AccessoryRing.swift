import SwiftUI

/// The battery level drawn around a picture of the device.
struct AccessoryRing: View {
    let entry: AccessoryList.Entry
    let color: Color
    let diameter: CGFloat
    let thickness: CGFloat

    var body: some View {
        ZStack {
            Ring(fraction: entry.percent / 100, color: color, thickness: thickness)
            Image(systemName: entry.symbol).font(.system(size: diameter * 0.38, weight: .medium))
        }
        .frame(width: diameter, height: diameter)
    }
}
