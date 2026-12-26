import FirstMateDesign

extension Voice {
    var nowTitle: String { pick(plain: "Right now", terse: "Now") }
    var topAppTitle: String { pick(plain: "Using the most", terse: "Top app") }
    var processorColumn: String { pick(plain: "Processor", terse: "% CPU") }

    func processCount(_ count: Int) -> String {
        count == 1 ? "1 process" : "\(count.formatted()) processes"
    }

    func range(average: String, peak: String) -> String {
        pick(plain: "average \(average), peak \(peak)", terse: "avg \(average), peak \(peak)")
    }
}
