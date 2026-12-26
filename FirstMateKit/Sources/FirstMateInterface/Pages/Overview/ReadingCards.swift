import FirstMateDesign
import FirstMateMonitoring
import FirstMateReadings
import SwiftUI

struct ReadingCards: View {
    @Environment(\.theme) private var theme
    let readings: OverviewReadings
    /// Read in advance for a picture, which is drawn before a view could load it.
    var gpuHistory: [HistoryPeriod: PeriodSummary] = [:]
    /// Nil in a picture, where nothing can be clicked.
    var show: ((ReadingID) -> Void)?

    private var voice: Voice { theme.voice }
    private var wording: OverviewWording { OverviewWording(voice: voice) }

    var body: some View {
        CardRow {
            card(.cpu, readings.cpu, summary: cpu)
            card(.memory, readings.memory, summary: memory)
            gpuCard
        }
        CardRow {
            card(.disk, readings.disk, summary: disk)
            card(.network, readings.network, summary: network)
            card(.energy, readings.energy, summary: energy)
        }
    }

    private func card<Value>(
        _ look: PageLook,
        _ live: LiveReading<Value>,
        summary: @escaping (ReadingSnapshot<Value>) -> ReadingCard.Summary
    ) -> some View {
        HeldWhileHidden { live.snapshot } content: { snapshot in
            card(look, of: Value.id, summary: snapshot.map(summary))
        }
    }

    private func card(
        _ look: PageLook,
        of reading: ReadingID,
        summary: ReadingCard.Summary?
    ) -> some View {
        ReadingCard(
            title: look.title,
            symbol: look.symbol,
            subject: look.subject,
            summary: summary ?? .init(figure: Figure("–"), verdict: wording.waiting)
        ) {
            show?(reading)
        }
    }

    private var gpuCard: some View {
        HeldWhileHidden { readings.gpu.snapshot } content: { snapshot in
            if let snapshot {
                HistorySummaryReader(over: .today, of: snapshot, startingWith: gpuHistory) { summary in
                    card(.gpu, of: GPUReading.id, summary: gpu(snapshot, today: summary(.today)))
                }
            } else {
                card(.gpu, of: GPUReading.id, summary: nil)
            }
        }
    }

    private func cpu(_ snapshot: ReadingSnapshot<CPUReading>) -> ReadingCard.Summary {
        let reading = snapshot.current, words = CPUWording(voice: voice)
        return ReadingCard.Summary(
            figure: Figure(percent: reading.load.total),
            verdict: wording.brief(words.remark(onLoad: reading.load.total)),
            alert: CPUVerdict(snapshot).isProblem ? voice.pick(plain: "Flat out", terse: "Overloaded") : nil,
            facts: [
                .init("User", reading.load.user.wholePercent),
                .init("System", reading.load.system.wholePercent),
                .init("Load", words.oneMinuteLoad(reading.loadAverage)),
            ],
            trend: snapshot.trend(of: [.cpuTotal], least: 20).sparkline(color: theme.palette.hue(of: .cpu))
        )
    }

    private func memory(_ snapshot: ReadingSnapshot<MemoryReading>) -> ReadingCard.Summary {
        let reading = snapshot.current, words = MemoryWording(voice: voice)
        let verdict = MemoryVerdict(snapshot), used = words.amount(reading.composition.used)
        return ReadingCard.Summary(
            figure: Figure(used.number, unit: words.usedUnit(used.unit, total: reading.composition.total)),
            verdict: wording.remark(on: verdict, pressure: reading.pressure),
            alert: verdict.isProblem
                ? voice.pick(plain: "Nearly full", terse: "Critical pressure")
                : nil,
            facts: wording.amounts([
                (words.appsLabel, reading.composition.apps),
                ("Wired", reading.composition.wired),
                ("Compressed", reading.composition.compressed),
            ]),
            trend: snapshot.trend(of: [.memoryUsed], least: 100).sparkline(color: theme.palette.hue(of: .memory))
        )
    }

    private func gpu(_ snapshot: ReadingSnapshot<GPUReading>, today: PeriodSummary) -> ReadingCard.Summary {
        let reading = snapshot.current, words = GPUWording(voice: voice)
        return ReadingCard.Summary(
            figure: reading.load.map { Figure(percent: $0) } ?? Figure("–"),
            verdict: reading.load.map { wording.brief(words.remark(onLoad: $0)) }
                ?? voice.pick(plain: "macOS did not say.", terse: "Not reported"),
            alert: GPUVerdict(snapshot).isProblem ? voice.pick(plain: "Flat out", terse: "Overloaded") : nil,
            facts: [
                .init("Memory", reading.memory.map(words.bytes) ?? "–"),
                .init(
                    "Avg " + today.coverage.title(in: voice).lowercasedFirst,
                    today.series[.gpuLoad]?.average.wholePercent ?? "–"
                ),
            ],
            trend: snapshot.trend(of: [.gpuLoad], least: 20).sparkline(color: theme.palette.hue(of: .gpu))
        )
    }

    private func disk(_ snapshot: ReadingSnapshot<DiskReading>) -> ReadingCard.Summary {
        let reading = snapshot.current, words = DiskWording(voice: voice)
        let verdict = DiskVerdict(snapshot)
        let free = reading.startupVolume.map { words.size($0.free) }
        return ReadingCard.Summary(
            figure: Figure(free?.number ?? "–", unit: free.map { " \($0.unit) free" } ?? ""),
            verdict: wording.remark(on: verdict.space),
            alert: verdict.space.isProblem ? "Nearly full" : nil,
            facts: [
                .init(words.readingLabel, reading.activity.map { ByteText.rate($0.rate.reading).text } ?? "–"),
                .init(words.writingLabel, reading.activity.map { ByteText.rate($0.rate.writing).text } ?? "–"),
            ],
            trend: snapshot.trend(of: [.diskReading, .diskWriting], least: DiskChart.lowestCeiling).sparkline(color: theme.palette.hue(of: .disk))
        )
    }

    private func network(_ snapshot: ReadingSnapshot<NetworkReading>) -> ReadingCard.Summary {
        let reading = snapshot.current, words = NetworkWording(voice: voice)
        let verdict = NetworkVerdict(snapshot)
        let down = ByteText.rate(reading.speed.down)
        return ReadingCard.Summary(
            figure: Figure(
                voice.pick(plain: "↓ \(down.number)", terse: down.number),
                unit: voice.pick(plain: " \(down.unit)", terse: " \(down.unit) down")
            ),
            verdict: wording.brief(words.opening(for: verdict).title),
            facts: [
                .init(words.upLabel, ByteText.rate(reading.speed.up).text),
                .init("Through", reading.connection.map { $0.wiFi == nil ? $0.interfaceName : "Wi-Fi" } ?? "–"),
            ],
            trend: snapshot.trend(of: [.networkDown], least: NetworkChart.lowestCeiling).sparkline(color: theme.palette.hue(of: .network))
        )
    }

    private func energy(_ snapshot: ReadingSnapshot<EnergyReading>) -> ReadingCard.Summary {
        let reading = snapshot.current, words = EnergyWording(voice: voice)
        let power = reading.powerDraw.map(words.number)
        let verdict = EnergyVerdict(snapshot)
        let trend = reading.powerDraw == nil
            ? snapshot.trend(of: [.batteryLevel], least: 100)
            : snapshot.trend(of: [.powerDraw], least: EnergyChart.lowestCeiling)
        let sparkline = trend.sparkline(color: theme.palette.hue(of: .energy))
        guard let battery = reading.battery else {
            return ReadingCard.Summary(
                figure: Figure(power ?? "–", unit: power == nil ? "" : " W"),
                verdict: wording.brief(words.opening(for: verdict).title),
                facts: [.init("Source", reading.source.map(words.sourceName) ?? "–")],
                trend: sparkline
            )
        }
        return ReadingCard.Summary(
            figure: Figure(percent: battery.charge),
            verdict: wording.remark(on: battery),
            alert: verdict.situation.isProblem ? voice.pick(plain: "Low", terse: "Running low") : nil,
            facts: [
                .init(voice.pick(plain: "Drawing", terse: "Power"), reading.powerDraw.map(words.watts) ?? "–"),
                .init("Health", battery.health?.maximumCapacity?.wholePercent ?? "–"),
            ],
            trend: sparkline
        )
    }
}
