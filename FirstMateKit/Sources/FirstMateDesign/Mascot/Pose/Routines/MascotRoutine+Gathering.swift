import Foundation

nonisolated extension MascotRoutine {
    static let gathering = MascotRoutine(
        arrivalDuration: 3.8, stillTime: 5.52,
        // The loop stops while a mouse stands on the pier.
        livelyDuration: 19.64, quietPeriod: 12,
        keyframes: [
            "sky.fog": "0:0 .4:1",
            "fog": "0:0 .4:1",
            "boat.x": "0:0 .6:-18",
            "pier.o": "0:0 .2:1",
            "pier.x": "0:3 .6:0o",
            "mouse1.o": "0:1 .3:1 .4:0",
            "mouse1.y": "0:-27 .36:6i",
            "mouse2.o": "0:1 .3:1 .4:0",
            "mouse2.y": "0:-27 .36:6i",
            "hoppers.o": "0:0 .8:0 .9:1",
            "hoppers.phase": "0:.72 .9:.8 3.4:.9 3.8:1l",
            "peak.o": "0:1",
            "cat.sy": "0:1 .5:.96 .85:1.03 1.2:1",
            "armL.x": "0:-24 .46:-20 .84:-50b",
            "armL.y": "0:-25 .46:-16 .84:-62b 1.3:-64 1.52:-50i 1.7:-53b",
            "armL.bow": "0:-6 .8:-14",
            "list.o": "0:0 .5:0 .6:1",
            "list.s": "0:.1 1.04:.1 1.52:1.14i 1.74:.95 1.95:1",
            "splash2.x": "0:52",
            "splash2.progress": "0:0 1.5:0 2.2:1l",
            "armR.x": "0:24 2.3:24 2.44:30 2.72:-34b 3:-36",
            "armR.y": "0:-25 2.3:-25 2.44:-20 2.72:-46b 3.1:-24",
            "armR.bow": "0:6 2.3:6 2.7:20",
            "pencil": "0:0 2.36:0 2.46:1",
            "head.y": "0:0 .46:3 .84:-4b 1.3:0",
            "look.x": "0:0 .3:5 .5:5 .62:-5 1.98:-5 2.08:0x 2.5:0 2.6:-5",
            "look.y": "0:0 .6:0 .96:0 1.44:7 1.9:7 2.08:0x 2.5:0 2.62:6",
            "turn": "0:0 .4:.3 .6:0 .96:-.45 1.95:-.5 2.16:0 2.5:0 2.8:-.35",
            "nod": "0:0 .9:-.2 1.5:.9 1.95:.9 2.16:0 2.5:0 2.8:.5",
            "head.r": "0:0 .84:-5 1.95:-7 2.16:0 2.5:0 2.8:-4",
            "lid.L": "0:.86 .8:.9 1.44:1.04 1.94:1.04 2.02:.05 2.12:1 2.2:.05 2.32:.9 3.8:.88",
            "lid.R": "0:.86 .8:.9 1.44:1.04 1.94:1.04 2.02:.05 2.12:1 2.2:.05 2.32:.9 3.8:.88",
            "brow.o": "0:0 1.4:0 1.5:1 2.7:1 2.9:0",
            "brow.y": "0:0 1.5:5b 2.4:4 2.8:0",
            "brow.slant": "0:0",
            "mouth.curve": "0:1 1.44:1 1.54:-.2 2.5:-.2 2.8:.7",
            "earL.r": "0:0 .6:8b 1.6:8 1.9:-12 2.5:-6 2.9:3",
            "earR.r": "0:0 .6:-8b 1.6:-8 1.9:12 2.5:6 2.9:-3",
            "tail.lean": "0:26",
            "tail.curl": "0:46 1.5:46 1.7:80b 2.6:46",
        ]
    ) { pose, time, weight, _, playTime in
        let rollCall = playTime.wrapped(to: 4) / 4
        if time >= 0 { pose["hoppers.phase"] = rollCall }
        // A mouse hops aboard every two seconds. Biscuit looks up, follows it, and the boat dips as it lands.
        if time > -1 {
            for mouse in [0, 0.5] {
                let hop = (rollCall + mouse).wrapped(to: 1)
                let look = weight * hop.swell(from: 0.4, to: 0.72, ramp: 0.08)
                let follow = weight * hop.swell(from: 0.44, to: 0.76, ramp: 0.09)
                let dip = weight * hop.swell(from: 0.71, to: 0.94, ramp: 0.06)
                pose["look.y"] -= 7 * look
                pose["look.x"] += 9 * look
                pose["turn"] += 0.6 * follow
                pose["nod"] -= 0.5 * follow
                pose["boat.y"] += 3 * dip
                pose["boat.r"] -= 1.4 * dip
                pose["tail.curl"] += weight * 14 * hop.swell(from: 0.72, to: 1, ramp: 0.1)
            }
        }
        if time > 0 {
            let tick = playTime.wrapped(to: 2) / 2, drawn = (tick - 0.62).clamped(to: 0...1)
            pose["armR.x"] += weight * (
                3 * sin((drawn / 0.26).clamped(to: 0...1) * .pi) + 4 * tick.swell(from: 0.72, to: 0.92, ramp: 0.08)
            )
            pose["armR.y"] += weight * (
                5 * tick.swell(from: 0.6, to: 0.74, ramp: 0.05) - 9 * tick.swell(from: 0.74, to: 0.94, ramp: 0.07)
            )
            pose["tick"] = (drawn / 0.2).clamped(to: 0...1)
            pose["list.scroll"] = (playTime / 2).rounded(.down) + tick.rise(from: 0.9, to: 1)
        }
        pose["fog.x"] = playTime.swing(every: 8)
        pose["tail.curl"] += weight * 8 * playTime.swing(every: 4)
        pose.bob(weight, at: time, every: 6, rise: 1, tilt: 0.6)
        pose.breathe(weight, at: time, every: 4)
        pose.blink(weight * time.wrapped(to: 4).swell(from: 0.5, to: 0.76, ramp: 0.1))
    }
}
