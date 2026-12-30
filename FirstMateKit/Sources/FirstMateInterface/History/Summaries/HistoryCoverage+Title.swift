import FirstMateDesign
import FirstMateReadings

extension HistoryCoverage {
    func title(in voice: Voice) -> String {
        switch self {
        case .today: "Today"
        case .days(1): "Last 24 hours"
        case .days(let count): "Last \(count) days"
        case .since(let date): "Since \(date.timeText)"
        case .sinceLaunch: voice.pick(plain: "Since First Mate opened", terse: "Since launch")
        case .unreadable: voice.pick(plain: "History can’t be read", terse: "History unreadable")
        }
    }
}
