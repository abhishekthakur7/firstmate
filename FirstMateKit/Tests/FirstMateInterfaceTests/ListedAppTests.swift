import FirstMateReadings
import Foundation
import Testing
@testable import FirstMateInterface

struct ListedAppTests {
    private static let apps = ["a", "b", "c"].map { AppIdentity.tool(executablePath: "/bin/\($0)") }
    private static let absent = AppIdentity.tool(executablePath: "/bin/absent")

    @Test(arguments: await [
        (nil, 3, [ListedApp(app: apps[0], average: 3), ListedApp(app: apps[1], average: 2)]),
        (apps[1], 3, [ListedApp(app: apps[0], average: 3), ListedApp(app: apps[1], average: 2)]),
        (
            apps[2], 3,
            [
                ListedApp(app: apps[0], average: 3), ListedApp(app: apps[1], average: 2),
                ListedApp(app: apps[2], average: 1),
            ]
        ),
        (absent, 2, [ListedApp(app: apps[0], average: 3), ListedApp(app: absent, average: nil)]),
    ] as [(AppIdentity?, Int, [ListedApp])])
    func chosenAppIsAlwaysListed(chosen: AppIdentity?, limit: Int, expected: [ListedApp]) {
        let sample = ReadingSample(
            reading: CPUReading.id, date: .now, series: [:],
            figuresByApp: [Self.apps[0]: 3, Self.apps[1]: 2, Self.apps[2]: 1]
        )
        #expect(AppRanking(of: [sample]).listed(leaders: 2, atMost: limit, including: chosen) == expected)
    }
}
