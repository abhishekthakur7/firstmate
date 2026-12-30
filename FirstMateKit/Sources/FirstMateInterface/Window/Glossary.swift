/// The keys are the labels exactly as the pages write them, so a term that is worded differently in the two voices
/// is listed under both.
enum Glossary {
    static let definitions: [String: String] = [
        "Load": load,
        "Load average": load,
        "Your apps": user,
        "User": user,
        "System": "Work macOS does itself, often on behalf of your apps.",
        "Processor": processor,
        "% CPU": processor,
        "CPU time": "How long the processor has worked on this, with the time on every core added up.",
        "Threads": "Strands of work that can run side by side.",

        "Pressure": "How hard macOS is working to find room in memory.",
        "Wired": "Memory the system must keep and cannot move.",
        "Compressed": "Memory squeezed smaller to make room.",
        "Reserved": "Memory set aside for the hardware, which apps never get.",
        "Cached": cached,
        "Cached files": cached,
        "Swap": "Memory moved to storage for now, to make room.",

        "Purgeable": purgeable,
        "Clears itself": purgeable,

        "DNS": "The servers that turn names such as apple.com into addresses.",
        "IPv6": "This Mac’s address in the newer, longer format.",

        "Cycles": cycles,
        "Charge cycles": cycles,
    ]

    private static let load =
        "How many jobs were running or waiting for the processor, on average. A single figure covers the last minute, "
            + "and three cover the last 1, 5 and 15 minutes."
    private static let user = "Work done by apps and the tools they start."
    private static let processor = "Share of one core. An app that keeps several cores busy goes past 100%."
    private static let cached = "Files kept close at hand. macOS gives the room back when an app needs it."
    private static let purgeable = "Room macOS clears by itself when something needs it. It counts as free."
    private static let cycles =
        "One cycle is a full battery’s worth of charge used up, even if that takes several days."
}
