import Foundation

/// The development servers running at one moment. Has no figures of its own, because their use of the Mac is
/// part of the CPU and memory readings.
public struct ProjectReading: Reading {
    public static let id = ReadingID("projects")

    public let date: Date
    /// Sorted by name, so that projects keep their places in the list.
    public let projects: [Project]

    public var series: [SeriesID: Double] { [:] }
    public var figuresByApp: [AppIdentity: Double] { [:] }

    public init(date: Date, projects: [Project]) {
        self.date = date
        self.projects = projects
    }
}
