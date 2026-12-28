import Foundation
import Testing
@testable import FirstMateInterface

struct MenuBarPointerTests {
    /// An item at the top of a screen 982 points high, where the pointer's topmost row has a y of 982.
    private let item = CGRect(x: 100, y: 958, width: 40, height: 24)

    @Test(arguments: [
        (CGPoint(x: 120, y: 982), true),
        (CGPoint(x: 120, y: 959), true),
        // The first row below the menu bar.
        (CGPoint(x: 120, y: 958), false),
        (CGPoint(x: 99, y: 970), false),
        (CGPoint(x: 140, y: 970), false),
    ])
    func itemReachesTopOfScreenButNotBelowOrBeside(location: CGPoint, isOnItem: Bool) {
        #expect(item.containsPointer(at: location) == isOnItem)
    }
}
