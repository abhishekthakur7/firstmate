nonisolated extension MascotRoutine {
    static let asleep = MascotRoutine(
        arrivalDuration: 4.4, stillTime: 6.2, quietPeriod: 20,
        keyframes: [
            "lid.slant": "0:.4",
            "sky.night": "0:0 1.2:1",
            "moon": "0:0 .6:0 1.5:1",
            "sea.speed": "0:7 2:3",
            "sea.amplitude": "0:1 2:.7",
            "peak.o": "0:1 1.9:1 2.2:0",
            "mouth.curve": "0:1 .2:-.2 1.1:.9",
            "mouth.open": "0:0 .14:0 .24:1 1.06:1 1.2:0",
            "mouth.height": "0:.05 .22:.1 .56:1.15 .92:1.2 1.16:.05",
            "mouth.width": "0:.4 .56:1.1 .92:1.15 1.16:.4",
            "tongue": "0:0",
            "lid.L": "0:.7 .2:.6 .46:0 4.4:0",
            "lid.R": "0:.7 .2:.6 .46:0 4.4:0",
            "eye.shut": "0:0 .2:0 .46:1",
            "brow.o": "0:0 .3:0 .5:1 1:1 1.2:0",
            "brow.y": "0:0 .56:4 1.1:0",
            "head.r": "0:0 .56:-9b .94:-10 1.24:4 1.7:5 2.1:-6 2.5:5 2.9:-4",
            "nod": "0:0 .56:-1 .94:-1 1.3:.5 1.8:.8 2.2:.2 2.9:.3",
            "turn": "0:0 .56:.15 1.2:0 2.1:.3 2.4:-.3 2.9:-.25",
            "earL.r": "0:0 .5:-34b .95:-36 1.2:0b 1.5:-18 2:0 3:-10",
            "earR.r": "0:0 .5:34b .95:36 1.2:0b 1.5:18 2:0 3:10",
            "whiskers": "0:0 .5:-16b .95:-16 1.2:4 1.6:0",
            "head.y": "0:0 .2:2 .56:-7b .95:-7 1.5:17 1.78:18 2.08:0 2.34:2 2.76:-10",
            "head.x": "0:0 1.5:-2 2.08:4 2.34:6 2.76:-24",
            "head.inFront": "0:0 1.14:0 1.16:1x 2:1 2.02:0x 2.62:0 2.64:1x",
            "head.sy": "0:1 2.74:1 2.84:.86 3.1:.98b",
            "head.sx": "0:1 2.74:1 2.84:1.08 3.1:1.01b",
            "cat.sy": "0:1 .6:1.07 .95:1.07 1.5:.8 1.78:.79 2.08:1.02",
            "cat.sx": "0:1 .6:.97 1.5:1.1 1.78:1.1 2.08:1",
            "armL.x": "0:-24 1.05:-24 1.45:-42b 1.55:-44 1.62:-41 1.7:-45 1.78:-42 2.1:-24",
            "armL.y": "0:-25 1.05:-25 1.45:6b 1.78:6 2.1:-25 2.24:-25 2.42:-46",
            "armR.x": "0:24 1.05:24 1.45:42b 1.55:44 1.62:41 1.7:45 1.78:42 2.1:24",
            "armR.y": "0:-25 1.05:-25 1.45:6b 1.78:6 2.1:-25 2.24:-25 2.42:-46",
            "armL.o": "0:1 2.36:1 2.44:0",
            "armR.o": "0:1 2.36:1 2.44:0",
            "cat.y": "0:0 2.34:0 2.76:52i",
            "tail.lean": "0:26 1.45:2b 1.78:0 2.1:28 2.6:80",
            "tail.curl": "0:46 1.45:8 1.78:30 2.1:46",
            "tail.length": "0:1 2.3:1 2.6:.4",
            "tail.o": "0:1 2.4:1 2.6:0",
            "wrappedTail.o": "0:0 2.7:0 3.25:1",
            "body.o": "0:1 2.74:1 2.76:0x",
            "curledBody.o": "0:0 2.16:0 2.26:1",
            "curledBody.y": "0:64 2.2:64 2.86:0b",
            "curledBody.sy": "0:1 2.8:1 2.94:.9 3.2:1b",
            "mouse1.o": "0:1 1.9:1 2.2:0",
            "mouse1.y": "0:-27 1.8:-27 2.1:6i",
            "mouse2.x": "0:62 3:62 3.34:54 3.6:46",
            "mouse2.y": "0:-27 2.84:-27 3:-24 3.3:-88o 3.56:-65i",
            "mouse2.s": "0:1 2.9:1 3:.84 3.18:1.12 3.5:1.04 3.6:.8 3.8:1b",
            "mouse2.r": "0:0 3.2:-8 3.6:0 4:14b",
            "mouse2.arm": "0:20 3:20 3.2:-60 3.6:20",
            "mouse2.asleep": "0:0 3.84:0 3.86:1x",
            "snore": "0:0 3.7:0 4.2:1",
            "boat.r": "0:0 1.5:2 2.1:-1.5 2.86:-3b 3.6:1.6 4.2:0",
            "boat.y": "0:0 2.7:0 2.86:4 3.2:2",
        ]
    ) { pose, time, weight, liveliness, playTime in
        let play = weight * liveliness, breath = time.swing(every: 5), cycle = time.wrapped(to: 10)
        pose["curledBody.sy"] += weight * 0.045 * breath
        pose["mouse2.y"] -= weight * 2.6 * breath
        pose["head.y"] -= weight * 0.9 * breath
        pose["whiskers"] += weight * 1.5 * breath
        pose.bob(weight, at: time, every: 10, rise: 1.1, tilt: 1.2)
        pose["snore.phase"] = playTime / 5
        pose["snore"] *= liveliness
        pose["earR.r"] += play * 16 * cycle.swell(from: 6, to: 6.36, ramp: 0.12)
        pose["earR.r"] += play * 10 * cycle.swell(from: 6.5, to: 6.8, ramp: 0.12)
        pose["stars"] -= play * 0.35 * (1 - time.swing(every: 5, phase: .pi / 2)) / 2
        pose["mouse2.r"] += play * 3 * breath
    }
}
