nonisolated extension MascotRoutine {
    static let struggling = MascotRoutine(
        arrivalDuration: 4.4, stillTime: 5.7, quietPeriod: 4.8,
        keyframes: [
            "lid.slant": "0:.15 .8:.15 1:.7",
            "sky.storm": "0:0 .9:1",
            "cloud.o": "0:0 1.2:0 1.7:1",
            "cloud.x": "0:46 1.2:46 2:0b",
            "rain": "0:0 1.8:0 2.2:1",
            "mouse1.o": "0:1 .5:1 .66:0",
            "mouse1.y": "0:-27 .3:-27 .34:-29 .62:2i",
            "cheese.o": "0:0 .08:0 .16:1",
            "cheese.x": "0:26 .36:26 .74:0i",
            "cheese.y": "0:-140 .1:-140 .36:-132 .74:4i .9:0",
            "cheese.r": "0:-20 .36:-14 .74:-3",
            "cheese.sx": "0:.12 .1:.12 .36:.22 .74:.96i .82:1.13 1.02:.96 1.24:1",
            "cheese.sy": "0:.12 .1:.12 .36:.22 .74:1.06i .82:.8 1.02:1.06 1.24:1",
            "boat.r": "0:0 .74:0 .94:-25o 1.3:-10 1.7:-17 2.15:-13 2.7:-14",
            "boat.y": "0:0 .74:0 .94:24o 1.3:6 1.8:20 2.4:16",
            "sea.y": "0:0 .8:0 1.2:-5",
            "sea.amplitude": "0:1 .8:1 1:2.2 2.2:1.6",
            "sea.speed": "0:7 1:26",
            "cat.x": "0:0 .2:2 .74:4 1.15:34o 1.5:40",
            "cat.y": "0:0 .2:0 .55:4 .76:5 1.1:-46o 1.46:-14i 1.6:-9 1.85:-24b",
            "cat.r": "0:0 .74:0 1.12:24 1.46:14 2:9",
            "cat.sy": "0:1 .5:.93 .76:.92 .94:1.12 1.42:1.03 1.56:.84 1.8:1.05 2:1",
            "cat.sx": "0:1 .5:1.03 .76:1.04 .94:.93 1.42:1 1.56:1.1 1.8:.98 2:1",
            "look.x": "0:0 .1:-5 .74:-6 1:-6 1.5:-6 2.1:-6 2.2:2x 2.62:2 2.72:-5",
            "look.y": "0:0 .1:-6 .5:-6 .74:3 1.5:3 2.1:5 2.2:0x 2.62:0 2.72:2",
            "pupil": "0:1 .3:1.25 .7:1.25 .78:.42x",
            "eye.s": "0:1 .74:1 .82:1.2o 2.6:1.16 3.4:1.1",
            "lid.L": "0:.86 .12:1.05 4.4:1",
            "lid.R": "0:.86 .12:1.05 4.4:1",
            "turn": "0:0 .16:0 .4:-.45 .74:-.4 1.1:-.5 1.6:-.6 2.1:-.6 2.32:.1 2.62:.1 2.85:-.42",
            "nod": "0:0 .16:0 .4:-.9 .74:-.5 1.1:.2 1.6:.5 2.1:.6 2.32:0 2.62:0 2.85:.3",
            "head.r": "0:0 .4:-7 .74:-7 1.1:6 1.6:-4 2.7:-4",
            "earL.r": "0:0 .12:12b .74:12 .96:-46",
            "earR.r": "0:0 .12:-12b .74:-12 .96:46",
            "ear.s": "0:1 .12:1.06 .76:1.06 .96:.86",
            "mouth.curve": "0:1 .3:.1 .8:-1",
            "mouth.open": "0:0 .34:0 .46:1 2.12:1 2.24:0",
            "mouth.height": "0:.1 .46:.35 .74:.4 .92:1.1 1.6:.6 2.1:.35 2.24:.1",
            "mouth.width": "0:.4 .9:.8 2.1:.5",
            "mouth.gritted": "0:0 2.2:0 2.22:1x",
            "brow.o": "0:0 .3:0 .46:1",
            "brow.slant": "0:0 .46:-14 .96:-24",
            "brow.y": "0:0 .46:4 2.6:3",
            "blush": "0:.5 .8:.2 3:.35",
            "tail.lean": "0:26 .8:20 1.1:58 1.5:38",
            "tail.curl": "0:46 .8:46 1.2:4 2:10",
            "tail.width": "0:13 .82:13 1.06:24b",
            "tail.x": "0:30 1.2:34",
            "tail.length": "0:1 1.2:.86",
            "whiskers": "0:0 .8:0 1:-14b 2.4:-8",
            "armL.x": "0:-24 .74:-24 1.05:-24 1.46:16 2.35:16 2.52:22 2.8:-6b",
            "armL.y": "0:-25 .74:-25 1.05:-122o 1.46:-32i 1.7:-44 2.35:-44 2.52:-26 2.8:-46b 3:-36",
            "armL.bow": "0:-6 1:8 1.6:-12",
            "armR.x": "0:24 .74:24 .88:78 1.05:106 1.2:106 1.46:79",
            "armR.y": "0:-25 .74:-25 1.05:-108o 1.2:-104 1.46:-41i",
            "armR.bow": "0:6 1:-8 1.6:14",
            "cup.o": "0:0 2.5:0 2.56:1",
            "cup.r": "0:0 2.56:-30 2.86:0b",
            "mouse2.x": "0:62 .74:62 1.1:70",
            "mouse2.y": "0:-27 .74:-27 1:-60o 1.4:6i",
            "mouse2.arm": "0:20 .4:20 .5:-60 .8:-130 1.5:-120",
            "mouse2.r": "0:0 .4:-6 1:20 1.4:14",
            "mouse2.o": "0:1 1.36:1 1.42:0",
            "cheeseMouse.nibbles": "0:0 1.7:0 1.72:1x",
            "cheeseMouse.arm": "0:20 .3:-120 1.3:-130 1.7:-30",
            "splash1.x": "0:47",
            "splash1.progress": "0:0 .74:0 1.6:1l",
            "splash2.x": "0:66",
            "splash2.progress": "0:0 .8:0 1.8:1l",
            "peak.o": "0:1 .6:1 .72:0",
        ]
    ) { pose, time, weight, liveliness, playTime in
        let play = weight * liveliness
        pose["boat.r"] += weight * 1.7 * time.swing(every: 4.8)
        pose["boat.y"] += weight * 1.4 * time.swing(every: 4.8, phase: 1)
        pose["cat.r"] -= weight * 1.4 * time.swing(every: 4.8, phase: -0.25)
        pose.breathe(weight, at: time, every: 2.4, depth: 0.8)
        pose["tail.curl"] += play * 7 * time.swing(every: 2.4)
        let bailing = playTime.wrapped(to: 4.8) / 4.8, glancing = playTime.wrapped(to: 9.6) / 9.6
        if time >= -0.4 {
            let lift = bailing.swell(from: 0.12, to: 0.62, ramp: 0.13)
            pose["armL.y"] += play * (5 * bailing.swell(from: 0.02, to: 0.16, ramp: 0.06) - 36 * lift)
            pose["armL.x"] -= play * 13 * lift
            pose["cup.r"] -= play * 108 * bailing.swell(from: 0.32, to: 0.58, ramp: 0.07)
            pose["look.y"] -= play * 2 * lift
            pose["nod"] -= play * 0.25 * lift
        }
        pose["pour"] = time > 0 && liveliness > 0.9 ? ((bailing - 0.37) / 0.3).clamped(to: 0...1) : 0
        let glance = glancing.swell(from: 0.66, to: 0.92, ramp: 0.05)
        pose["look.y"] += play * 4 * glance
        pose["look.x"] += play * 5 * glance
        pose["turn"] += play * 0.5 * glancing.swell(from: 0.68, to: 0.94, ramp: 0.05)
        pose["cheeseMouse.arm"] += play * 16 * time.swing(every: 0.8) * bailing.swell(from: 0.5, to: 1, ramp: 0.05)
        pose["rain.phase"] = playTime / 0.9
        pose["rain"] *= liveliness
        pose.blink(weight * time.wrapped(to: 4.8).swell(from: 4.2, to: 4.46, ramp: 0.1))
    }
}
