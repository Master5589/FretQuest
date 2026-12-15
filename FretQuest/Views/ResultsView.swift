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
    let newStreak: GameState.StreakUpdate?
    let next: Level?
    let onNext: (Level) -> Void
    let onReplay: () -> Void
    /// Opens the speed trainer on this stage.
    let onTrain: () -> Void
    let onClose: () -> Void

    @Environment(GameState.self) private var game
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var starsShown = 0
    @State private var shareImage: Image?

    /// The words that go with a shared picture: the store link, and the stage's code if a player made it.
    private var shareMessage: String {
        var text = "I just played \(level.title) on FretQuest, the free app that listens to your real \(level.track.noun)."
        if let code = level.shareCode { text += " Play my stage: \(code)" }
        if let store = AppLinks.appStore { text += " \(store.absoluteString)" }
        return text
    }

    /// How early or late this run's notes landed, on average, in milliseconds.
    /// Only for real-instrument runs: a tap on glass has its own delay.
    private var lean: Int? {
        guard session.isTimed, session.onRealInstrument, !session.offsets.isEmpty else { return nil }
        return Int((session.offsets.reduce(0, +) / Double(session.offsets.count) * 1000).rounded())
    }

    private var headline: String {
        guard session.passed else { return "Not on the beat yet" }
        if becameMaster { return "\(level.track.masterTitle)!" }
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
            shareImage = ShareCard.render(level: level, stars: session.stars, streak: game.currentStreak,
                                          lean: lean, onGuitar: session.onRealInstrument, theme: game.theme)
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
                    stat("+\(xpEarned)", "XP")
                } else {
                    stat("+\(xpEarned)", "XP")
                    stat("×\(session.bestCombo)", "best combo")
                    stat("\(session.misses)", session.misses == 1 ? "miss" : "misses")
                }
            }
            if let lean {
                Label("\(TimingDay.describe(lean: lean)) on average.", systemImage: "metronome.fill")
                    .font(.game(.footnote, weight: .semibold))
                    .frame(maxWidth: .infinity)
            }
            if session.passed, !level.isCustom {
                Label(session.onRealInstrument ? "Played on a real \(level.track.noun): this stage earns its mic badge."
                      : game.clearedForReal(level) ? "You've already cleared this one on a real \(level.track.noun)."
                      : "Played on the touch fretboard. Clear it on a real \(level.track.noun) for the mic badge.",
                      systemImage: session.onRealInstrument || game.clearedForReal(level) ? "mic.fill" : "hand.tap.fill")
                    .font(.game(.footnote, weight: .semibold))
                    .frame(maxWidth: .infinity)
            }
            if let newStreak {
                streakNote(newStreak)
                HStack(spacing: 8) {
                    CoinLabel(amount: GameState.coinsPerDay, prefix: "+")
                    Text("for practising today. Every day you play pays.")
                        .font(.game(.footnote, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
            if level.isCustom {
                EmptyView()
            } else if coinsEarned > 0 {
                HStack(spacing: 8) {
                    CoinLabel(amount: coinsEarned, prefix: "+")
                    Text("coins for backgrounds and skins. You have \(game.coins).")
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
                Text("You cleared all \(game.levels.count) stages on a real \(level.track.noun). From here the real work is the part no app can hear: tone, feel, and music of your own.")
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
            } else if !session.passed, session.isTimed {
                // Missed the beat: the best next step is the same part, slower, speeding up as it gets clean.
                Button {
                    onTrain()
                } label: {
                    VStack(spacing: 2) {
                        Label("Slow it down", systemImage: "tortoise.fill")
                        Text("Loop the hard part slower, then speed it up 5 BPM at a time")
                            .font(.game(.caption, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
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
                .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
                Button {
                    onClose()
                } label: {
                    Label("Map", systemImage: "map.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
            }

            HStack(spacing: 12) {
                if session.isTimed, session.passed {
                    Button {
                        onTrain()
                    } label: {
                        Label("Speed trainer", systemImage: "gauge.with.dots.needle.33percent")
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
                }
                if session.passed, let shareImage {
                    ShareLink(item: shareImage, message: Text(shareMessage),
                              preview: SharePreview("\(level.title) on FretQuest", image: shareImage)) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
                }
            }
        }
    }

    /// Today's streak news: a milestone gets its own celebration, and freezes are explained when they matter.
    @ViewBuilder
    private func streakNote(_ update: GameState.StreakUpdate) -> some View {
        let days = update.streak
        VStack(spacing: 4) {
            if update.isMilestone {
                Label("\(days)-day streak!", systemImage: "flame.fill")
                    .font(.game(.title3))
                    .symbolEffect(.bounce, value: days)
                Text(days == 3 ? "Three days in a row. A habit is starting."
                     : days == 7 ? "A whole week. Players who reach a week are far more likely to keep going."
                     : "\(days) days in a row. That is real practice.")
                    .font(.game(.footnote, weight: .semibold))
                    .multilineTextAlignment(.center)
            } else {
                Label(days == 1 ? "Day 1 of your streak. Come back tomorrow for day 2."
                                : "\(days)-day streak! Come back tomorrow for day \(days + 1).",
                      systemImage: "flame.fill")
                    .font(.game(.footnote, weight: .semibold))
            }
            if update.freezesUsed > 0 {
                Label("A streak freeze covered the \(update.freezesUsed == 1 ? "day" : "\(update.freezesUsed) days") you missed.",
                      systemImage: "snowflake")
                    .font(.game(.footnote, weight: .semibold))
            }
            if update.earnedFreeze {
                Label("You earned a streak freeze: miss a day and your streak survives. You have \(game.streakFreezes).",
                      systemImage: "snowflake")
                    .font(.game(.footnote, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
        }
        .foregroundStyle(.orange)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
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
