import SwiftUI

struct NativeTheme: Theme {
    let id = "native"
    let name = "Native"
    let voice = Voice.terse

    let palette = Palette(
        page: Color(light: 0xFFFFFF, dark: 0x1D1D1F),
        sidebar: .overlay(light: 0.05, dark: 0.08),
        card: .overlay(light: 0.038, dark: 0.06),
        well: .overlay(light: 0.05, dark: 0.08),
        line: .overlay(light: 0.09, dark: 0.11, increasedContrast: (light: 0.3, dark: 0.25)),
        track: .overlay(light: 0.09, dark: 0.14),
        ink: .overlay(light: 0.87, dark: 0.9),
        secondaryInk: .overlay(light: 0.58, dark: 0.6, increasedContrast: (light: 0.75, dark: 0.75)),
        tertiaryInk: .overlay(light: 0.55, dark: 0.5, increasedContrast: (light: 0.67, dark: 0.67)),
        action: .accentColor,
        actionInk: .ink(on: .controlAccentColor),
        selectedRow: Color(nsColor: .selectedContentBackgroundColor),
        selectedRowInk: .ink(on: .selectedContentBackgroundColor),
        problem: Color(light: 0xC9101C, dark: 0xFF7B7D),
        highlight: .yellow.opacity(0.45),
        selection: .overlay(light: 0.1, dark: 0.15),
        secondSeries: Color(light: 0x86868B, dark: 0x98989D),
        secondGroup: Color(light: 0x0E8FA8, dark: 0x35C3DE),
        subjects: Palette.SubjectHues(
            cpu: Color(light: 0x0A84F5, dark: 0x3C9BFF),
            memory: Color(light: 0xB044D8, dark: 0xC46BEA),
            disk: Color(light: 0xA87A00, dark: 0xF2BE22),
            network: Color(light: 0x0E8FA8, dark: 0x35C3DE),
            gpu: Color(light: 0xD66806, dark: 0xFF9440),
            energy: Color(light: 0x25954A, dark: 0x3CCB66),
            sensors: Color(light: 0xE5484D, dark: 0xFF6B6E),
            sound: Color(light: 0xEC4B7D, dark: 0xF46C97),
            projects: Color(light: 0x5B6BE8, dark: 0x8492FF),
            overview: .accentColor,
            app: Color(light: 0x86868B, dark: 0x98989D)
        )
    )

    let typography = Typography(
        opening: .system(size: 15, weight: .semibold),
        openingDetail: .system(size: 12),
        sectionTitle: .system(size: 15, weight: .semibold),
        cardTitle: .system(size: 12, weight: .semibold),
        figure: .system(size: 26, weight: .semibold),
        percentSign: .system(size: 14, weight: .medium),
        figureUnit: .system(size: 14, weight: .medium),
        body: .system(size: 13),
        emphasis: .system(size: 13, weight: .semibold),
        label: .system(size: 12),
        labelValue: .system(size: 12, weight: .medium),
        caption: .system(size: 11)
    )

    let metrics = Metrics(
        pagePadding: EdgeInsets(top: 16, leading: 20, bottom: 20, trailing: 20),
        cardSpacing: 12,
        cardRadius: 14,
        cardPadding: EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14),
        coreBarRadius: 4,
        coreBarSpacing: 4,
        marksCoreGroups: true,
        marksTerms: false,
        settingsPairWidth: nil,
        figureDecimals: 1
    )

    let chart = ChartStyle(
        height: 176,
        isSmooth: false,
        lineWidth: 1.8,
        fill: (top: 0.14, bottom: 0.14),
        peakOpacity: 0.22,
        fillsSecondSeries: false,
        gridFractions: [0, 0.25, 0.5, 0.75, 1],
        gridDash: [],
        hasVerticalGrid: true,
        valueAxis: .trailing,
        labelFont: .system(size: 10)
    )

    let table = TableStyle(
        rowHeight: 32,
        iconSize: 20,
        nameFont: .system(size: 13),
        figureFont: .system(size: 13),
        headerFont: .system(size: 11, weight: .semibold),
        rowRadius: 8,
        hasSeparators: true,
        shareWidth: 160,
        shareBarHeight: 6,
        shareScale: .absolute,
        sharePrecedesExtraFigures: true,
        quickCommandWidth: nil,
        ascendingSymbol: "chevron.up",
        descendingSymbol: "chevron.down",
        chevronSize: 9
    )

    let controls = ControlStyle(
        height: 24,
        horizontalPadding: 12,
        segmentInset: 2,
        font: .system(size: 12, weight: .medium),
        selectedFont: .system(size: 12, weight: .semibold),
        fill: .overlay(light: 0.065, dark: 0.11),
        selectedFill: Color(light: 0xFFFFFF, dark: 0x5E5E62),
        destructiveFill: Color(light: 0xFF383C, dark: 0xFF4245).opacity(0.13)
    )

    var menuBar: MenuBarStyle {
        MenuBarStyle(
            labelFont: .systemFont(ofSize: 10, weight: .semibold),
            valueFont: .monospacedDigitSystemFont(ofSize: 12, weight: .medium),
            compactLabelFont: .systemFont(ofSize: 7.5, weight: .bold),
            compactValueFont: .monospacedDigitSystemFont(ofSize: 11, weight: .semibold),
            bars: (count: 7, width: 3, gap: 1, radius: 0.8),
            alarm: .marked(NSColor(Color(light: 0xBE0A18, dark: 0xFF8A8C)))
        )
    }
}
