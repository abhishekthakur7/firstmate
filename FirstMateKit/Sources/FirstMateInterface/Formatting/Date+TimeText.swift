import Foundation

extension Date {
    /// The time of day, with the weekday unless it was today.
    var timeText: String {
        let time = formatted(date: .omitted, time: .shortened)
        return Calendar.current.isDateInToday(self) ? time : time + " " + formatted(.dateTime.weekday(.abbreviated))
    }
}
