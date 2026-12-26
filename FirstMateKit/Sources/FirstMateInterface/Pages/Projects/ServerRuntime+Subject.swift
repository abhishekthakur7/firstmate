import FirstMateDesign
import FirstMateReadings

extension ServerRuntime? {
    var subject: Subject {
        switch self {
        case .node, .deno: .energy
        case .python: .network
        case .bun: .memory
        case .go, .elixir: .cpu
        case .ruby, .java: .sensors
        case .php, .dotnet: .gpu
        case .rust: .disk
        case nil: .app
        }
    }
}
