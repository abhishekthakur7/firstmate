import FirstMateDesign
import SwiftUI

struct ShareCardDialog: View {
    @Environment(\.theme) private var theme
    @State private var scheme: ColorScheme
    let card: PictureSharing.ShareCard
    let sharing: PictureSharing

    init(card: PictureSharing.ShareCard, sharing: PictureSharing, startingWith scheme: ColorScheme) {
        self.card = card
        self.sharing = sharing
        _scheme = State(initialValue: scheme)
    }

    var body: some View {
        Dialog(
            icon: .firstMateIcon,
            title: theme.voice.pick(plain: "Share how your Mac is doing", terse: "Share these readings"),
            message: theme.voice.pick(
                plain: "A picture of the readings as they were just now.",
                terse: "A picture of the current readings."
            ),
            choices: [
                .init("Cancel", role: .cancel) { sharing.closeCard() },
                .init("Copy", role: .other) {
                    sharing.copy(picture)
                    sharing.closeCard()
                },
                .init("Save…", role: .standard) {
                    Task { if await sharing.save(picture, from: card.date) { sharing.closeCard() } }
                },
            ]
        ) {
            VStack(spacing: 12) {
                Image(nsImage: picture.image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 12))
                    .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(theme.palette.line) }
                    .accessibilityLabel(
                        "The picture that will be shared. It shows how this Mac is doing, its main readings, its chip, "
                            + "and the date and time."
                    )
                SegmentedChoice(selection: $scheme, options: [
                    .init(.light, title: "Light"),
                    .init(.dark, title: "Dark"),
                ])
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var picture: Picture { scheme == .dark ? card.dark : card.light }
}

extension View {
    func shareDialog(for sharing: PictureSharing, look: LookPreferences) -> some View {
        modifier(ShareCardSheet(sharing: sharing, look: look))
    }
}

private struct ShareCardSheet: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    let sharing: PictureSharing
    let look: LookPreferences

    func body(content: Content) -> some View {
        content.sheet(isPresented: Binding { sharing.card != nil } set: { if !$0 { sharing.closeCard() } }) {
            if let card = sharing.card {
                ShareCardDialog(card: card, sharing: sharing, startingWith: scheme).look(look)
            }
        }
        .overlay(alignment: .bottom) { CopiedNotice(isShown: sharing.hasJustCopied).padding(.bottom, 24) }
    }
}
