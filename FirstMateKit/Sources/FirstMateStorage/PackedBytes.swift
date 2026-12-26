/// A compact encoding for stored samples. Integers take one byte per seven bits, so small ones need one or two
/// bytes, and must not be negative. Floating-point numbers take four.
struct PackedBytes {
    private(set) var bytes: [UInt8] = []

    mutating func append(_ integer: Int) {
        var rest = UInt(integer)
        while rest > 0x7F {
            bytes.append(UInt8(rest & 0x7F) | 0x80)
            rest >>= 7
        }
        bytes.append(UInt8(rest))
    }

    mutating func append(_ float: Float) {
        withUnsafeBytes(of: float.bitPattern.littleEndian) { bytes.append(contentsOf: $0) }
    }

    struct Reader {
        private let buffer: UnsafeRawBufferPointer
        private var position = 0

        init(_ buffer: UnsafeRawBufferPointer) {
            self.buffer = buffer
        }

        var isAtEnd: Bool { position >= buffer.count }

        mutating func integer() -> Int? {
            var integer = 0
            var shift = 0
            while !isAtEnd, shift < Int.bitWidth - 7 {
                let byte = buffer[position]
                position += 1
                integer |= Int(byte & 0x7F) << shift
                if byte & 0x80 == 0 { return integer }
                shift += 7
            }
            return nil
        }

        mutating func float() -> Float? {
            guard position + 4 <= buffer.count else { return nil }
            defer { position += 4 }
            return Float(bitPattern: UInt32(littleEndian: buffer.loadUnaligned(fromByteOffset: position, as: UInt32.self)))
        }
    }
}
