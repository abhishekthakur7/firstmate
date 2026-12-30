import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension Page {
    public static func projects(_ board: ProjectBoard) -> Page {
        Page(
            id: ProjectReading.id.rawValue,
            look: PageLook(title: "Projects", symbol: "folder", subject: .projects),
            subtitle: { ProjectWording(voice: $0).subtitle },
            placement: .thisMac,
            value: { board.serverCount.map { String($0) } },
            popoverTab: .init(title: "Dev servers") { ProjectsTab(board: board) },
            listsApps: false,
            takesNumberKey: false
        ) {
            ProjectsPage(board: board)
        }
    }
}

struct ProjectsPage: View {
    @Environment(\.theme) private var theme
    let board: ProjectBoard

    var body: some View {
        HeldWhileHidden { board.projects } content: { projects in
            if let projects, !projects.isEmpty {
                PageLayout {
                    ProjectListing(projects: projects, board: board)
                    Text(ProjectWording(voice: theme.voice).summary(of: projects))
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.tertiaryInk)
                        .padding(.horizontal, 6)
                }
            } else {
                // The system's split view misplaces its sidebar beside a page that does not scroll.
                ScrollView {
                    NoServers(isLoading: projects == nil).containerRelativeFrame(.vertical)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }
}
