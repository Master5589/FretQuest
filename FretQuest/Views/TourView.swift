import SwiftUI

/// "New here? Take the 3-minute tour": four short moments that show what FretQuest is,
/// for anyone who wants to see it before choosing an instrument. A riff on the touch
/// fretboard, a timed line with the beat bar, a strummed chord, and the X-ray of how
/// it listens. Nothing here is scored; it ends on the map.
struct TourView: View {
    let onDone: () -> Void

    @Environment(GameState.self) private var game
    @State private var station = 0
    @State private var playing = false
    @State private var attempt = 0

    private struct Station {
        let title: String
        let symbol: String
        let text: String
        let level: Level?
    }

    /// The tour's stages, on an electric guitar in standard tuning.
    private let stations: [Station] = Tuning.using(.guitar) {
        func stage(_ title: String, _ steps: [Step], bpm: Int? = nil, overdrive: Bool = true) -> Level {
            var level = Level(title: title, symbol: "sparkles", skill: "", cards: [FretQuest.card(title, "", .notes([]))],
                              challenge: title, steps: steps, overdrive: overdrive, bpm: bpm)
            level.id = -2_000_000 - Level.id(.electric, title) % 1_000_000
            level.customTrack = Track.electric
            return level
        }
        return [
            Station(title: "Play a riff", symbol: "bolt.fill",
                    text: "Tap the glowing dot on the fretboard each time. It's a real rock riff on the low strings, and the next note always shows you where to go.",
                    level: stage("Garage Stomp", pick("E2 E2 G2 E2 A2 G2 E2 E2"))),
            Station(title: "Now play it on the beat", symbol: "metronome.fill",
                    text: "From the second venue on, every note has a beat. Watch the marker slide along the bar and tap as it reaches the line. Four clicks count you in.",
                    level: stage("On the Beat", pick("A2 C3 D3 E3 D3 C3 A2 A2"), bpm: 70)),
            Station(title: "Strum a chord", symbol: "hand.draw.fill",
                    text: "Tap the glowing dots to put your fingers down, then swipe the strum bar beside the fretboard. E minor, then G.",
                    level: stage("First Chords", strum(.em, .g), overdrive: false)),
            Station(title: "See how it hears you", symbol: "waveform.badge.magnifyingglass",
                    text: "With a real guitar, FretQuest listens through the microphone. This is what it hears: the sound, how it finds the pitch, how it judges a chord, and how it tells a new pluck from an old note still ringing.",
                    level: nil),
        ]
    }

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme, isPaused: playing)
            if playing, let level = stations[station].level {
                ChallengeView(level: level, onFinish: { _ in next() }, onClose: { playing = false })
                    .id(attempt)
                    .transition(.opacity)
            } else if station == stations.count {
                finish
            } else {
                intro(stations[station])
            }
        }
        .foregroundStyle(.white)
        .animation(.easeInOut(duration: 0.25), value: playing)
        .animation(.easeInOut(duration: 0.25), value: station)
    }

    private func intro(_ stop: Station) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("TOUR · \(station + 1) OF \(stations.count)")
                    .font(.game(.caption))
                    .foregroundStyle(game.theme.accent)
                Spacer()
                Button("Skip the tour", action: onDone)
                    .font(.game(.footnote, weight: .semibold))
            }
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: stop.symbol)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(game.theme.accent)
                VStack(alignment: .leading, spacing: 6) {
                    Text(stop.title).font(.game(.title2))
                    Text(stop.text).font(.game(.body, weight: .medium))
                }
                Spacer(minLength: 0)
            }
            if stop.level != nil {
                Button {
                    attempt += 1
                    playing = true
                } label: {
                    Label("Play", systemImage: "play.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            } else {
                XRayView(startWithBuiltIn: true)
                Button(action: next) {
                    Label("Finish the tour", systemImage: "checkmark").frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            }
        }
        .padding(18)
        .frame(maxWidth: 1000)
        .frame(maxHeight: .infinity, alignment: .top)
        .scrollable()
    }

    private var finish: some View {
        VStack(spacing: 14) {
            Mascot(color: game.theme.accent, size: 80)
            Text("That's the idea.")
                .font(.game(.largeTitle))
            VStack(alignment: .leading, spacing: 6) {
                ForEach(stations.indices, id: \.self) { i in
                    Label(stations[i].title, systemImage: "checkmark.circle.fill")
                        .font(.game(.headline))
                }
            }
            Text("Guitar, ukulele and bass each have over 100 more stages, from your first notes to full songs at full speed.")
                .font(.game(.body, weight: .medium))
                .multilineTextAlignment(.center)
            Button(action: onDone) {
                Label("Go to the map", systemImage: "map.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            .frame(maxWidth: 420)
        }
        .padding(24)
        .frame(maxWidth: 700)
    }

    private func next() {
        playing = false
        station += 1
    }
}

/// "I can already play": three quick checks from the course you picked. Passing the riff
/// opens the second venue; passing the chord change and the timed line as well opens the third.
/// Stars earned here count, since these are real stages.
struct PlacementView: View {
    let onDone: () -> Void

    @Environment(GameState.self) private var game
    @State private var index = 0
    @State private var playing = false
    @State private var passed: [Bool] = []
    @State private var attempt = 0

    /// A riff from the end of the first venue, then a chord change and a timed line from the second.
    private var checks: [(name: String, level: Level)] {
        let levels = game.levels
        let easy = levels.filter { $0.tier == .easy }
        let intermediate = levels.filter { $0.tier == .intermediate }
        let allNotes = { (level: Level) in level.chords.isEmpty }
        let riff = easy.last(where: allNotes) ?? easy.last ?? levels[0]
        let chords = intermediate.first { Set($0.chords).count >= 2 }
        let line = intermediate.dropFirst(intermediate.count / 2).first(where: allNotes) ?? intermediate.last ?? riff
        let second = chords ?? intermediate.first(where: allNotes) ?? line
        return [("A riff", riff), (chords == nil ? "A bass line" : "A chord change", second), ("A line on the beat", line)]
    }

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme, isPaused: playing)
            if playing {
                ChallengeView(level: checks[index].level, onFinish: { session in
                    if session.passed {
                        game.record(level: checks[index].level, stars: session.stars, mode: session.onRealInstrument ? .mic : .touch)
                    }
                    passed.append(session.passed)
                    playing = false
                    index += 1
                    if index == checks.count { place() }
                }, onClose: { playing = false })
                .id(attempt)
            } else if index == checks.count {
                summary
            } else {
                intro
            }
        }
        .foregroundStyle(.white)
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PLACEMENT CHECK · \(index + 1) OF \(checks.count)")
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            Text(checks[index].name).font(.game(.title2))
            Text(index == 0
                 ? "Three quick checks to find where you should start. Pass this riff and the second venue opens; pass all three and the third opens too."
                 : "\(checks[index].level.title). Play it on the beat.")
                .font(.game(.body, weight: .medium))
            HStack(spacing: 12) {
                Button {
                    attempt += 1
                    playing = true
                } label: {
                    Label("Play", systemImage: "play.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
                Button {
                    passed.append(false)
                    index += 1
                    if index == checks.count { place() }
                } label: {
                    Text("Skip").frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
            }
        }
        .padding(24)
        .frame(maxWidth: 700)
    }

    private var summary: some View {
        let tier = game.startTier
        return VStack(spacing: 14) {
            Text(tier == .easy ? "Start from the beginning" : "You start at \(tier.venue(for: game.track))")
                .font(.game(.title))
            Text(tier == .easy
                 ? "The first venue moves fast if you already play. Everything you clear opens the next stage."
                 : "Every stage before it is open too, if you want to go back.")
                .font(.game(.body, weight: .medium))
                .multilineTextAlignment(.center)
            Button(action: onDone) {
                Label("Go to the map", systemImage: "map.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            .frame(maxWidth: 420)
        }
        .padding(24)
        .frame(maxWidth: 700)
    }

    private func place() {
        if passed.first == true { game.place(at: .intermediate) }
        if passed.count == 3, passed.allSatisfy({ $0 }) { game.place(at: .hard) }
    }
}

private extension View {
    /// Scrolls when the content is taller than the screen.
    func scrollable() -> some View { ScrollView { self }.scrollIndicators(.hidden) }
}
