extension UsageTable.Row {
    func spokenValue(
        badge: String?, figures: [String], isOpen: Bool, columns: [UsageTable.Column], decimals: Int
    ) -> String {
        ([isOpen ? "Expanded" : "Collapsed", badge, note].compactMap(\.self) + columns.spoken(figures) + [
            "Share \(ShareCell.text(share, decimals: decimals))", "Processes \(count)",
        ]).joined(separator: ", ")
    }
}

extension UsageTable.ProcessRow {
    func spokenValue(columns: [UsageTable.Column], decimals: Int) -> String {
        ([badge, note, number.map { "PID \($0)" }].compactMap(\.self) + columns.spoken(figures) + [
            "Share \(ShareCell.text(share, decimals: decimals))",
        ]).joined(separator: ", ")
    }
}

private extension [UsageTable.Column] {
    func spoken(_ figures: [String]) -> [String] {
        zip(self, figures).filter { !$1.isEmpty }.map { "\($0.header.title) \($1)" }
    }
}
