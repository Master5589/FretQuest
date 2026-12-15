import SwiftUI

/// One stage from start to finish: learn it, play it, see how you did.
struct LevelFlowView: View {
    @State var level: Level
    @Environment(GameState.self) private var game
    @Environment(\.closeCover) private var close
    @State private var phase = Phase.lesson
    @State private var finished: ChallengeSession?
    @State private var attempt = 0
    @State private var coinsEarned = 0
    @State private var xpEarned = 0
    @State private var becameMaster = false
    @State private var newStreak: GameState.StreakUpdate?

    enum Phase { case lesson, challenge, results, trainer }

    var body: some View {
        ZStack {
            switch phase {
            case .lesson:
                LessonView(level: level, onStart: { go(.challenge) }, onClose: close)
                    .transition(.opacity)
            case .challenge:
                ChallengeView(level: level, onFinish: { session in
                    // A timed stage only counts once enough of it lands on the beat.
                    let xpBefore = game.xp, wasMaster = game.isMaster
                    coinsEarned = session.passed
                        ? game.record(level: level, stars: session.stars, mode: session.onRealInstrument ? .mic : .touch) : 0
                    // A screen tap and a plucked string reach the app with different delays,
                    // so the timing report only uses real-instrument runs.
                    if session.onRealInstrument { game.recordTiming(session.offsets) }
                    xpEarned = game.xp - xpBefore
                    becameMaster = !wasMaster && game.isMaster
                    // A stage counts as practice once you play something, passed or not.
                    // A timed stage left to run out by itself does not.
                    newStreak = session.playedAny ? game.markPracticed() : nil
                    PracticeReminder.schedule(for: game)
                    finished = session
                    go(.results)
                }, onClose: close)
                .id(attempt)
                .transition(.opacity)
            case .results:
                if let finished {
                    ResultsView(
                        level: level, session: finished, coinsEarned: coinsEarned,
                        xpEarned: xpEarned, becameMaster: becameMaster, newStreak: newStreak,
                        next: level.isCustom ? nil : level.next,
                        onNext: { next in
                            withAnimation(.easeInOut(duration: 0.25)) {
                                level = next
                                phase = .lesson
                            }
                        },
                        onReplay: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                attempt += 1
                                phase = .challenge
                            }
                        },
                        onTrain: { go(.trainer) },
                        onClose: close)
                    .transition(.opacity)
                }
            case .trainer:
                SpeedTrainerView(level: level, onClose: { go(.results) })
                    .transition(.opacity)
            }
        }
        .foregroundStyle(.white)
    }

    private func go(_ next: Phase) {
        withAnimation(.easeInOut(duration: 0.25)) { phase = next }
    }
}

/// Short cards that teach the idea, each with something to tap and hear.
struct LessonView: View {
    let level: Level
    let onStart: () -> Void
    let onClose: () -> Void

    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var page = 0

    private var card: LessonCard { level.cards[page] }
    private var isLast: Bool { page == level.cards.count - 1 }

    var body: some View {
        GeometryReader { geometry in
            if geometry.size.width > geometry.size.height, geometry.size.width >= 560 {
                sideways(geometry.size)
            } else {
                upright
            }
        }
        .onChange(of: page, initial: true) {
            audio.synth.silence()
            audio.synth.setTone(level.tone)
        }
    }

    /// A phone held upright, or a narrow window: one scrolling column.
    private var upright: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    closeButton
                    Spacer()
                    stageName
                    Spacer()
                    Color.clear.frame(width: 44, height: 44)
                }

                VStack(alignment: .leading, spacing: 12) {
                    words
                    DemoView(demo: card.demo, level: level)
                        .id(page)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()

                tempoNote
                pageDots
                buttons(short: false)
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }

    /// Sideways: the words and buttons on the left, the fretboard as big as it fits on the right.
    private func sideways(_ size: CGSize) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    closeButton
                    stageName
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        words
                        tempoNote
                    }
                }
                .scrollIndicators(.hidden)
                pageDots
                    .frame(maxWidth: .infinity)
                buttons(short: true)
            }
            .frame(width: min(340, size.width * 0.4))

            DemoView(demo: card.demo, level: level)
                .id(page)
                .environment(\.fretboardFills, true)
                .card(padding: 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(maxWidth: 1100, maxHeight: 720)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .bold))
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.18), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back to the map")
    }

    private var stageName: some View {
        Text(level.isHoliday ? "\(level.track.title) · Holiday bonus"
             : level.isCustom ? "\(level.track.title) · Your own stage"
                            : "\(level.track.title) · \(level.tier.title(for: level.track)) · Stage \(level.number)")
            .font(.game(.subheadline))
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(level.title.uppercased())
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            Text(card.title)
                .font(.game(.title2))
            Text(card.text)
                .font(.game(.body, weight: .medium))
                .fixedSize(horizontal: false, vertical: true)
            if let bpm = level.bpm {
                // Say up front if the mic plays this stage slower than the touch strum bar does.
                Label(level.micTempoLimit.map { "\(bpm) BPM on the touch strum bar, \($0) BPM through the mic: the fastest it can check every chord change." }
                      ?? "\(bpm) BPM, on the touch fretboard and through the mic.",
                      systemImage: "metronome.fill")
                    .font(.game(.footnote, weight: .semibold))
                    .opacity(0.85)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var tempoNote: some View {
        if let bpm = level.bpm {
            Label("\(bpm) beats per minute. After a four-beat count-in, play each note on its beat. You need \(Int(level.passMark * 100))% on the beat to clear the stage.",
                  systemImage: "metronome.fill")
                .font(.game(.footnote, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(padding: 14)
        }
    }

    private var pageDots: some View {
        HStack(spacing: 8) {
            ForEach(level.cards.indices, id: \.self) { i in
                Capsule()
                    .fill(i == page ? game.theme.accent : .white.opacity(0.3))
                    .frame(width: i == page ? 26 : 10, height: 10)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Card \(page + 1) of \(level.cards.count)")
    }

    /// `short` drops the riff's name from the Play button, for a narrow column.
    private func buttons(short: Bool) -> some View {
        HStack(spacing: 12) {
            if page > 0 {
                Button("Back") { withAnimation(.easeInOut(duration: 0.2)) { page -= 1 } }
                    .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
            }
            Button {
                if isLast { onStart() } else { withAnimation(.easeInOut(duration: 0.2)) { page += 1 } }
            } label: {
                Label(isLast ? (short ? "Play" : "Play: \(level.challenge)") : "Next",
                      systemImage: isLast ? "guitars.fill" : "arrow.right")
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
        }
    }
}

extension Chord {
    func dots(_ style: FretboardView.Style) -> [FretPos: FretboardView.Dot] {
        Dictionary(uniqueKeysWithValues: positions.map { ($0, FretboardView.Dot(label: $0.name, style: style)) })
    }
}

private struct DemoView: View {
    let demo: Demo
    let level: Level

    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var chordIndex = 0

    var body: some View {
        VStack(spacing: 14) {
            switch demo {
            case .notes(let positions):
                board(dots: Dictionary(uniqueKeysWithValues: positions.map {
                    ($0, FretboardView.Dot(label: $0.name, style: .info))
                }))
                playButton("Hear them in order") { audio.play(positions) }

            case .chords(let chords):
                let chord = chords[chordIndex]
                if chords.count > 1 {
                    HStack(spacing: 10) {
                        ForEach(chords.indices, id: \.self) { i in
                            Button(chords[i].name) {
                                chordIndex = i
                                audio.strum(chords[i])
                            }
                            .buttonStyle(ArcadeButtonStyle(
                                color: i == chordIndex ? game.theme.accent : .white.opacity(0.25),
                                textColor: i == chordIndex ? .black : .white))
                            .accessibilityAddTraits(i == chordIndex ? .isSelected : [])
                        }
                    }
                }
                board(dots: chord.dots(.info), muted: chord.mutedStrings)
                playButton("Strum \(chord.name)") { audio.strum(chord) }

            case .amp(let chord):
                board(dots: chord.dots(.info), muted: chord.mutedStrings)
                HStack(spacing: 12) {
                    playButton("Clean") {
                        audio.synth.setTone(.clean)
                        audio.strum(chord)
                    }
                    playButton("Overdrive") {
                        audio.synth.setTone(.overdrive)
                        audio.strum(chord)
                    }
                }

            case .bars(let bars):
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(bars.indices, id: \.self) { i in
                        VStack(spacing: 2) {
                            Text(bars[i].0)
                                .font(.game(.title3))
                            Text(bars[i].1.name)
                                .font(.game(.caption, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Bar \(i + 1): \(bars[i].1.name)")
                    }
                }
                playButton("Hear the pattern") {
                    for (i, bar) in bars.enumerated() {
                        audio.strum(bar.1, after: Double(i) * 0.5)
                    }
                }

            case .pattern(let pattern, let chords):
                let marks = Array(pattern)
                let perBar = marks.count == 6 ? 3 : 4   // six eighths make a waltz bar
                HStack(spacing: 4) {
                    ForEach(marks.indices, id: \.self) { i in
                        VStack(spacing: 2) {
                            Text(marks[i] == "D" ? "↓" : marks[i] == "U" ? "↑" : "·")
                                .font(.game(.title2))
                            Text(i.isMultiple(of: 2) ? "\(i / 2 % perBar + 1)" : "&")
                                .font(.game(.caption, weight: .semibold))
                                .opacity(0.8)
                        }
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(.white.opacity(marks[i] == "-" ? 0.06 : 0.18), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Pattern: " + marks.map { $0 == "D" ? "down" : $0 == "U" ? "up" : "gap" }.joined(separator: ", "))
                Text("Chords: " + chords.map(\.name).reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }.joined(separator: " · "))
                    .font(.game(.subheadline))
                playButton("Hear the pattern") {
                    let eighth = 30 / Double(level.bpm ?? 60)
                    for bar in 0..<min(2, chords.count) {
                        for (i, mark) in marks.enumerated() where mark != "-" {
                            audio.strum(chords[bar], after: Double(bar * marks.count + i) * eighth, up: mark == "U")
                        }
                    }
                }
            }
        }
    }

    private func board(dots: [FretPos: FretboardView.Dot], muted: Set<Int> = []) -> some View {
        FretboardView(startFret: level.startFret, fretCount: level.fretCount, dots: dots, muted: muted,
                      accent: game.theme.accent) { audio.synth.pluck($0) }
    }

    private func playButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: "speaker.wave.2.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(ArcadeButtonStyle(color: .white))
    }
}
