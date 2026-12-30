import SwiftUI

extension View {
    /// Gives a search field the focus when the user has asked for it.
    func answersFocusRequests(of search: SearchContent, with isFocused: FocusState<Bool>.Binding) -> some View {
        task(id: search.isFocusRequested) {
            guard search.isFocusRequested else { return }
            // A field that has only just appeared refuses the focus until its window has it in place.
            for _ in 0..<10 where !isFocused.wrappedValue {
                isFocused.wrappedValue = true
                try? await Task.sleep(for: .milliseconds(50))
                if Task.isCancelled { return }
            }
            search.focusAnswered()
        }
    }
}
