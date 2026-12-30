import SwiftUI

public struct Palette: Sendable {
    struct SubjectHues {
        let cpu: Color
        let memory: Color
        let disk: Color
        let network: Color
        let gpu: Color
        let energy: Color
        let sensors: Color
        let sound: Color
        let projects: Color
        let overview: Color
        let app: Color
    }

    public let page: Color
    public let sidebar: Color
    public let card: Color
    /// Recessed areas inside a card or page.
    public let well: Color
    public let line: Color
    /// The empty part of a bar. It stays as faint when the user asks for more contrast, because a stronger one
    /// makes it harder to see where the filled part ends.
    public let track: Color
    public let ink: Color
    public let secondaryInk: Color
    public let tertiaryInk: Color
    public let action: Color
    /// Words and symbols on top of `action`.
    public let actionInk: Color
    /// Behind a selected row in a table or list.
    public let selectedRow: Color
    /// Words, symbols and bars on top of `selectedRow`.
    public let selectedRowInk: Color
    /// Anything that loses work, has gone wrong or needs attention.
    public let problem: Color
    /// Behind the part of a name that matches a search.
    public let highlight: Color
    /// Behind the selected row in the sidebar.
    public let selection: Color
    public let secondSeries: Color
    /// For a second group of the same thing, drawn beside the subject's hue and told apart from it.
    public let secondGroup: Color
    let subjects: SubjectHues

    public func hue(of subject: Subject) -> Color {
        switch subject {
        case .cpu: subjects.cpu
        case .memory: subjects.memory
        case .disk: subjects.disk
        case .network: subjects.network
        case .gpu: subjects.gpu
        case .energy: subjects.energy
        case .sensors: subjects.sensors
        case .sound: subjects.sound
        case .projects: subjects.projects
        case .overview: subjects.overview
        case .app: subjects.app
        }
    }
}
