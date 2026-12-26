nonisolated extension MascotRoutine {
    static let salute = MascotRoutine(
        arrivalDuration: 3.4, quietPeriod: 8,
        keyframes: [
            "armR.x": "0:24 .16:32 .46:43b 1.3:43 1.42:41 1.6:66 1.9:24",
            "armR.y": "0:-25 .16:-12 .46:-104b 1.3:-104 1.42:-107 1.58:-88 1.88:-23i 2:-25",
            "armR.bow": "0:6 .46:20 1.9:6",
            "cat.sy": "0:1 .16:.95 .46:1.05b 1.4:1.04 1.9:1 2.2:1.03 2.4:1",
            "head.y": "0:0 .16:4 .46:-6b 1.4:-4 2:0 2.24:-5 2.8:15i",
            "cat.y": "0:0 2.1:0 2.26:-5 2.8:50i",
            "nod": "0:0 .16:.4 .46:-.5b 1.4:-.4 1.9:0",
            "turn": "0:0",
            "armL.o": "0:1 2.36:1 2.46:0",
            "armR.o": "0:1 2.36:1 2.46:0",
            "armL.y": "0:-25",
            "mouse2.arm": "0:20 .85:20 1.1:-140b 1.75:-140 2:20",
            "mouse1.arm": "0:20 1.2:20 1.42:-140b 2:-140 2.25:20",
            "mouse2.s": "0:1 .85:1 .95:.9 1.1:1.05 1.2:1",
            "mouse1.s": "0:1 1.2:1 1.28:.9 1.42:1.05 1.54:1",
            "lid.L": "0:.84 .4:1 1.9:.84",
            "lid.R": "0:.84 .4:1 1.9:.84",
            "brow.o": "0:0 .36:0 .46:1 1.5:1 1.7:0",
            "brow.slant": "0:8",
            "brow.y": "0:3",
            "mouth.curve": "0:1 .4:.3 1.6:1",
            "earL.r": "0:0 .46:8b 2.5:8 2.9:-12 3.1:8b",
            "ear.s": "0:1 2.8:1 3.1:1.24b",
            "earR.r": "0:0 .46:-8b 2.5:-8 3:12 3.2:-8b",
            "boat.y": "0:0 .46:-2 .9:0 2.8:4 3.2:0",
            "tail.lean": "0:26 .46:12b 1.6:12 2.2:26",
        ]
    ) { pose, time, weight, liveliness, _ in
        let play = weight * liveliness, cycle = time.wrapped(to: 8)
        pose["boat.y"] += weight * 1.2 * time.swing(every: 4)
        pose["earR.r"] += play * 22 * cycle.swell(from: 3, to: 3.36, ramp: 0.12)
        pose["earL.r"] -= play * 16 * cycle.swell(from: 3.6, to: 3.9, ramp: 0.12)
        pose["tail.curl"] += weight * (6 + 12 * liveliness) * time.swing(every: 4)
        // Biscuit comes up, looks right and left, and ducks again.
        pose["cat.y"] -= play * 27 * cycle.swell(from: 5, to: 6.8, ramp: 0.3)
        pose["look.x"] += play * 6
            * (cycle.swell(from: 5.4, to: 5.9, ramp: 0.1) - cycle.swell(from: 6, to: 6.5, ramp: 0.1))
        pose.blink(weight * cycle.swell(from: 5.9, to: 6.06, ramp: 0.07))
    }
}
