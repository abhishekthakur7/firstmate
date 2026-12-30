import Testing
@testable import FirstMateReadings

struct AppCensusTests {
    @Test func processesAreInTheOrderTheyStarted() {
        let processes = [
            process(12, at: "/opt/tool", startedAt: 5),
            process(11, at: "/opt/tool", startedAt: 5),
            process(90, at: "/opt/tool", startedAt: 1),
        ]
        let census = AppCensus(date: .now, processes: processes)
        #expect(census.processes(of: .tool(executablePath: "/opt/tool")).map(\.id.pid) == [90, 11, 12])
    }
}
