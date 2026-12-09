import SwiftUI

/// The payoff: stars, what you learned, and where to go next.
/// A timed stage can also end without a pass, with a nudge to try again.
struct ResultsView: View {
    let level: Level
    let session: ChallengeSession
    let coinsEarned: Int
    let xpEarned: Int
    /// True only on the clear that finished off every stage of the course.
    let becameMaster: Bool
    /// The streak this stage just reached, on the first stage of the day.
    let newStreak: Int?
    let next: Level?
    let onNext: (Level) -> Void
    let onReplay: () -> Void
    let onClose: () -> Void

    @Environment(GameState.self) private var game
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var starsShown = 0

    private var headline: String {
        guard session.passed else { return "Not on the beat yet" }
        if becameMaster { return "\(level.track.title) Guitar Master!" }
        if session.misses == 0 { return session.isTimed ? "Perfect timing!" : "Flawless!" }
        return ["Stage cleared!", "Stage cleared!", "Nice playing!", "Awesome!"][session.stars]
    }

    var body: some View {
        ZStack {
            GeometryReader { geometry in
                if geometry.size.width > geometry.size.height, geometry.size.width >= 560 {
                    // Sideways: the celebration on the left, the details and buttons on the right.
                    HStack(spacing: 24) {
                        celebration
                            .frame(maxWidth: .infinity)
                        ScrollView {
                            VStack(spacing: 14) {
                                summary
                                actions
                            }
                            .padding(.vertical, 8)
                        }
                        .scrollIndicators(.hidden)
                        .frame(maxWidth: 440)
                    }
                    .padding(.horizontal, 18)
                    .frame(maxWidth: 1000, maxHeight: 640)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 18) {
                            celebration
                                .padding(.top, 20)
                            summary
                            actions
                        }
                        .padding(18)
                        .frame(maxWidth: 560)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            if session.passed, !reduceMotion { Confetti() }
        }
        .onAppear {
            for i in 1...3 {
                withAnimation(.spring(duration: 0.4, bounce: 0.5).delay(Double(i) * 0.25)) { starsShown = i }
            }
        }
    }

    private var celebration: some View {
        VStack(spacing: 18) {
            Mascot(color: game.theme.accent, size: 110, cheering: session.passed)
            Text(headline)
                .font(.game(.largeTitle))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)

            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < session.stars ? "star.fill" : "star")
                        .font(.system(size: 52, weight: .bold))
                        .foregroundStyle(i < session.stars ? Color.yellow : .white.opacity(0.35))
                        .scaleEffect(i < starsShown || reduceMotion ? 1 : 0.2)
                        .opacity(i < starsShown || reduceMotion ? 1 : 0)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("\(session.stars) of 3 stars")
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 8) {
            if session.passed {
                Text("YOU LEARNED")
                    .font(.game(.caption))
                    .foregroundStyle(game.theme.accent)
                Text(level.skill)
                    .font(.game(.title3))
            } else {
                Text(session.accuracy >= level.passMark - 0.15 ? "SO CLOSE" : "KEEP AT IT")
                    .font(.game(.caption))
                    .foregroundStyle(game.theme.accent)
                Text("\(session.onBeatCount) of \(level.steps.count) steps landed on the beat. You need \(needed) to clear this stage. Watch each note slide to the line and play as it arrives.")
                    .font(.game(.body, weight: .medium))
            }
            Divider().overlay(.white.opacity(0.3))
            HStack {
                if session.isTimed {
                    stat("\(Int((session.accuracy * 100).rounded()))%", "on the beat")
                    stat("×\(session.bestCombo)", "best combo")
                    stat("\(level.bpm ?? 0)", "BPM")
                } else {
                    stat("+\(xpEarned)", "XP")
                    stat("×\(session.bestCombo)", "best combo")
                    stat("\(session.misses)", session.misses == 1 ? "miss" : "misses")
                }
            }
            if let newStreak {
                Label(newStreak == 1 ? "Day 1 of your streak. Come back tomorrow for day 2."
                                     : "\(newStreak)-day streak! Come back tomorrow for day \(newStreak + 1).",
                      systemImage: "flame.fill")
                    .font(.game(.footnote, weight: .semibold))
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity)
            }
            if coinsEarned > 0 {
                HStack(spacing: 8) {
                    CoinLabel(amount: coinsEarned, prefix: "+")
                    Text("coins for new backgrounds. You have \(game.coins).")
                        .font(.game(.footnote, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            } else if session.passed {
                Text(session.stars < 3 ? "No new stars this time, so no coins. Beat your best to earn more."
                                       : "You already had these stars, so no coins this time.")
                    .font(.game(.footnote, weight: .semibold))
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private var actions: some View {
        VStack(spacing: 18) {
            if session.passed, becameMaster {
                Text("You cleared all two hundred stages. From here the real work is the part no app can hear: tone, feel, and music of your own.")
                    .font(.game(.body, weight: .medium))
                    .multilineTextAlignment(.center)
            } else if session.passed, let next {
                Button {
                    onNext(next)
                } label: {
                    Label("Next: \(next.title)", systemImage: "arrow.right")
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            }

            HStack(spacing: 12) {
                Button {
                    onReplay()
                } label: {
                    Label(session.passed ? "Replay" : "Try again", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(
                    color: session.passed ? .white.opacity(0.25) : game.theme.accent,
                    textColor: session.passed ? .white : .black))
                Button {
                    onClose()
                } label: {
                    Label("Map", systemImage: "map.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
            }
        }
    }

    /// How many steps must land on the beat to pass.
    private var needed: Int {
        Int((level.passMark * Double(level.steps.count)).rounded(.up))
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.game(.title2))
            Text(label)
                .font(.game(.caption, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
