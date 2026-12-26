import SwiftUI

extension [TableCommand] {
    func command(for press: KeyPress) -> TableCommand? {
        let modifiers = press.modifiers.intersection([.command, .option, .control, .shift])
        // A key press reports Delete as either of two characters.
        let key = press.key == "\u{7F}" ? .delete : press.key
        return first { $0.isEnabled && $0.shortcut?.key == key && $0.shortcut?.modifiers == modifiers }
    }
}
