import Foundation

extension Date {
    /// The time of day, with the weekday unless it was today. A week ago has the same weekday as today, so it gets
    /// the date instead.
    var timeText: String {
        let time = formatted(date: .omitted, time: .shortened)
        let calendar = Calendar.current
        if calendar.isDateInToday(self) { return time }
        let isWeekAgo = calendar.component(.weekday, from: self) == calendar.component(.weekday, from: .now)
        return time + " " + formatted(isWeekAgo ? .dateTime.month().day() : .dateTime.weekday())
    }
}
