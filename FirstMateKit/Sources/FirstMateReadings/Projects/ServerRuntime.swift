import Foundation

public enum ServerRuntime: String, Sendable {
    case node, bun, deno, python, ruby, php, java, dotnet, elixir, go, rust

    init?(executablePath path: String) {
        let program = path.fileName.lowercased()
        // Leaves out the version in names such as "python3.13" and "php8.4".
        switch program.prefix(while: \.isLetter) {
        case "node": self = .node
        case "bun": self = .bun
        case "deno": self = .deno
        case "python": self = .python
        case "ruby": self = .ruby
        case "php": self = .php
        case "java": self = .java
        case "dotnet": self = .dotnet
        case "beam": self = .elixir
        // A compiled program can have any name, but Go and Cargo build theirs in recognisable folders.
        case _ where path.contains("/go-build"): self = .go
        case _ where path.contains("/target/debug/") || path.contains("/target/release/"): self = .rust
        default: return nil
        }
    }
}
