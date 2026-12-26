/// How often the user can have a group of readings taken. The raw value is in seconds, and is saved in the
/// user's settings.
enum ReadingRate: Int, CaseIterable {
    case everySecond = 1
    case everyTwoSeconds = 2
    case everyFiveSeconds = 5

    var interval: Duration { .seconds(rawValue) }
    var title: String { "\(rawValue) s" }
}
