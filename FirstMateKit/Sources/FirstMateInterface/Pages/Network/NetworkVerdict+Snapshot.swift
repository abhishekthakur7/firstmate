import FirstMateMonitoring
import FirstMateReadings

extension NetworkVerdict {
    init(_ snapshot: ReadingSnapshot<NetworkReading>) {
        self.init(recent: snapshot.recent, isConnected: snapshot.current.connection != nil)
    }
}
