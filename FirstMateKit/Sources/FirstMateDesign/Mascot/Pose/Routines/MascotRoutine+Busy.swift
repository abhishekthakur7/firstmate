nonisolated extension MascotRoutine {
    static let busy = MascotRoutine(
        arrivalDuration: 3.4, stillTime: 4.18, quietPeriod: 24,
        keyframes: [
            "lid.slant": "0:.15 .5:.15 .75:-.7",
            "sky.busy": "0:0 .6:1",
            "oar.o": "0:0 .2:0 .3:1",
            "oar.y": "0:40 .24:40 .56:-4b .7:0",
            "grip": "0:0 .36:0 .6:1",
            "oar.amplitude": "0:0 .5:0 .95:1.18 3.4:1",
            "cat.r": "0:0 .24:3 .5:0 .92:-11 1.14:-12 1.42:10i 1.9:1 2.4:5 3.4:3",
            "cat.x": "0:0 .92:-7 1.14:-8 1.42:9i 3.4:0",
            "cat.sy": "0:1 .24:.95 .5:1.02 1.1:.95 1.4:1.05 1.8:1",
            "cat.sx": "0:1 .24:1.03 .5:1 1.1:1.03 1.4:.97 1.8:1",
            "head.x": "0:0 1.1:-4 1.46:6b 3:2",
            "turn": "0:0 .18:.3 .4:.3 .9:-.1 1.14:-.1 1.44:.55 3.4:.42",
            "nod": "0:0 .24:.4 .55:0 1.1:.3 1.46:-.2 3.4:0",
            "head.r": "0:0 1.1:5 1.46:-5 2.2:0",
            "look.x": "0:0 .12:6 .4:6 .6:0 .8:4 3.4:4",
            "look.y": "0:0 .12:4 .5:0",
            "lid.L": "0:.9 .5:.9 .75:.68 1.1:.5 1.42:.74 3.4:.78",
            "lid.R": "0:.9 .5:.9 .75:.68 1.1:.5 1.42:.74 3.4:.78",
            "brow.o": "0:0 .5:0 .68:1",
            "brow.slant": "0:0 .68:17",
            "brow.y": "0:0 .68:-1",
            "ear.s": "0:1 .3:1.08 .95:.92",
            "earL.r": "0:0 .26:8 .95:-14 1.44:-30 3.4:-20",
            "earR.r": "0:0 .26:-8 .95:0 1.44:-22 3.4:-14",
            "mouth.gritted": "0:0 1:0 1.02:1x 2.05:1 2.07:0x",
            "mouth.curve": "0:1 .6:.2 2:.2 3:.7",
            "boat.r": "0:0 .3:1 .95:3.4 1.14:3.6 1.44:-8b 2:-3 2.6:-5.5 3.4:-4",
            "boat.x": "0:0 .95:-5 1.14:-6 1.5:10o 2.4:-1 3.4:0",
            "boat.y": "0:0 1.1:2 1.44:-4 2.2:1 3.4:0",
            "tail.lean": "0:26 .9:30 1.14:32 1.5:-46b 3.4:-38",
            "tail.curl": "0:46 1.14:52 1.6:-40 3.4:-24",
            "tail.x": "0:30 1.1:22 1.44:-24",
            "scarf.front": "0:0 1.14:0 1.5:48b 3.4:42",
            "scarf.back": "0:0 1.2:0 1.6:62b 3.4:54",
            "whiskers": "0:0 1.2:0 1.5:12b 3.4:7",
            "sea.speed": "0:7 1.14:7 1.6:120 3.4:62",
            "wind": "0:0 1.2:0 1.6:1 3.4:.85",
            "mouse1.r": "0:0 1.18:0 1.46:-30o 2.1:0b",
            "mouse2.r": "0:0 1.18:0 1.46:-26o 2.2:-6b",
            "mouse3.o": "0:0 .1:0 .2:1",
            "mouse3.y": "0:10 .14:10 .46:-27b",
            "mouse3.x": "0:-42",
            "mouse3.r": "0:0 1.24:0 1.54:-30o 2.2:0b",
            "mouse1.x": "0:-62 .5:-72",
            "mouse2.arm": "0:20 1.18:20 1.5:-130b 2.4:-40",
            "mouse1.s": "0:1 .44:1 .54:.9 .7:1b",
            "mouse3.s": "0:1 .4:1.08 .56:.92 .72:1b",
            "splash2.x": "0:194",
            "splash2.progress": "0:0 1.36:0 2.1:1l",
        ]
    ) { pose, time, weight, liveliness, playTime in
        let elapsed = time + 3.4, firstPull = 0.95
        // Rowing starts at 0.8 strokes a second and slows to one every 2.4 seconds, which the loop then keeps up.
        if elapsed < firstPull {
            pose["oar.phase"] = 0
        } else if elapsed < 3.4 {
            let pulling = elapsed - firstPull
            pose["oar.phase"] = pulling * 0.8 - pulling * pulling * 0.0782
        } else {
            pose["oar.phase"] = 1.4906 + playTime / 2.4
        }
        let stroke = pose["oar.phase"]
        if elapsed > firstPull {
            let pull = stroke.swing(every: 1)
            let effort = elapsed.rise(from: 1.42, to: 1.9), crewEffort = elapsed.rise(from: 1.5, to: 2.1)
            pose["cat.r"] += effort * 4 * pull
            pose["cat.x"] += effort * 2.2 * stroke.swing(every: 1, phase: -0.3)
            pose["head.y"] += effort * 1.6 * pull
            pose["head.r"] -= effort * 2.4 * stroke.swing(every: 1, phase: -0.5)
            pose["boat.x"] += weight * 2 * stroke.swing(every: 1, phase: -1)
            pose["mouse1.arm"] = 20 + crewEffort * 34 * pull
            pose["mouse3.arm"] = 20 + crewEffort * 34 * pull
            pose["mouse1.r"] += weight * 6 * pull
            pose["mouse3.r"] += weight * 6 * stroke.swing(every: 1, phase: -0.35)
            pose["tail.curl"] += effort * 9 * stroke.swing(every: 1, phase: -0.8)
            pose["lid.L"] -= effort * 0.1 * pull
            pose["lid.R"] -= effort * 0.1 * pull
            pose["scarf.front"] += effort * 7 * liveliness * stroke.swing(every: 0.5)
            pose["scarf.back"] += effort * 9 * liveliness * stroke.swing(every: 0.5, phase: -0.9)
        }
        pose["wind.phase"] = playTime / 2.4
        pose["wind"] *= liveliness
        pose["mouse2.r"] += weight * liveliness * 3 * stroke.swing(every: 0.5)
        pose.bob(weight, at: time, every: 6, rise: 0.8, tilt: 0.4)
        pose.breathe(weight, at: time, every: 3.2)
        pose.blink(weight * time.wrapped(to: 4.8).swell(from: 1.6, to: 1.9, ramp: 0.12))
    }
}
