import SwiftUI

/// The opening screen: what the app is, which guitar you play, and how you want to play.
struct OnboardingView: View {
    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var hasPickedGuitar = false

    /// Your own one-line reason for making this app. Shown under the intro when it is not empty.
    static let creatorNote = ""

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme)
            // Sideways: who we are on the left, the choices on the right.
            HStack(spacing: 24) {
                ScrollView {
                    VStack(spacing: 14) {
                        Mascot(color: game.theme.accent, size: 100)
                        Text("FretQuest")
                            .font(.game(.largeTitle))
                        Text("Learning guitar alone is hard: nobody tells you if you played it right. FretQuest teaches you a skill, hands you a riff, and listens while you play it.")
                            .font(.game(.body, weight: .medium))
                            .multilineTextAlignment(.center)
                        if !Self.creatorNote.isEmpty {
                            Text(Self.creatorNote)
                                .font(.game(.callout, weight: .medium))
                                .italic()
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.vertical, 16)
                }
                .scrollIndicators(.hidden)
                .frame(maxWidth: .infinity)

                ScrollView {
                    VStack(spacing: 12) {
                        if hasPickedGuitar {
                            Text("How do you want to play?")
                                .font(.game(.headline))
                            choice(symbol: "mic.fill", title: "I have a guitar",
                                   detail: "FretQuest uses the microphone to check your notes. The sound never leaves this device.",
                                   color: game.theme.accent) {
                                Task { await finish(with: .mic) }
                            }
                            choice(symbol: "hand.tap.fill", title: "No guitar yet",
                                   detail: "Play the built-in touch fretboard instead. You can switch any time.",
                                   color: .white) {
                                Task { await finish(with: .touch) }
                            }
                        } else {
                            Text("Which guitar are you learning?")
                                .font(.game(.headline))
                            ForEach(Track.allCases) { track in
                                choice(symbol: track.symbol, art: track, title: track.title,
                                       detail: track.pitch + " 200 stages. You can switch any time.",
                                       color: track == .electric ? game.theme.accent : .white) {
                                    game.track = track
                                    withAnimation { hasPickedGuitar = true }
                                }
                            }
                        }
                    }
                    .card(padding: 14)
                    .padding(.vertical, 12)
                }
                .scrollIndicators(.hidden)
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: 1000)
        }
        .foregroundStyle(.white)
    }

    private func choice(symbol: String, art: Track? = nil, title: String, detail: String, color: Color,
                        action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                if let art {
                    GuitarArtView(track: art)
                        .frame(width: 36, height: 90)
                        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: 26, weight: .bold))
                        .frame(width: 40)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.game(.headline))
                    Text(detail)
                        .font(.game(.footnote, weight: .medium))
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ArcadeButtonStyle(color: color))
    }

    private func finish(with mode: InputMode) async {
        if mode == .mic {
            // Ask now, right after explaining why. If the answer is no, touch still works.
            await audio.startMic()
            game.inputMode = audio.micStatus == .listening ? .mic : .touch
            audio.stopMic()
        } else {
            game.inputMode = .touch
        }
        game.hasOnboarded = true
    }
}
