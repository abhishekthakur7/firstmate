import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

extension PageLook {
    static let sensors = PageLook(title: "Sensors", symbol: "thermometer.medium", subject: .sensors)
}

extension Page {
    public static func sensors(_ live: LiveReading<SensorReading>, processor: LiveReading<CPUReading>) -> Page {
        Page(
            id: SensorReading.id.rawValue,
            look: .sensors,
            subtitle: { SensorWording(voice: $0).subtitle },
            placement: .thisMac,
            value: { live.snapshot?.current.processor.map(SensorWording(voice: .terse).temperature) },
            glance: .sensors(live),
            listsApps: false
        ) {
            LiveContent(live: live) { SensorsPage(snapshot: $0, processor: processor) }
        }
    }
}

struct SensorsPage: View {
    @Environment(\.theme) private var theme
    let snapshot: ReadingSnapshot<SensorReading>
    let processor: LiveReading<CPUReading>

    var body: some View {
        let reading = snapshot.current
        let wording = SensorWording(voice: theme.voice)
        let verdict = SensorVerdict(snapshot)
        PageLayout {
            PageOpening(wording.opening(for: verdict, in: reading))
            SensorCards(reading: reading, verdict: verdict, wording: wording)
            SensorChart(snapshot: snapshot, processor: processor, wording: wording)
        }
    }
}
