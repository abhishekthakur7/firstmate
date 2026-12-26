import SwiftUI

struct TableMenuItems: View {
    let items: [TableMenuItem]

    var body: some View {
        ForEach(items) { item in
            switch item.content {
            case .action(let perform): Button(item.title, action: perform)
            case .submenu(let items): Menu(item.title) { TableMenuItems(items: items) }
            }
        }
    }
}
