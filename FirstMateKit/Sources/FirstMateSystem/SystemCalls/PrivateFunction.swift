import Darwin

/// Looks up system functions that the public headers leave out. A later macOS may drop any of them, so
/// callers need an answer for when one is missing.
enum PrivateFunction {
    /// `RTLD_DEFAULT`, which Swift does not import: searches every library already loaded.
    nonisolated(unsafe) private static let loadedLibraries = UnsafeMutableRawPointer(bitPattern: -2)

    /// `Function` must be the `@convention(c)` type of the function called `name`.
    static func named<Function>(_ name: String) -> Function? {
        dlsym(loadedLibraries, name).map { unsafeBitCast($0, to: Function.self) }
    }

    static func named<Function>(_ name: String, inLibraryAt path: String) -> Function? {
        dlsym(dlopen(path, RTLD_LAZY), name).map { unsafeBitCast($0, to: Function.self) }
    }
}
