import SwiftUI

/// The opening screen: what the app is, which instrument you play, and how you want to play.
struct OnboardingView: View {
    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var hasPickedGuitar = false
    /// After "I have a guitar": tune up before the first stage.
    @State private var isTuning = false
    /// Shown when the microphone could not be used, so the choice doesn't just silently change.
    @State private var micNote: String?
    /// "I can already play": run the placement check instead of starting at stage 1.
    @State private var canPlay = false
    @State private var showTour = false
    /// While the microphone permission question is up, the choices can't be tapped twice.
    @State private var isAsking = false

    /// Your own one-line reason for making this app. Shown under the intro when it is not empty.
    static let creatorNote = ""

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme)
            if isTuning {
                tuningStep
            } else {
                welcome
            }
        }
        .foregroundStyle(.white)
    }

    /// An out-of-tune string reads as a wrong note, which feels like the app cannot hear you.
    private var tuningStep: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("First, tune up")
                            .font(.game(.title2))
                        Text("Even a slightly out-of-tune string sounds like a wrong note, and FretQuest won't count it. Pluck each string until the needle turns green.")
                            .font(.game(.footnote, weight: .medium))
                    }
                    Spacer(minLength: 0)
                    VStack(spacing: 6) {
                        Button {
                            startPlaying()
                        } label: {
                            Label("I'm in tune", systemImage: "checkmark")
                        }
                        .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
                        Button("Skip for now") { startPlaying() }
                            .font(.game(.footnote, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                // Starts its own listening; the mic is already on from the permission ask.
                TunerView(accent: game.theme.accent)
            }
            .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, 20)
        .frame(maxWidth: 1000)
    }

    private var welcome: some View {
        // Sideways: who we are on the left, the choices on the right.
        HStack(spacing: 24) {
            ScrollView {
                VStack(spacing: 14) {
                    Mascot(color: game.theme.accent, size: 100)
                    Text("FretQuest")
                        .font(.game(.largeTitle))
                    Text("Learning an instrument alone is hard: nobody tells you if you played it right. FretQuest teaches you a skill, hands you a riff, and listens while you play it on guitar, ukulele or bass.")
                        .font(.game(.body, weight: .medium))
                        .multilineTextAlignment(.center)
                    if !Self.creatorNote.isEmpty {
                        Text(Self.creatorNote)
                            .font(.game(.callout, weight: .medium))
                            .italic()
                            .multilineTextAlignment(.center)
                    }
                    Button {
                        game.track = .electric   // the tour is played on an electric guitar
                        showTour = true
                    } label: {
                        Label("New here? Take the 3-minute tour", systemImage: "sparkles")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
                    .frame(maxWidth: 420)
                }
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
            .frame(maxWidth: .infinity)

            ScrollView {
                VStack(spacing: 12) {
                    if let micNote {
                        Label(micNote, systemImage: "mic.slash.fill")
                            .font(.game(.subheadline, weight: .semibold))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if audio.micStatus == .denied, let settings = URL(string: UIApplication.openSettingsURLString) {
                            Link(destination: settings) {
                                Label("Open Settings", systemImage: "gear").frame(maxWidth: .infinity)
                            }
                            .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
                        }
                        Button {
                            Task { await finish(with: .touch) }
                        } label: {
                            Label("Start on the touch fretboard", systemImage: "hand.tap.fill").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
                    } else if hasPickedGuitar {
                        Text("How do you want to play?")
                            .font(.game(.headline))
                        choice(symbol: "mic.fill", title: "I have a \(game.track.noun)",
                               detail: "FretQuest uses the microphone to check your notes. The sound never leaves this device.",
                               color: game.theme.accent) {
                            Task { await finish(with: .mic) }
                        }
                        choice(symbol: "hand.tap.fill", title: "No \(game.track.noun) yet",
                               detail: "Play the built-in touch fretboard instead. You can switch any time.",
                               color: .white) {
                            Task { await finish(with: .touch) }
                        }
                        Toggle("I can already play: start with a quick placement check", isOn: $canPlay)
                            .font(.game(.footnote, weight: .semibold))
                            .tint(game.theme.accent)
                    } else {
                        Text("What are you learning?")
                            .font(.game(.headline))
                        ForEach(Track.allCases) { track in
                            choice(symbol: track.symbol, art: track, title: track.title,
                                   detail: track.pitch + " \(Level.all(for: track).count) stages. You can switch any time.",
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
        .disabled(isAsking)
        .fullScreenCover(isPresented: $showTour) {
            TourView(onDone: {
                showTour = false
                game.inputMode = .touch
                game.tourJustFinished = true
                game.hasOnboarded = true
            })
        }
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

    /// Onboarding ends inside stage 1, so the first thing you do is play a note and hear it counted.
    private func startPlaying() {
        if canPlay { game.openPlacement = true } else { game.openFirstStage = true }
        game.hasOnboarded = true
    }

    private func finish(with mode: InputMode) async {
        if mode == .mic {
            // Ask now, right after explaining why. If the answer is no, touch still works.
            isAsking = true
            await audio.startMic()
            isAsking = false
            if audio.micStatus == .listening {
                game.inputMode = .mic
                // Leave the mic on: the tuner picks it up, and stops it when onboarding ends.
                withAnimation { isTuning = true }
                return
            }
            game.inputMode = .touch
            micNote = audio.micStatus == .denied
                ? "Microphone access is off, so FretQuest can't hear you yet. Turn it on in Settings, or start on the touch fretboard and switch any time."
                : "No microphone was found. You can start on the touch fretboard and switch any time."
            return
        }
        game.inputMode = .touch
        if canPlay { game.openPlacement = true } else { game.openFirstStage = true }
        game.hasOnboarded = true
    }
}
