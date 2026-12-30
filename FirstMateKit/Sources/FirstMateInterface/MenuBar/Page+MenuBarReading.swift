import FirstMateDesign

extension Page {
    func menuBarReading(in voice: Voice) -> MenuBarReading? {
        guard let glance else { return nil }
        let label = glance.label, figure = glance.menuBar(voice)
        let missing = "–", value = figure?.value ?? missing
        return MenuBarReading(
            id: id,
            label: label.short,
            spokenText: "\(label.name) \(value == missing ? "not available" : figure?.spokenValue ?? value)",
            value: value,
            showsLabelBesideValue: label.isShownBesideValue || figure == nil,
            compactValue: figure?.compactValue,
            widestValue: label.widestValue,
            widestCompactValue: label.widestCompactValue,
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
