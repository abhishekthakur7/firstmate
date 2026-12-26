nonisolated extension MascotRoutine {
    static let hot = MascotRoutine(
        arrivalDuration: 4.2, stillTime: 5.4, quietPeriod: 16,
        keyframes: [
            "lid.slant": "0:.15 .5:.6 1.8:.95 2.7:.95 2.78:.1 3.3:.1 3.6:.95",
            "sky.hot": "0:0 .9:1",
            "disc.s": "0:1 .5:.96 1.1:1.02b",
            "rays.o": "0:0 .6:0 1.1:1",
            "sea.speed": "0:7 1:3",
            "sea.amplitude": "0:1 1:.45",
            "heat": "0:0 1:0 1.8:1",
            "peak.o": "0:1 1.2:1 1.5:0",
            "look.x": "0:0 .14:3 1:3 1.2:0 2.1:0 2.2:-6 2.72:-6 2.8:1x 3.2:1 3.4:0",
            "look.y": "0:0 .14:-7 1:-7 1.2:0 2.1:0 2.2:6 2.72:6 2.8:0x",
            "turn": "0:0 .4:.2 1.05:.2 1.35:-.1 2.12:-.1 2.4:-.6 2.7:-.6 2.86:.12 3.3:.12 3.7:0",
            "nod": "0:0 .4:-.8 1.05:-.8 1.4:.5 1.75:.1 2.12:.1 2.4:.6 2.7:.6 2.86:-.2 3.3:-.2 3.6:.25",
            "armR.x": "0:24 .3:28 .62:20b .8:32 1.02:-8 1.35:34 1.75:54",
            "armR.y": "0:-25 .3:-18 .62:-116b .8:-119 1.02:-117 1.35:-40 1.7:4b",
            "armR.bow": "0:6 .6:18 1.4:4",
            "armL.x": "0:-24 1.4:-24 1.85:-54 2.3:-56 2.5:-60 2.72:-60 2.84:-48b 2.93:-56 3.02:-47 3.11:-55 3.2:-49 3.5:-54",
            "armL.y": "0:-25 1.4:-25 1.8:4b 2.12:4 2.26:-8 2.5:19 2.72:19 2.84:-44b 3.2:-44 3.52:6i 3.62:5",
            "armL.bow": "0:-6 1.8:-4",
            "cat.r": "0:0 1.05:0 1.3:-6 1.55:3 2:0",
            "cat.y": "0:0 1.05:0 1.3:-4 1.72:26i",
            "cat.sy": "0:1 1.3:1.05 1.72:.92",
            "head.y": "0:0 1.05:0 1.3:-5 1.72:16i 2.66:16 2.8:-2b 3.2:-2 3.5:17i",
            "head.r": "0:0 .4:-6 1.05:-6 1.3:6 1.72:-4 2.2:-6 2.7:-6 2.84:3 3.2:3 3.5:-5",
            "head.sy": "0:1 1.7:1 1.8:.78 2.06:.95 2.7:.95 2.84:1.05 3.1:1 3.48:1 3.58:.8 3.84:.95",
            "head.sx": "0:1 1.7:1 1.8:1.13 2.06:1.04 2.84:.97 3.48:1 3.58:1.12 3.84:1.04",
            "head.inFront": "0:0 1.42:0 1.44:1x",
            "earL.r": "0:0 1.05:0 1.9:-42b 2.66:-42 2.82:4b 3.2:4 3.7:-42b",
            "earR.r": "0:0 1.05:0 1.95:42b 2.66:42 2.82:-4b 3.2:-4 3.7:42b",
            "lid.L": "0:.86 .3:.45 1.1:.45 1.7:.4 2.12:.4 2.3:.62 2.68:.62 2.76:1.04 3.25:1.04 3.56:.36 3.9:.44",
            "lid.R": "0:.86 .3:.45 1.1:.45 1.7:.4 2.12:.4 2.3:.62 2.68:.62 2.76:1.04 3.25:1.04 3.56:.36 3.9:.44",
            "pupil": "0:1 2.7:1 2.76:.46 3.2:.46 3.5:1",
            "eye.s": "0:1 2.7:1 2.78:1.16b 3.2:1.16 3.5:1",
            "brow.o": "0:0 2.7:0 2.76:1 3.3:1 3.5:0",
            "brow.slant": "0:-14",
            "brow.y": "0:0 2.8:5b",
            "mouth.curve": "0:1 .4:.3 1.6:-.3",
            "mouth.open": "0:0 1.5:0 1.7:1",
            "mouth.height": "0:.1 1.5:.1 1.75:.62 2.7:.62 2.78:.15 3.25:.15 3.55:.66",
            "mouth.width": "0:.9 2.7:.9 2.78:.5 3.25:.5 3.55:.9",
            "tongue": "0:0 1.75:0 2:1b 2.68:1 2.78:0 3.35:0 3.6:1b",
            "blush": "0:.55 1.2:1",
            "whiskers": "0:0 1.7:0 2:10 2.7:10 2.84:-10b 3.2:-10 3.6:10b",
            "tail.lean": "0:26 1.4:22 2.1:66 2.7:66 2.86:40b 3.2:44 3.8:66",
            "tail.curl": "0:46 1.4:46 2.2:60",
            "tail.length": "0:1 2.1:.8",
            "splash2.x": "0:62",
            "splash2.progress": "0:0 2.74:0 3.4:1l",
            "parasol.s": "0:0 1.9:0 2.3:1b",
            "mouse2.sunglasses": "0:0 1.6:0 1.9:1b",
            "mouse2.r": "0:0 1.9:0 2.3:13b",
            "mouse1.o": "0:1 1:1 1.35:0",
            "mouse1.y": "0:-27 .9:-27 1.35:6",
            "boat.r": "0:0 1.6:0 1.84:2.4 2.2:0 2.8:0 2.95:-2 3.5:-.4 3.7:1.4 4.1:0",
            "boat.y": "0:0 1.7:0 1.84:4 2.2:2",
        ]
    ) { pose, time, weight, liveliness, playTime in
        let play = weight * liveliness, cycle = time.wrapped(to: 8)
        let panting = time.swing(every: 1.6) * liveliness + time.swing(every: 3.2) * (1 - liveliness)
        pose["disc.s"] += play * 0.022 * time.swing(every: 8)
        pose["rays.r"] += play * 3 * time.swing(every: 8)
        pose["heat.phase"] = playTime / 4
        pose["heat"] *= liveliness
        pose["mouth.height"] += weight * 0.14 * panting
        pose["head.sy"] += weight * 0.012 * panting
        pose["head.y"] -= weight * 0.5 * panting
        pose.bob(weight, at: time, every: 8, rise: 0.8, tilt: 0.5)
        pose["sweat"] = liveliness > 0.5 && time > 0 ? (time.wrapped(to: 4) / 2.2).clamped(to: 0...1) : 0
        // Biscuit reaches for the water.
        let reach = cycle.swell(from: 4.6, to: 7, ramp: 0.5)
        pose["look.x"] -= play * 6 * cycle.swell(from: 4.2, to: 7.2, ramp: 0.12)
        pose["turn"] -= play * 0.4 * cycle.swell(from: 4.4, to: 7.3, ramp: 0.4)
        pose["armL.y"] += play * (9 * reach - 4 * cycle.swell(from: 4.5, to: 5, ramp: 0.2))
        pose["lid.L"] += play * 0.22 * reach
        pose["lid.R"] += play * 0.22 * reach
        pose["tail.curl"] += play * 6 * time.swing(every: 4)
        pose["earL.r"] += play * 10 * cycle.swell(from: 2, to: 2.3, ramp: 0.12)
        pose.blink(weight * cycle.swell(from: 1.4, to: 2.3, ramp: 0.35))
    }
}
