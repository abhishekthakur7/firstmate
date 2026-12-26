extension String {
    init(nullTerminated bytes: some Collection<UInt8>) {
        self.init(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
    }
}
