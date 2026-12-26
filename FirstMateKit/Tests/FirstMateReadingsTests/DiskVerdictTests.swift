import Testing
@testable import FirstMateReadings

@Suite struct DiskVerdictTests {
    @Test(arguments: [
        (500.0, 120.0, DiskVerdict.Space.plenty),
        (500, 56, .gettingLow),
        (500, 9, .nearlyFull),
        (8000, 300, .plenty),
        (128, 22, .gettingLow),
    ])
    func roomIsJudgedByShareAndAmount(total: Double, free: Double, expected: DiskVerdict.Space) {
        let gigabyte = 1_000_000_000.0
        let volume = Volume(id: "/", name: "Disk", total: total * gigabyte, free: free * gigabyte, purgeable: 0)
        #expect(DiskVerdict(startupVolume: volume, recent: []).space == expected)
    }
}
