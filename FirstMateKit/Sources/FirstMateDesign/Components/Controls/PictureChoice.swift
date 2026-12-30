import SwiftUI

public struct PictureChoice: View {
    public struct Option: Identifiable {
        public let id: String
        let title: String
        let picture: Image

        public init(id: String, title: String, picture: Image) {
            self.id = id
            self.title = title
            self.picture = picture
        }
    }

    @Environment(\.theme) private var theme
    let name: String
    let selection: Binding<String>
    let options: [Option]

    public init(_ name: String, selection: Binding<String>, options: [Option]) {
        self.name = name
        self.selection = selection
        self.options = options
    }

    public var body: some View {
        AnyView(theme.pictureChoice(self))
    }
}
