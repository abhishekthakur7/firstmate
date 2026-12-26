nonisolated extension MascotRoutine {
    static let ready = MascotRoutine(
        arrivalDuration: 0.7, quietPeriod: 14.4, after: .struggling,
        keyframes: [
            "cup.o": "0:0",
            "cat.x": "0:42",
            "cat.y": "0:-20 .5:-9b",
            "cat.r": "0:2 .5:-4b",
            "cat.sy": "0:1 .5:.9",
            "cat.sx": "0:1 .5:1.05",
            "head.y": "0:0 .5:6b",
            "armL.x": "0:-26 .36:-19b",
            "armL.y": "0:-92 .36:-47i",
            "armL.bow": "0:-10",
            "earL.r": "0:10",
            "earR.r": "0:-10",
            "ear.s": "0:1.06",
            "pupil": "0:1.4",
            "eye.s": "0:1.06",
            "lid.L": "0:.84",
            "lid.R": "0:.84",
            "look.x": "0:-6",
            "look.y": "0:1",
            "turn": "0:-.55",
            "nod": "0:.35",
            "brow.o": "0:0",
            "mouth.gritted": "0:0",
            "mouth.curve": "0:1",
            "tail.width": "0:15",
            "tail.curl": "0:30",
            "tail.lean": "0:30",
            "whiskers": "0:-10",
            "cheeseMouse.arm": "0:10",
            "blush": "0:.5",
        ]
    ) { pose, time, weight, liveliness, _ in
        let play = weight * liveliness
        // Cats wiggle like this before they pounce.
        let wiggle = play * time.swing(every: 0.5)
            * time.wrapped(to: 2.4).swell(from: 0.3, to: 1.6, ramp: 0.25)
        pose["cat.r"] += 3 * wiggle
        pose["cat.x"] += 2.4 * wiggle
        pose["head.x"] -= 2.4 * wiggle
        pose["head.r"] -= 2.4 * wiggle
        pose["tail.curl"] += play * 22 * time.swing(every: 1.2)
        pose["boat.r"] += weight * time.swing(every: 2.4)
        pose["rain.phase"] = (time / 0.9).wrapped(to: 1)
        pose.breathe(weight, at: time, every: 2.4)
        pose.blink(weight * (1 - liveliness) * time.wrapped(to: 4.8).swell(from: 2, to: 2.3, ramp: 0.1))
    }
}
