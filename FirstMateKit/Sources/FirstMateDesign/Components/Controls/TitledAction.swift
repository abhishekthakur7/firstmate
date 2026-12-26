public struct TitledAction {
    let title: String
    let onHover: ((Bool) -> Void)?
    let perform: () -> Void

    /// - Parameter onHover: Lets a mascot react. Themes without a mascot beside the button never call it.
    public init(title: String, onHover: ((Bool) -> Void)? = nil, perform: @escaping () -> Void) {
        self.title = title
        self.onHover = onHover
        self.perform = perform
    }
}
