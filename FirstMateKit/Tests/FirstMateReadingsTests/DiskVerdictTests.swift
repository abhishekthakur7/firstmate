import Testing
@testable import FirstMateReadings

struct DiskVerdictTests {
    @Test(arguments: [
        (500.0, 120.0, DiskVerdict.Space.plenty),
        (500, 56, .gettingLow),
        (500, 9, .nearlyFull),
        // Both under 5% of the disk, on either side of 50 GB.
        (2000, 40, .nearlyFull),
        (2000, 60, .gettingLow),
        // Under 4% of the disk, but still a lot of room.
        (8000, 300, .plenty),
        // Over 15% of the disk, but not much room.
        (128, 22, .gettingLow),
    ])
    func roomIsJudgedByShareAndAmount(totalGigabytes: Double, freeGigabytes: Double, expected: DiskVerdict.Space) {
        let gigabyte = 1_000_000_000.0
        let volume = Volume(
            id: "/", name: "Disk", total: totalGigabytes * gigabyte, free: freeGigabytes * gigabyte, purgeable: 0
        )
        #expect(DiskVerdict(startupVolume: volume, recent: []).space == expected)
    }
}
