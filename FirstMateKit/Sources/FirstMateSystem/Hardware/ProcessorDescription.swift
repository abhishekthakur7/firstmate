import FirstMateReadings
import Foundation

struct ProcessorDescription: Sendable {
    let chipName: String
    private let kinds: [CoreCluster.Kind]
    private let topSpeeds: [CoreCluster.Kind: Double]

    init() {
        chipName = Sysctl.text(named: "machdep.cpu.brand_string") ?? "Apple silicon"
        kinds = Self.coreKinds()
        topSpeeds = Self.topSpeeds()
    }

    func clusters(of loads: [CPULoad]) -> [CoreCluster] {
        [CoreCluster.Kind.performance, .efficiency].compactMap { kind in
            let cores = loads.enumerated()
                .filter { kinds.indices.contains($0.offset) ? kinds[$0.offset] == kind : kind == .performance }
                .map(\.element)
            return cores.isEmpty ? nil : CoreCluster(kind: kind, topSpeedInGHz: topSpeeds[kind], cores: cores)
        }
    }

    private static func coreKinds() -> [CoreCluster.Kind] {
        var kinds: [CoreCluster.Kind] = []
        while let type = DeviceTree.property("cluster-type", at: "IODeviceTree:/cpus/cpu\(kinds.count)") {
            kinds.append(type.first == UInt8(ascii: "E") ? .efficiency : .performance)
        }
        return kinds
    }

    /// The power manager lists each cluster's speeds as pairs of frequency and voltage.
    private static func topSpeeds() -> [CoreCluster.Kind: Double] {
        let tables: [CoreCluster.Kind: String] = [
            .performance: "voltage-states5-sram",
            .efficiency: "voltage-states1-sram",
        ]
        return tables.compactMapValues { name -> Double? in
            guard let table = DeviceTree.property(name, at: "IODeviceTree:/arm-io/pmgr") else { return nil }
            let frequencies: [Double] = stride(from: 0, to: table.count - 7, by: 8).map { offset in
                table[offset..<offset + 4].reversed().reduce(0) { $0 * 256 + Double($1) }
            }
            guard let top = frequencies.max(), top > 0 else { return nil }
            // Hertz up to M3, kilohertz from M4 on.
            return top > 100_000_000 ? top / 1_000_000_000 : top / 1_000_000
        }
    }
}
