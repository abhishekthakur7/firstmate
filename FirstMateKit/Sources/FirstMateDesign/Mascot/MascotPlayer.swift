import AppKit
import SwiftUI

/// Frames are drawn a clip at a time and handed to Core Animation, which shows each on time without waking the app.
/// Drawing every frame when it is due took five times the processor time, and a SwiftUI timeline would also lay out
/// the whole window for each.
struct MascotPlayer: NSViewRepresentable {
    let performance: MascotPerformance
    let isPaused: Bool

    func makeNSView(context: Context) -> MascotPlayerView {
        MascotPlayerView(performance: performance, isPaused: isPaused)
    }

    func updateNSView(_ view: MascotPlayerView, context: Context) {
        view.play(performance, isPaused: isPaused)
    }

    static func dismantleNSView(_ view: MascotPlayerView, coordinator: ()) {
        view.stop()
    }
}

final class MascotPlayerView: NSView {
    /// How many seconds before the end of a clip the next one is drawn.
    private static let leadTime = 0.1

    private var performance: MascotPerformance
    private var isPaused: Bool
    private var playback: Task<Void, Never>?
    private var clipCount = 0

    init(performance: MascotPerformance, isPaused: Bool) {
        self.performance = performance
        self.isPaused = isPaused
        super.init(frame: .zero)
        wantsLayer = true
        layerContentsRedrawPolicy = .never
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func play(_ performance: MascotPerformance, isPaused: Bool) {
        guard performance != self.performance || isPaused != self.isPaused else { return }
        self.performance = performance
        self.isPaused = isPaused
        restart()
    }

    func stop() {
        playback?.cancel()
        playback = nil
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        restart()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        restart()
    }

    override func setFrameSize(_ size: NSSize) {
        guard size != frame.size else { return }
        super.setFrameSize(size)
        restart()
    }

    private func restart() {
        stop()
        guard let window, bounds.width > 0 else { return }
        let size = bounds.width, scale = window.backingScaleFactor, performance = performance
        if isPaused || layer?.contents == nil {
            layer?.removeAllAnimations()
            layer?.contents = MascotClip.image(of: performance.pose(at: .now), size: size, scale: scale)
        }
        guard !isPaused else { return }
        playback = Task { [weak self] in
            var start = Date.now
            while !Task.isCancelled {
                let clip = await MascotClip.drawing(performance, from: start, size: size, scale: scale)
                guard !Task.isCancelled else { return }
                self?.show(clip)
                guard clip.ending == .continues else { return }
                start = max(clip.end, .now)
                try? await Task.sleep(for: .seconds(start.timeIntervalSinceNow - Self.leadTime))
            }
        }
    }

    private func show(_ clip: MascotClip) {
        guard let layer, let first = clip.frames.first, let last = clip.frames.last else { return }
        let duration = clip.end.timeIntervalSince(first.date)
        let animation = CAKeyframeAnimation(keyPath: "contents")
        animation.calculationMode = .discrete
        animation.values = clip.frames.map(\.image)
        animation.keyTimes = (clip.frames.map(\.date) + [clip.end]).map {
            NSNumber(value: $0.timeIntervalSince(first.date) / duration)
        }
        animation.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil) + first.date.timeIntervalSinceNow
        animation.duration = duration
        animation.repeatCount = clip.ending == .repeats ? .infinity : 1
        // The last frame stays until the next clip covers it.
        animation.fillMode = .forwards
        animation.isRemovedOnCompletion = false
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        // Two alternating keys, so that a clip replaces the one before last and the last stays underneath.
        layer.add(animation, forKey: "clip \(clipCount % 2)")
        layer.contents = last.image
        CATransaction.commit()
        clipCount += 1
    }
}
