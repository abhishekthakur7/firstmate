<img src="assets/icon.svg" width="80" height="80" alt="">

# First Mate

A system monitor for macOS that counts by app, not by process. It lives in the menu bar and in a window.

- **Pages:** Overview, Alerts, CPU, Memory, Disk, Network, GPU, Energy, Sensors, Sound (volume per app) and Projects (local dev servers), then Settings and About.
- **Menu bar:** live readings, with a popover for each.
- **Alerts:** a notification when an app stays busy, keeps growing, or writes or transfers a lot, and when memory or space on the startup disk runs short. Each one opens the chart at that moment.
- **History:** charts up to 7 days back, for the whole Mac or one app, with peaks and alerts marked, kept on this Mac; 1 day by default, and it can be turned off.
- **Themes:** Pebble and Native, each in light and dark.
- **Biscuit:** the ship's cat, in a paper boat, acts out how the Mac is doing.

## Install

Needs macOS 26 on Apple silicon.

```sh
brew install --cask abhishekthakur7/tap/first-mate
```

First Mate is not notarised by Apple yet, so macOS blocks it the first time and again after each update. Each time, open **System Settings**, go to **Privacy & Security** and choose **Open Anyway**.

Or build it yourself. Either script builds the app, then asks whether to put it in `/Applications`, replacing the copy there. Answer no and it says where the built app is.

```sh
scripts/install.sh                # with Xcode 26 or later and XcodeGen
scripts/install-without-xcode.sh  # with only the Command Line Tools, 26 or later
```

## Build

```sh
open "$(scripts/build.sh)"  # build and open, without installing
scripts/check.sh            # check the imports, build, run the tests, fail on any warning
scripts/release.sh 0.2.0    # set the version, tag it and publish the release
```

## Website

The site is the `website/` folder, with no build step. To view it:

```sh
python3 -m http.server --directory website
```

## Privacy

First Mate connects to the network only when you press Check for Updates on the About page, which asks GitHub for the newest version. There is no account and no analytics.

- **Saved:** history (readings and app names) and settings, on this Mac only. History is in `~/Library/Application Support/First Mate`; Settings can shorten it, clear it or turn it off.
- **Notifications:** for alerts.
- **System audio recording:** to set the volume of one app. Sound passes through and is never saved.
- **Location:** macOS requires it before showing the Wi-Fi network's name. Your position is never read.

Every permission is optional.

## Architecture

One local Swift package, `FirstMateKit`, with a folder in `Sources/` for each part. `App/` holds only the app's icon and `Info.plist`. An arrow is an import.

```mermaid
flowchart TD
    App["<b>FirstMate</b><br/>Composition wires the parts"]
    Interface["<b>FirstMateInterface</b><br/>pages, window, menu bar, welcome"]
    Design["<b>FirstMateDesign</b><br/>themes, components, mascot"]
    Monitoring["<b>FirstMateMonitoring</b><br/>sampling schedule, live snapshots, alert checks"]
    System["<b>FirstMateSystem</b><br/>collects figures from macOS and acts on it"]
    Storage["<b>FirstMateStorage</b><br/>history in SQLite"]
    Readings["<b>FirstMateReadings</b><br/>values, rules, protocols for the outer layers"]
    Sound["<b>FirstMateSound</b><br/>audio helper process"]

    App --> Interface
    App --> Monitoring
    App --> System
    App --> Storage
    App --> Readings
    Interface --> Design
    Interface --> Monitoring
    Interface --> Readings
    Monitoring --> Readings
    System --> Readings
    Storage --> Readings
    Sound --> System
```

## License

[MIT](LICENSE)
