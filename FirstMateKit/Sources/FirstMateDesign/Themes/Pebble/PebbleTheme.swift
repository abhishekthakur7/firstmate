import SwiftUI

struct PebbleTheme: Theme {
    let id = "pebble"
    let name = "Pebble"
    let voice = Voice.plain

    let palette = Palette(
        page: Color(light: 0xFAF5EC, dark: 0x2B2725),
        sidebar: Color(light: 0xF0E8DB, dark: 0x231F1E),
        card: Color(light: 0xFFFDF9, dark: 0x37322F),
        well: Color(light: 0xF3EBDE, dark: 0x2F2A28),
        line: Color(light: 0xE9DFCF, dark: 0x463F3A, increasedContrast: (light: 0xB5A68F, dark: 0x776C64)),
        track: Color(light: 0xE8DECD, dark: 0x4A433E),
        ink: Color(light: 0x263340, dark: 0xF5ECDF),
        secondaryInk: Color(light: 0x56616B, dark: 0xC9BFB2, increasedContrast: (light: 0x3F4A54, dark: 0xDDD5CA)),
        tertiaryInk: Color(light: 0x62676B, dark: 0xADA398, increasedContrast: (light: 0x4C5155, dark: 0xD2C9BE)),
        action: Color(light: 0x1F7770, dark: 0x7ECCC2),
        actionInk: Color(light: 0xFFFFFF, dark: 0x12302D),
        selectedRow: Color(light: 0x1F7770, dark: 0x7ECCC2),
        selectedRowInk: Color(light: 0xFFFFFF, dark: 0x12302D),
        problem: Color(light: 0xA8411F, dark: 0xF2A084),
        highlight: Color(light: 0xF6DDA6, dark: 0x6B5530),
        selection: Color(light: 0xFFFDF9, dark: 0x443D39),
        secondSeries: Color(light: 0xC97B3C, dark: 0xD98E50),
        secondGroup: Color(light: 0x5B7694, dark: 0x3F8A81),
        subjects: Palette.SubjectHues(
            cpu: Color(light: 0x1F9488, dark: 0x45B3A6),
            memory: Color(light: 0xC97B3C, dark: 0xD98E50),
            disk: Color(light: 0x51719F, dark: 0x7E9CCB),
            network: Color(light: 0x2E84B5, dark: 0x4FA3D1),
            gpu: Color(light: 0x7D66B5, dark: 0xA08BD6),
            energy: Color(light: 0x5E9150, dark: 0x7FB26F),
            sensors: Color(light: 0xC2603F, dark: 0xDB7F5F),
            sound: Color(light: 0xB85F7E, dark: 0xD37F9D),
            projects: Color(light: 0x8F7A3E, dark: 0xB9A25C),
            overview: Color(light: 0x5B7694, dark: 0x8FA9C6),
            app: Color(light: 0x5B7694, dark: 0x8FA9C6)
        )
    )

    let typography = Typography(
        opening: .system(size: 27, weight: .semibold, design: .rounded),
        openingDetail: .system(size: 15),
        sectionTitle: .system(size: 17, weight: .semibold, design: .rounded),
        cardTitle: .system(size: 14, weight: .semibold),
        figure: .system(size: 30, weight: .semibold, design: .rounded),
        percentSign: .system(size: 30, weight: .semibold, design: .rounded),
        figureUnit: .system(size: 16, weight: .semibold, design: .rounded),
        body: .system(size: 14),
        emphasis: .system(size: 14, weight: .semibold),
        label: .system(size: 13),
        labelValue: .system(size: 13, weight: .semibold),
        caption: .system(size: 12.5)
    )

    let metrics = Metrics(
        pagePadding: EdgeInsets(top: 4, leading: 24, bottom: 24, trailing: 24),
        cardSpacing: 14,
        cardRadius: 22,
        cardPadding: EdgeInsets(top: 16, leading: 18, bottom: 16, trailing: 18),
        coreBarRadius: 7,
        coreBarSpacing: 5,
        marksCoreGroups: false,
        marksTerms: true,
        settingsPairWidth: 780,
        figureDecimals: 0
    )

    let chart = ChartStyle(
        height: 160,
        isSmooth: true,
        lineWidth: 2.4,
        fill: (top: 0.3, bottom: 0.02),
        peakOpacity: 0.18,
        fillsSecondSeries: true,
        gridFractions: [0, 0.5, 1],
        gridDash: [1, 6],
        hasVerticalGrid: false,
        valueAxis: .leading,
        labelFont: .system(size: 12)
    )

    let table = TableStyle(
        rowHeight: 38,
        iconSize: 25,
        nameFont: .system(size: 13.5, weight: .semibold),
        figureFont: .system(size: 13.5),
        headerFont: .system(size: 12.5, weight: .medium),
        rowRadius: 14,
        hasSeparators: false,
        shareWidth: 168,
        shareBarHeight: 8,
        shareScale: .relativeToLargest,
        sharePrecedesExtraFigures: false,
        quickCommandWidth: 24,
        ascendingSymbol: "arrow.up",
        descendingSymbol: "arrow.down",
        chevronSize: 11
    )

    let controls = ControlStyle(
        height: 28,
        horizontalPadding: 13,
        segmentInset: 3,
        font: .system(size: 12.5, weight: .medium),
        selectedFont: .system(size: 12.5, weight: .semibold),
        fill: Color(light: 0xF3EBDE, dark: 0x453E3A),
        selectedFill: Color(light: 0xFFFDF9, dark: 0x5F5750),
        destructiveFill: Color(light: 0xF3EBDE, dark: 0x453E3A)
    )

    var menuBar: MenuBarStyle {
        MenuBarStyle(
            labelFont: .systemFont(ofSize: 13, weight: .medium),
            valueFont: .monospacedDigitSystemFont(ofSize: 13, weight: .medium),
            compactLabelFont: .systemFont(ofSize: 8, weight: .medium),
            compactValueFont: .monospacedDigitSystemFont(ofSize: 11.5, weight: .semibold),
            bars: (count: 5, width: 4, gap: 1.4, radius: 1.6),
            alarm: .pill(fill: NSColor(Color(light: 0xA8411F, dark: 0xA8411F)), ink: .white)
        )
    }
}
