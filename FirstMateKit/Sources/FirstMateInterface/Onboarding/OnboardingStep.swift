enum OnboardingStep: Int, CaseIterable {
    case welcome, gathering, look, permissions, menuBar, finish

    var previous: Self? { Self(rawValue: rawValue - 1) }
    var next: Self? { Self(rawValue: rawValue + 1) }
}
