import FirstMateDesign

extension Page {
    func menuBarReading(in voice: Voice) -> MenuBarReading? {
        guard let glance else { return nil }
        let figure = glance.menuBar(voice)
        return MenuBarReading(
            id: id,
            label: glance.label.short,
            value: figure?.value ?? "–",
            showsLabelBesideValue: glance.label.isShownBesideValue || figure == nil,
            compactValue: figure?.compactValue,
            widestValue: glance.label.widestValue,
            widestCompactValue: glance.label.widestCompactValue,
            levels: figure?.trend.levels.suffix(8) ?? [],
            isProblem: figure?.isProblem ?? false
        )
    }
}

extension [Page] {
    func menuBarReadings(chosenIn preferences: MenuBarPreferences, voice: Voice) -> [MenuBarReading] {
        filter { preferences.shows($0.id) }.compactMap { $0.menuBarReading(in: voice) }
    }
}
