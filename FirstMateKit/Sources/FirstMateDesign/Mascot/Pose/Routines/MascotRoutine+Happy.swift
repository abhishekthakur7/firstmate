nonisolated extension MascotRoutine {
    static let happy = MascotRoutine(
        arrivalDuration: 4.8, stillTime: 6.35, quietPeriod: 8,
        keyframes: [
            "sky.storm": "0:1 .7:1 1.4:0",
            "cloud.o": "0:1 .5:1 1.1:0",
            "cloud.x": "0:0 1.1:14",
            "sea.speed": "0:26 1.4:7",
            "sea.y": "0:-5 1.2:0",
            "sea.amplitude": "0:1.6 .7:2.2 1.8:1",
            "peak.o": "0:0 1:0 1.3:1",
            "cheese.o": "0:1 .74:1 .76:0x",
            "cheese.x": "0:0 .3:7 .46:7 .74:-20i",
            "cheese.y": "0:0 .46:0 .56:-10 .74:96i",
            "cheese.r": "0:-3 .3:4 .46:4 .74:-20i",
            "cheese.sx": "0:1 .3:.95 .46:.95 .56:1.05",
            "cheese.sy": "0:1 .3:1.04 .46:1.04 .56:.97",
            "cheeseMouse.arm": "0:-30 .4:-130",
            "raft.o": "0:0 .94:0 1:1",
            "raft.y": "0:40 .95:40 1.3:-10o 1.6:3 1.9:0",
            "raft.x": "0:14 .95:14 2.2:-4",
            "raft.r": "0:-20 1:-20 1.4:10 1.8:-4 2.2:0",
            "raft.arm": "0:20 1.7:20 2.1:-130b",
            "raft.s": "0:.94",
            "splash1.x": "0:47",
            "splash1.progress": "0:0 .74:0 1.55:1l",
            "splash2.x": "0:120",
            "splash2.progress": "0:0 1.8:0 2.5:1l",
            "boat.r": "0:-14 .34:-15 .74:-20 1.02:12o 1.35:-6 1.7:2 2.1:0",
            "boat.y": "0:16 .7:20 1.02:-14o 1.35:3 1.7:-4 1.86:5 2.1:-7 2.5:-5",
            "cat.x": "0:40 .3:46 .46:46 .6:22i .82:18 1.2:0",
            "cat.y": "0:-24 .3:-13 .46:-13 .6:-15 .8:-6 1.24:-31o 1.42:-31 1.78:4i 1.92:2 2.2:-8b",
            "cat.r": "0:9 .3:15 .46:15 .6:-12i .85:5 1.24:-6 1.78:0",
            "cat.sy": "0:1 .3:.92 .46:.91 .6:1.04 .8:.88 1:1.13 1.5:1.04 1.8:.76 2.06:1.08 2.3:1.03",
            "cat.sx": "0:1 .3:1.04 .46:1.04 .6:.98 .8:1.05 1:.93 1.5:.98 1.8:1.16 2.06:.97 2.3:1",
            "armL.x": "0:-6 .3:6 .46:6 .6:-42i .76:-46 1.05:-54 1.5:-58 1.8:-62 2.06:-24",
            "armL.y": "0:-34 .3:-58 .46:-58 .6:-58 .76:-50 1.12:-136o 1.5:-134 1.84:-25i 2.1:-34",
            "armL.bow": "0:-12 1:10 2:-8",
            "armR.x": "0:79 .3:75 .6:56 1.1:54 1.5:58 1.8:62 2.06:24",
            "armR.y": "0:-41 .6:-34 .8:-34 1.12:-136o 1.5:-134 1.84:-25i 2.1:-34",
            "armR.bow": "0:14 1:-10 2:8",
            "pupil": "0:.42 .2:1.3 .8:1.3 .95:.6 1.3:1.25 2.4:1",
            "eye.s": "0:1.12 .3:1.04 .9:1.16 1.6:1.08 2:1",
            "look.x": "0:-5 .8:-5 1.1:0 2.3:0 2.36:-6 2.8:-6 2.88:6 3.3:6 3.4:0",
            "look.y": "0:2 1:0 1.3:-2 2:0",
            "turn": "0:-.4 .8:-.5 1.1:0 2.4:0 2.62:-.6 2.84:-.6 3.08:.6 3.3:.6 3.56:0",
            "nod": "0:.3 .46:.4 .8:.2 1.2:-.6 1.78:.3 2.1:0 3.5:0 3.8:-.3",
            "eye.happy": "0:0 3.44:0 3.66:1",
            "lid.L": "0:1 2.2:.9 3.4:.9",
            "lid.R": "0:1 2.2:.9 3.4:.9",
            "brow.o": "0:1 .2:0",
            "brow.slant": "0:-22",
            "brow.y": "0:3",
            "earL.r": "0:-46 .24:8b .8:0 1.05:-22 1.6:8 1.85:-20 2.2:0b",
            "earR.r": "0:46 .24:-8b .8:0 1.05:22 1.6:-8 1.85:20 2.2:0b",
            "ear.s": "0:.86 .24:1.03",
            "mouth.gritted": "0:1 .2:1 .22:0x",
            "mouth.curve": "0:-1 .22:-1 .34:1",
            "mouth.open": "0:0 .86:0 .96:1 1.9:1 2.06:0 3.8:0 4:.85",
            "mouth.height": "0:.1 .9:.2 1.2:.95 1.8:.7 2.06:.05 3.8:.05 4.05:.5b",
            "mouth.width": "0:.8",
            "whiskers": "0:-8 .4:4 1.1:12 1.8:-14 2.2:0b",
            "tail.lean": "0:38 .5:24 1.2:10 1.8:30 2.4:16b",
            "tail.curl": "0:10 .5:20 1.2:6 1.8:30 2.5:64b",
            "tail.width": "0:24 .5:21 2.2:20 2.9:13",
            "tail.x": "0:34 1.4:30",
            "tail.length": "0:.86 2.4:1.1",
            "head.r": "0:-4 .3:3 .46:3 .7:-6 1.2:0 3.5:0 3.9:4b",
            "rainbow": "0:0 1.9:0 3.1:1",
            "blush": "0:.35 1:.55 3.4:.55 3.8:.95",
            "mouse1.o": "0:0 2:0 2.06:1",
            "mouse1.y": "0:6 2:6 2.3:-34b 2.44:-27i",
            "mouse1.arm": "0:20 2.3:20 2.6:-130b",
            "mouse2.o": "0:0 2.16:0 2.22:1",
            "mouse2.y": "0:6 2.16:6 2.46:-34b 2.6:-27i",
            "mouse2.arm": "0:20 2.5:20 2.8:-130b",
            "mouse1.s": "0:1 2.44:1 2.52:.86 2.7:1b",
            "mouse2.s": "0:1 2.6:1 2.68:.86 2.86:1b",
        ]
    ) { pose, time, weight, liveliness, _ in
        let play = weight * liveliness, cycle = time.wrapped(to: 8)
        let knead = time.swing(every: 2), left = max(0, knead), right = max(0, -knead)
        pose["armL.y"] -= play * (6 + 20 * left)
        pose["armL.x"] -= play * 3 * left
        pose["armR.y"] -= play * (6 + 20 * right)
        pose["armR.x"] += play * 3 * right
        pose["head.r"] += play * 3.4 * time.swing(every: 2, phase: -0.35)
        pose["head.y"] += play * 1.4 * time.swing(every: 1)
        pose["cat.r"] -= play * 1.6 * knead
        pose["cat.x"] += play * 1.2 * time.swing(every: 2, phase: -0.2)
        pose["raft.r"] += weight * 4 * time.swing(every: 4)
        pose["raft.y"] += weight * 1.5 * time.swing(every: 4, phase: 1)
        // Everyone waves, resting an arm now and then. Once quiet, all arms stay down.
        let rest = cycle.swell(from: 3, to: 7.6, ramp: 0.3)
        func arm(resting: Double) -> Double { weight * 150 * (1 + (resting - 1) * liveliness) }
        pose["raft.arm"] += play * (22 * time.swing(every: 1) + 110 * rest) + weight * (1 - liveliness) * 150
        pose["raft.arm"] = min(20, pose["raft.arm"])
        pose["mouse1.arm"] += arm(resting: cycle.swell(from: 1, to: 7.6, ramp: 0.3))
        pose["mouse2.arm"] += arm(resting: cycle.swell(from: 1.3, to: 7.4, ramp: 0.3))
        pose["mouse1.s"] += play * 0.06 * max(0, time.swing(every: 1)) * (1 - rest)
        pose["mouse2.s"] += play * 0.06 * max(0, time.swing(every: 1, phase: 1)) * (1 - rest)
        pose["tail.curl"] += play * 12 * time.swing(every: 2, phase: -1)
        pose.bob(weight, at: time, every: 4, rise: 1.2, tilt: 0.8)
        pose.breathe(weight, at: time, every: 4)
    }
}
