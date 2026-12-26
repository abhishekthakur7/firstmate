public enum Themes {
    public static let standard: any Theme = PebbleTheme()
    /// In the order Settings lists them.
    public static let all: [any Theme] = [standard, NativeTheme()]

    public static func theme(withID id: String) -> any Theme {
        all.first { $0.id == id } ?? standard
    }
}
