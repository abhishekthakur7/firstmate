import FirstMateReadings

extension HistoryRange {
    var title: String {
        switch self {
        case .live: "Live"
        case .twelveHours: "12 h"
        case .day: "24 h"
        case .twoDays: "2 d"
        case .week: "7 d"
        }
    }

    var name: String {
        switch self {
        case .live: "4 minutes"
        case .twelveHours: "12 hours"
        case .day: "24 hours"
        case .twoDays: "2 days"
        case .week: "7 days"
        }
    }
}
