import FirstMateReadings
import Foundation

/// Battery health as System Information reports it. The battery's own counters come out a few points lower
/// than System Settings, and First Mate should show the same figure as System Settings.
enum BatteryHealthReport {
    private struct Report: Decodable {
        struct Section: Decodable {
            let health: Health?

            enum CodingKeys: String, CodingKey {
                case health = "sppower_battery_health_info"
            }
        }

        struct Health: Decodable {
            let cycleCount: Int?
            let condition: String?
            let maximumCapacity: String?

            enum CodingKeys: String, CodingKey {
                case cycleCount = "sppower_battery_cycle_count"
                case condition = "sppower_battery_health"
                case maximumCapacity = "sppower_battery_health_maximum_capacity"
            }
        }

        let sections: [Section]

        enum CodingKeys: String, CodingKey {
            case sections = "SPPowerDataType"
        }
    }

    /// Takes about a tenth of a second.
    @concurrent
    static func current() async -> BatteryHealth? {
        let tool = Process()
        let output = Pipe()
        tool.executableURL = URL(filePath: "/usr/sbin/system_profiler")
        tool.arguments = ["SPPowerDataType", "-json"]
        tool.standardOutput = output
        tool.standardError = FileHandle.nullDevice
        guard
            (try? tool.run()) != nil,
            let data = try? output.fileHandleForReading.readToEnd(),
            let report = try? JSONDecoder().decode(Report.self, from: data),
            let health = report.sections.compactMap(\.health).first
        else { return nil }
        return BatteryHealth(
            maximumCapacity: health.maximumCapacity.flatMap { Double($0.prefix { $0 != "%" }) },
            condition: health.condition.map { $0 == "Good" ? .normal : .serviceRecommended },
            cycleCount: health.cycleCount
        )
    }
}
