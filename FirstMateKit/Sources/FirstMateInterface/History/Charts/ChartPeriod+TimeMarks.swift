import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import Foundation

extension ChartPeriod {
    func timeMarks(in voice: Voice) -> [TimelineChart.TimeMark] {
        let now = TimelineChart.TimeMark(age: 0, label: "Now")
        return switch range {
        case .live: liveMarks(in: voice) + [now]
        case .twelveHours: marks(everyHours: 3) + [now]
        case .day: marks(everyHours: 6) + [now]
        case .twoDays, .threeDays: marks(everyHours: 12) + [now]
        case .week: marks(everyHours: 24) + [now]
        }
    }

    private func liveMarks(in voice: Voice) -> [TimelineChart.TimeMark] {
        (1...4).reversed().map { minutes in
            let label = voice.pick(plain: "\(minutes) min", terse: "\(minutes)")
            return .init(age: Double(minutes) * 60, label: minutes == 4 ? "4 min ago" : label)
        }
    }

    /// Marks round hours, and names the day at midnight on ranges that cross several. Marks too close to
    /// either end are left out, because their labels would collide or be cut off.
    private func marks(everyHours step: Int) -> [TimelineChart.TimeMark] {
        let calendar = Calendar.current
        let margin = span * 0.06
        var marks: [TimelineChart.TimeMark] = []
        var day = calendar.startOfDay(for: end.addingTimeInterval(-span))
        while day < end {
            for hour in stride(from: 0, to: 24, by: step) {
                guard let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) else { continue }
                let age = end.timeIntervalSince(date)
                guard age > margin, age < span - margin else { continue }
                let namesDay = hour == 0 && step >= 12
                marks.append(.init(age: age, label: namesDay ? Self.dayLabel(date) : date.formatted(.dateTime.hour())))
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return marks
    }

    private static func dayLabel(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated)) + " " + date.formatted(.dateTime.day())
    }
}
