import FirstMateReadings
import Foundation

extension ReadingID {
    static let test = ReadingID("test")
}

extension SeriesID {
    static let test = SeriesID("test.value")
}

extension AppIdentity {
    static let editor = AppIdentity.application(bundlePath: "/Applications/Editor.app")
}

extension ReadingSample {
    static func test(at seconds: TimeInterval, value: Double, apps: [AppIdentity: Double] = [:]) -> ReadingSample {
        ReadingSample(
            reading: .test,
            date: Date(timeIntervalSince1970: seconds),
            series: [.test: value],
            figuresByApp: apps
        )
    }
}
