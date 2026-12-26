import SwiftUI

/// A complete look: values that every view reads, and views that each theme builds its own way.
///
/// Pages use the views in `Components`, which ask the current theme to draw them, so a page never
/// needs to know which theme that is.
public protocol Theme: Sendable {
    associatedtype Shell: View
    associatedtype Opening: View
    associatedtype StatusBody: View
    associatedtype CardBody: View
    associatedtype ReadingCardBody: View
    associatedtype BreakdownBody: View
    associatedtype PeriodBody: View
    associatedtype FlowBody: View
    associatedtype ConnectionBody: View
    associatedtype SpotlightBody: View
    associatedtype RankingBody: View
    associatedtype ChartTipBody: View
    associatedtype TableBody: View
    associatedtype ProcessListBody: View
    associatedtype DialogBody: View
    associatedtype SettingsGroupBody: View
    associatedtype ChoiceTileBody: View
    associatedtype SettingsSectionBody: View
    associatedtype FlagChoicesBody: View
    associatedtype PictureChoiceBody: View
    associatedtype ChoiceMenuLabel: View
    associatedtype TemperaturesBody: View
    associatedtype FansBody: View
    associatedtype AccessoriesBody: View
    associatedtype AlertRulesBody: View
    associatedtype AlertListBody: View
    associatedtype OnboardingBody: View
    associatedtype SetupListBody: View
    associatedtype GatheringBody: View
    associatedtype MenuBarSetupBody: View
    associatedtype PermissionControlBody: View
    associatedtype SoundMixerBody: View
    associatedtype ExplanationBody: View
    associatedtype ProjectListBody: View
    associatedtype IntroductionBody: View
    associatedtype PopoverBody: View
    associatedtype PopoverCardBody: View
    associatedtype GlanceRowBody: View
    associatedtype GlanceSummaryBody: View
    associatedtype LeadingAppBody: View

    /// Saved in the user's preferences, so it must not change between versions.
    var id: String { get }
    var name: String { get }
    var voice: Voice { get }
    var palette: Palette { get }
    var typography: Typography { get }
    var metrics: Metrics { get }
    var chart: ChartStyle { get }
    var table: TableStyle { get }
    var controls: ControlStyle { get }
    var menuBar: MenuBarStyle { get }

    @ViewBuilder func shell(_ content: ShellContent) -> Shell
    @ViewBuilder func opening(_ content: PageOpening) -> Opening
    @ViewBuilder func statusBanner(_ content: StatusBanner) -> StatusBody
    @ViewBuilder func card(_ content: CardContent) -> CardBody
    @ViewBuilder func readingCard(_ content: ReadingCard) -> ReadingCardBody
    @ViewBuilder func breakdown(_ content: Breakdown) -> BreakdownBody
    @ViewBuilder func period(_ content: PeriodCard) -> PeriodBody
    @ViewBuilder func flow(_ content: FlowFigures) -> FlowBody
    @ViewBuilder func connection(_ content: ConnectionCard) -> ConnectionBody
    @ViewBuilder func spotlight(_ content: SpotlightCard) -> SpotlightBody
    @ViewBuilder func ranking(_ content: Ranking) -> RankingBody
    @ViewBuilder func chartTip(_ content: ChartTip) -> ChartTipBody
    @ViewBuilder func tableSection(_ content: TableSectionContent) -> TableBody
    @ViewBuilder func processList(_ content: ProcessListContent) -> ProcessListBody
    @ViewBuilder func dialog(_ content: Dialog) -> DialogBody
    @ViewBuilder func settingsGroup(_ content: SettingsGroup) -> SettingsGroupBody
    @ViewBuilder func choiceTile(_ content: ChoiceTileContent) -> ChoiceTileBody
    @ViewBuilder func settingsSection(_ content: SettingsSection) -> SettingsSectionBody
    @ViewBuilder func flagChoices(_ content: FlagChoices) -> FlagChoicesBody
    @ViewBuilder func pictureChoice(_ content: PictureChoice) -> PictureChoiceBody
    @ViewBuilder func choiceMenuLabel(_ title: String) -> ChoiceMenuLabel

    @ViewBuilder func temperatures(_ content: TemperatureList) -> TemperaturesBody
    @ViewBuilder func fans(_ content: FanList) -> FansBody
    @ViewBuilder func accessories(_ content: AccessoryList) -> AccessoriesBody

    @ViewBuilder func alertRules(_ content: AlertRuleList) -> AlertRulesBody
    @ViewBuilder func alertList(_ content: AlertList) -> AlertListBody
    func alertPicture(mascot: MascotState, app: Image?) -> Image?

    @ViewBuilder func onboarding(_ content: OnboardingShell) -> OnboardingBody
    @ViewBuilder func setupList(_ content: SetupList) -> SetupListBody
    @ViewBuilder func gathering(_ content: GatheringPicture) -> GatheringBody
    @ViewBuilder func menuBarSetup(_ content: MenuBarSetup) -> MenuBarSetupBody
    @ViewBuilder func permissionControl(_ content: PermissionControl) -> PermissionControlBody
    @ViewBuilder func soundMixer(_ content: SoundMixer) -> SoundMixerBody
    @ViewBuilder func explanation(_ content: Explanation) -> ExplanationBody
    @ViewBuilder func projectList(_ content: ProjectList) -> ProjectListBody
    @ViewBuilder func introduction(_ content: Introduction) -> IntroductionBody

    @ViewBuilder func popover(_ content: PopoverContent) -> PopoverBody
    @ViewBuilder func popoverCard(_ content: PopoverCardContent) -> PopoverCardBody
    @ViewBuilder func glanceRow(_ content: GlanceRow) -> GlanceRowBody
    @ViewBuilder func glanceSummary(_ content: GlanceSummary) -> GlanceSummaryBody
    @ViewBuilder func leadingApp(_ content: LeadingAppContent) -> LeadingAppBody
}

/// Environment keys in this module are written out instead of using `@Entry`: the Command Line Tools cannot
/// expand SwiftUI's macros, and `install-without-xcode.sh` builds with them.
private struct ThemeKey: EnvironmentKey {
    static let defaultValue: any Theme = Themes.standard
}

extension EnvironmentValues {
    public var theme: any Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}
