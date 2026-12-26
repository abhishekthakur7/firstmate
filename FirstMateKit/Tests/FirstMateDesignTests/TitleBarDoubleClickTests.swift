import Testing
@testable import FirstMateDesign

@MainActor struct TitleBarDoubleClickTests {
    @Test(arguments: [
        ("Fill", .enlarge), ("Maximize", .enlarge), (nil, .enlarge), ("Minimize", .minimize), ("None", .nothing),
    ] as [(String?, TitleBarDoubleClick)])
    func followsTheChoiceInSystemSettings(setting: String?, action: TitleBarDoubleClick) {
        #expect(TitleBarDoubleClick(setting: setting) == action)
    }
}
