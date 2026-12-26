import Foundation
import IOKit

/// Reads the controller that manages power, temperature and fans. This needs no privileges.
final class SystemManagementController {
    /// Byte offsets in the driver's 80-byte request, which it also fills in as its reply.
    private enum Offset {
        static let key = 0
        static let size = 28
        static let type = 32
        static let result = 40
        static let command = 42
        static let index = 44
        static let value = 48
        static let end = 80
    }

    private enum Command: UInt8 {
        case readValue = 5
        case keyAtIndex = 8
        case describeKey = 9
    }

    private static let requestSelector: UInt32 = 2
    private static let floatType: SMCKey = "flt "
    private static let signedType: SMCKey = "si16"
    private static let unsignedType: SMCKey = "ui16"
    private static let keyCount: SMCKey = "#KEY"

    private let connection: io_connect_t
    /// Never invalidated, because a Mac's keys do not change while it runs.
    private var types: [SMCKey: SMCKey] = [:]

    init?() {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }
        var connection: io_connect_t = 0
        guard IOServiceOpen(service, mach_task_self_, 0, &connection) == KERN_SUCCESS else { return nil }
        self.connection = connection
    }

    deinit {
        IOServiceClose(connection)
    }

    /// Takes about a tenth of a second.
    func keys() -> [SMCKey] {
        guard let reply = send(.readValue, key: Self.keyCount, size: 4) else { return [] }
        // The count is big-endian, unlike every other value read here.
        let count = UInt32(bigEndian: reply.loadUnaligned(fromByteOffset: Offset.value))
        return (0..<count).compactMap { index in
            send(.keyAtIndex, index: index).map { SMCKey(code: $0.loadUnaligned(fromByteOffset: Offset.key)) }
        }
    }

    /// `nil` if this Mac lacks the key or it does not hold a number. Apple silicon stores power, temperature
    /// and fan speed as floating-point numbers, and the battery's own figures as integers.
    func number(for key: SMCKey) -> Double? {
        switch type(of: key) {
        case Self.floatType:
            guard let bits = value(of: key, size: 4) else { return nil }
            let number = Double(Float(bitPattern: bits))
            return number.isFinite ? number : nil
        case Self.signedType:
            return value(of: key, size: 2).map { Double(Int16(truncatingIfNeeded: $0)) }
        case Self.unsignedType:
            return value(of: key, size: 2).map { Double(UInt16(truncatingIfNeeded: $0)) }
        default:
            return nil
        }
    }

    /// For quantities that read zero or less when there is nothing to measure.
    func positiveNumber(for key: SMCKey) -> Double? {
        number(for: key).flatMap { $0 > 0 ? $0 : nil }
    }

    private func value(of key: SMCKey, size: UInt32) -> UInt32? {
        send(.readValue, key: key, size: size)?.loadUnaligned(fromByteOffset: Offset.value)
    }

    private func type(of key: SMCKey) -> SMCKey? {
        if let known = types[key] { return known }
        guard let reply = send(.describeKey, key: key) else { return nil }
        let type = SMCKey(code: reply.loadUnaligned(fromByteOffset: Offset.type))
        types[key] = type
        return type
    }

    private func send(_ command: Command, key: SMCKey? = nil, size: UInt32 = 0, index: UInt32 = 0) -> [UInt8]? {
        var request = [UInt8](repeating: 0, count: Offset.end)
        request.withUnsafeMutableBytes { bytes in
            bytes.storeBytes(of: key?.code ?? 0, toByteOffset: Offset.key, as: UInt32.self)
            bytes.storeBytes(of: size, toByteOffset: Offset.size, as: UInt32.self)
            bytes[Offset.command] = command.rawValue
            bytes.storeBytes(of: index, toByteOffset: Offset.index, as: UInt32.self)
        }
        var reply = [UInt8](repeating: 0, count: Offset.end)
        var replySize = reply.count
        let status = IOConnectCallStructMethod(
            connection, Self.requestSelector, request, request.count, &reply, &replySize
        )
        return status == KERN_SUCCESS && reply[Offset.result] == 0 ? reply : nil
    }
}

extension [UInt8] {
    fileprivate func loadUnaligned(fromByteOffset offset: Int) -> UInt32 {
        withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: UInt32.self) }
    }
}
