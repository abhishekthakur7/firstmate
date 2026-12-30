import FirstMateDesign
import FirstMateReadings
import SwiftUI

extension Page {
    public static func sound(_ mixer: AppVolumeMixer) -> Page {
        Page(
            id: "sound",
            look: PageLook(title: "Sound", symbol: "speaker.wave.2", subject: .sound),
            subtitle: { SoundWording(voice: $0).subtitle },
            placement: .thisMac
        ) {
            SoundPage(mixer: mixer)
        }
    }
}

struct SoundPage: View {
    @Environment(\.theme) private var theme
    @Environment(\.isWindowVisible) private var isWindowVisible
    @Environment(\.searchQuery) private var searchQuery
    @Environment(Navigation.self) private var navigation
    @Environment(PermissionCenter.self) private var permissions
    let mixer: AppVolumeMixer

    var body: some View {
        let channels = matchingApps.map(channel)
        PageLayout {
            if mixer.hasGivenUp {
                Explanation(
                    mascot: .struggling,
                    symbol: "speaker.slash.fill",
                    subject: .sound,
                    title: wording.givenUpTitle,
                    text: wording.givenUpText,
                    action: .init(title: "Try Again") { Task { await mixer.retry() } }
                )
            } else if permission != .granted {
                permissionRequest
            } else if mixer.apps.isEmpty {
                EmptyState(mascot: .asleep, title: wording.quietTitle, detail: wording.quietText)
                    .padding(.top, 60)
            }
            if channels.isEmpty, !mixer.apps.isEmpty {
                EmptyState(
                    mascot: .steady,
                    title: "No app matches “\(searchQuery)”.",
                    action: .init(title: "Clear Search") { navigation.searchText = "" }
                )
                .padding(.vertical, 40)
            }
            SoundMixer(
                title: wording.listTitle,
                headline: wording.headline(playing: mixer.apps.count(where: \.isPlaying)),
                advice: wording.advice,
                channels: channels,
                output: mixer.output.map {
                    .init(title: "Output", note: wording.outputNote, device: $0.name, volume: $0.volume)
                },
                footnote: wording.footnote,
                reset: mixer.canUndoReset
                    ? .init(title: "Undo Reset") { mixer.undoReset() }
                    : .init(title: "Reset All to 100%") { mixer.resetAll() },
                canReset: mixer.canUndoReset || !mixer.volumes.isEmpty
            )
        }
        .task(id: isWindowVisible) {
            if isWindowVisible { await mixer.watch() }
        }
    }

    private var wording: SoundWording { SoundWording(voice: theme.voice) }
    private var permission: PermissionState { permissions.state(of: .audio) }

    private var matchingApps: [SoundingApp] {
        guard let search = AppSearch(searchQuery) else { return mixer.apps }
        return mixer.apps.filter { search.match($0.app, processes: []) != nil }
    }

    private var permissionRequest: some View {
        let isRefused = permission == .refused
        return Explanation(
            mascot: .steady,
            symbol: Permission.audio.symbol,
            subject: Permission.audio.subject,
            title: wording.permissionTitle,
            text: wording.permissionText,
            action: isRefused
                ? .init(title: "Open System Settings") { permissions.openSettings(for: .audio) }
                : .init(title: wording.permissionRequest) { permissions.ask(for: .audio) },
            hint: isRefused ? wording.permissionPlace : nil
        )
    }

    private func channel(for sounding: SoundingApp) -> SoundMixer.Channel {
        let app = sounding.app
        let isMuted = mixer.appliedVolume(of: app).isMuted
        let refusal = mixer.refusal(of: app)
        return SoundMixer.Channel(
            id: app,
            icon: app.icon,
            name: app.name,
            status: wording.status(isPlaying: sounding.isPlaying, isMuted: isMuted, refusal: refusal),
            isPlaying: sounding.isPlaying && !isMuted,
            loudness: { mixer.levels[app] },
            volume: mixer.isInControl ? .init(
                level: Binding { mixer.appliedVolume(of: app).level } set: { mixer.setLevel($0, of: app) },
                isMuted: Binding { mixer.appliedVolume(of: app).isMuted } set: { mixer.setMuted($0, of: app) },
                isEnabled: refusal == nil
            ) : nil
        )
    }
}
