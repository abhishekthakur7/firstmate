public protocol AlertNotifier: Sendable {
    var responses: AsyncStream<AlertResponse> { get }

    func deliver(_ notice: AlertNotice) async
}
