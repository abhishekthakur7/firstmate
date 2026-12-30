import SwiftUI

struct ProjectsTab: View {
    private static let maxHeight: CGFloat = 520

    @State private var height: CGFloat = 0
    let board: ProjectBoard

    var body: some View {
        let projects = board.projects
        if let projects, !projects.isEmpty {
            ScrollView {
                VStack(spacing: 8) { ProjectListing(projects: projects, board: board) }
                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { height = $0 }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.never)
            .frame(height: min(height, Self.maxHeight))
        } else {
            NoServers(isLoading: projects == nil).padding(.vertical, 28)
        }
    }
}
