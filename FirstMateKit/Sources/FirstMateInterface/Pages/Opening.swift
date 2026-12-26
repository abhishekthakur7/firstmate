import FirstMateDesign

typealias Opening = (title: String, detail: String, mascot: MascotState)

extension PageOpening {
    init(_ opening: Opening) {
        self.init(title: opening.title, detail: opening.detail, mascot: opening.mascot)
    }
}
