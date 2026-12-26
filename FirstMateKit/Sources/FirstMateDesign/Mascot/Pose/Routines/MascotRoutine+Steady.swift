nonisolated extension MascotRoutine {
    static let steady = MascotRoutine(
        arrivalDuration: 3.8, stillTime: 4.6, quietPeriod: 12,
        keyframes: [
            "lid.slant": "0:.15",
            "cat.sy": "0:1 .22:.95 .5:1.03 .75:1 2.72:1 2.86:.965 3.05:1",
            "cat.sx": "0:1 .22:1.03 .5:.985 .75:1",
            "armR.x": "0:24 .22:29 .52:47o 1.02:47 1.8:52 2.18:52 2.5:28s 2.62:24",
            "armR.y": "0:-25 .22:-14 .52:-94b 1.02:-90 1.8:-75 2.18:-75 2.34:-80 2.6:-23i 2.7:-25",
            "armR.bow": "0:6 .5:16 2.2:16 2.6:6",
            "telescope.o": "0:0 .24:0 .3:1 2.36:1 2.46:0",
            "telescope.x": "0:.15 .66:.15 .8:1b 2.16:1 2.28:.15i",
            "telescope.r": "0:46 .24:46 .52:-15b .74:-15 .82:-19 .94:-13 1.06:-13 1.84:13 2.2:13 2.44:48i",
            "lid.L": "0:.86 .42:.86 .54:.06 2.24:.06 2.4:1.02 2.62:.84 3.05:.84 3.24:.05 3.4:.05 3.72:.84",
            "lid.R": "0:.86 .3:1 2.3:1 2.62:.84 3.05:.84 3.24:.05 3.4:.05 3.72:.84",
            "turn": "0:0 .22:-.12 .56:.25 1.06:.1 1.84:.75 2.2:.75 2.6:0",
            "nod": "0:0 .22:.4 .54:-.35 1.06:-.3 1.84:.25 2.24:.25 2.6:0 2.84:.85 3.1:0",
            "head.r": "0:0 .22:3 .56:-7b 1.06:-6 1.84:6 2.2:6 2.6:0b",
            "head.x": "0:0 .56:-3 .82:-5 1.06:-2 1.84:5 2.2:5 2.6:0",
            "head.y": "0:0 .22:4 .52:-4b 2.2:-2 2.6:0 2.84:5 3.06:0b",
            "look.x": "0:0 .16:5 .5:4 2.3:4 2.42:0",
            "look.y": "0:0 .16:5 .5:0",
            "brow.y": "0:0 .5:3 2.4:3 2.6:0",
            "earL.r": "0:0 .56:5 2.2:5 2.7:0",
            "earR.r": "0:0 .56:-8b 2.2:-8 2.7:0",
            "glint": "0:0 1.9:0 2.04:1o 2.2:0",
            "mouse2.arm": "0:20 .9:20 1.22:-138b 1.3:-138 2.12:-118 2.5:-118 2.76:20",
            "mouse2.r": "0:0 .9:0 1.2:-9b 2.12:8 2.5:8 2.8:0",
            "mouse2.s": "0:1 .9:1 1.02:.92 1.24:1.05 1.4:1 2.9:1 3:.9 3.16:1b",
            "mouse1.s": "0:1 3:1 3.1:.9 3.26:1b",
            "boat.r": "0:0 .56:-1.4 1.84:1.6 2.62:.4 3.2:0",
            "boat.y": "0:0 2.6:0 2.74:1.6 3:0",
            "tail.lean": "0:26 .5:14 1.84:32 2.6:26",
            "tail.curl": "0:46 .56:26 1.84:54 2.7:46",
            "blush": "0:.5",
        ],
        loop: keepWatch
    )

    static let keepWatch: Loop = { pose, time, weight, liveliness, _ in
        let play = weight * liveliness, cycle = time.wrapped(to: 12)
        pose.bob(weight, at: time, every: 6, rise: 1.4, tilt: 1)
        pose.breathe(weight, at: time, every: 4)
        pose.blink(weight * time.wrapped(to: 6).swell(from: 3.4, to: 4.9, ramp: 0.45))
        pose["tail.curl"] += play * (12 * time.swing(every: 6) + 16 * cycle.swell(from: 5.6, to: 6.1, ramp: 0.18))
        pose["tail.lean"] += play * 3 * time.swing(every: 12)
        pose["earR.r"] += play * 18 * cycle.swell(from: 7.5, to: 7.82, ramp: 0.12)
        // The mouse on the right waves, and Biscuit turns to it and nods.
        pose["mouse2.arm"] -= play * 154 * cycle.swell(from: 8.5, to: 10, ramp: 0.22)
        pose["mouse2.s"] += play * 0.05 * cycle.swell(from: 8.4, to: 9.2, ramp: 0.15)
        pose["look.x"] += play * 6 * cycle.swell(from: 8.8, to: 10.6, ramp: 0.12)
        pose["turn"] += play * 0.42 * cycle.swell(from: 8.95, to: 10.9, ramp: 0.35)
        pose["nod"] += play * 0.55 * cycle.swell(from: 9.5, to: 10, ramp: 0.2)
        pose["look.x"] -= play * 5 * cycle.swell(from: 1.2, to: 2.6, ramp: 0.12)
        pose["turn"] -= play * 0.28 * cycle.swell(from: 1.35, to: 2.9, ramp: 0.4)
        pose["mouse1.r"] += play * 3 * time.swing(every: 6)
    }
}
