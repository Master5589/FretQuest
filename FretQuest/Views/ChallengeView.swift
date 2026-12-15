import SwiftUI

/// The playing part of a stage. Works two ways: tap the on-screen fretboard,
/// or play a real guitar and let the microphone check each note.
///
/// Easy stages wait for you. From intermediate on there is a count-in and a
/// tempo, and every note has to land on its beat.
struct ChallengeView: View {
    let level: Level
    let onFinish: (ChallengeSession) -> Void
    let onClose: () -> Void

    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var session: ChallengeSession
    @State private var run = 0
    @State private var notice: String?

    init(level: Level, onFinish: @escaping (ChallengeSession) -> Void, onClose: @escaping () -> Void) {
        self.level = level
        self.onFinish = onFinish
        self.onClose = onClose
        _session = State(initialValue: ChallengeSession(level: level))
    }

    /// Listening through the microphone: a real instrument, or singing.
    private var usesMic: Bool { game.inputMode != .touch }
    private var sings: Bool { game.inputMode == .voice }
    /// The touch fretboard works without a mic, and in Sing mode for chords, which can't be sung.
    private var canTouch: Bool {
        if case .chord = session.current { return !usesMic || sings }
        return !usesMic
    }

    /// The stage as it is played now. Through the mic a fast strumming stage is
    /// slowed to the fastest tempo the mic can check every strum at.
    private var playable: Level {
        // Only ever slows a stage down: the speed trainer's slower tempo must stay slower.
        guard usesMic, let limit = level.micTempoLimit, let bpm = level.bpm, bpm > limit else { return level }
        var slower = level
        slower.bpm = limit
        return slower
    }
    var body: some View {
        GeometryReader { geometry in
            if geometry.size.width > geometry.size.height, geometry.size.width >= 560 {
                sideways(geometry.size)
            } else {
                upright
            }
        }
        // Only when a count goes up: a restart drops them to zero, and that is not a hit.
        .sensoryFeedback(.success, trigger: session.hitCount) { old, new in new > old }
        .sensoryFeedback(.error, trigger: session.missCount) { old, new in new > old }
        .onDisappear {
            audio.onFrame = nil
            audio.stopMic()
            audio.synth.silence()
        }
        // Switching between touch and microphone starts the stage over.
        .task(id: game.inputMode) {
            await connectInput()
            start()
        }
        // The clock: timed stages move on by themselves when a beat goes by.
        .task(id: run) {
            guard session.isTimed else { return }
            // A light tap on every beat: felt, not heard, so the mic never mistakes it for a note.
            let tap = UIImpactFeedbackGenerator(style: .light), accent = UIImpactFeedbackGenerator(style: .medium)
            var beat = 0
            let beats = Int(Level.countIn + level.totalBeats.rounded(.up))
            while !Task.isCancelled, !session.isFinished {
                let now = CACurrentMediaTime()
                session.tick(now)
                if game.hapticBeat, let first = session.startTime {
                    let countInStart = first - Level.countIn * session.secondsPerBeat
                    while beat < beats, now >= countInStart + Double(beat) * session.secondsPerBeat {
                        if Double(beat) < Level.countIn { accent.impactOccurred() } else { tap.impactOccurred() }
                        beat += 1
                    }
                }
                try? await Task.sleep(for: .milliseconds(15))
            }
        }
        // Tell the microphone which notes to check closely, so that work happens off the main thread.
        .onChange(of: session.index) { audio.watch(session.listeningFor) }
        // A step was played right: say so, and where to go next (VoiceOver, or the spoken coach in headphones).
        .onChange(of: session.hitCount) { old, new in
            guard new > old else { return }
            Coach.heard(next: session.current, speaks: game.spokenCoach && audio.soundCantReachInput)
        }
        .onChange(of: session.isFinished) { _, done in
            guard done else { return }
            let finished = session
            audio.onFrame = nil
            audio.stopMic()
            audio.synth.silence()
            audio.synth.setTone(level.track == .electric ? .clean : level.tone)
            if finished.passed { audio.fanfare() }
            Task {
                try? await Task.sleep(for: .seconds(0.8))
                onFinish(finished)
            }
        }
    }

    // MARK: Layouts

    /// A phone held upright, or a narrow window: everything in one scrolling column.
    private var upright: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                StepChips(level: level, index: session.index, results: session.results, accent: game.theme.accent)
                prompt
                if session.isTimed {
                    BeatBar(session: session, accent: game.theme.accent)
                }
                playArea
                if usesMic { MicHUD(accent: game.theme.accent, clickHint: session.isTimed && !audio.soundCantReachInput) }
                noticeCard
                footer(stacked: false)
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }

    /// Sideways: the fretboard as big as it fits on the left, everything else in a column on the right.
    private func sideways(_ size: CGSize) -> some View {
        VStack(spacing: 10) {
            header
            HStack(alignment: .top, spacing: 14) {
                VStack(spacing: 10) {
                    if session.isTimed {
                        BeatBar(session: session, accent: game.theme.accent)
                    }
                    playArea
                        .environment(\.fretboardFills, true)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                ScrollView {
                    VStack(spacing: 10) {
                        prompt
                        StepChips(level: level, index: session.index, results: session.results, accent: game.theme.accent)
                                if usesMic { MicHUD(accent: game.theme.accent, clickHint: session.isTimed && !audio.soundCantReachInput) }
                        noticeCard
                        footer(stacked: true)
                    }
                }
                .scrollIndicators(.hidden)
                .frame(width: min(300, size.width * 0.34))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(maxWidth: 1100, maxHeight: 720)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var playArea: some View {
        HStack(alignment: .top, spacing: 8) {
            FretboardView(
                startFret: level.startFret, fretCount: level.fretCount,
                dots: dots, muted: mutedStrings, accent: game.theme.accent,
                onTap: canTouch ? { session.tap($0, at: CACurrentMediaTime()) } : nil)
            if canTouch, case .chord(let chord) = session.current {
                StrumStrip(strings: chord.soundingStrings, ready: session.fingersPlaced,
                           accent: game.theme.accent, stroke: level.strokes?[session.index]) { string, delay, down in
                    session.strum(string: string, delay: delay, down: down, at: CACurrentMediaTime())
                }
            }
        }
        .modifier(Shake(animatableData: CGFloat(session.wrongCount)))
        .animation(.linear(duration: 0.35), value: session.wrongCount)
    }

    // MARK: Running the stage

    /// Begins (or restarts) the stage with a fresh score.
    private func start() {
        audio.synth.silence()
        audio.synth.setTone(level.tone)

        let fresh = ChallengeSession(level: playable)
        fresh.usesMic = usesMic
        fresh.sings = sings
        fresh.play = { [audio] position, delay in audio.synth.pluck(position, after: delay) }
        audio.onFrame = usesMic ? { frame in fresh.hear(frame) } : nil
        audio.watch(fresh.listeningFor)
        session = fresh
        run += 1

        Coach.say("\(level.challenge). " + Coach.describe(fresh.current) + (fresh.isTimed ? ". Four-beat count-in." : ""),
                  speaks: game.spokenCoach && audio.soundCantReachInput)
        guard fresh.isTimed else { return }
        if usesMic, !audio.soundCantReachInput {
            // No click through the speaker: the microphone would hear it as a note. Follow the beat bar,
            // or plug in headphones to hear the click.
            fresh.begin(at: CACurrentMediaTime())
        } else if usesMic, game.backingDrums {
            // Headphones on: drums under the riff, so practice sounds like a band.
            audio.startDrums(secondsPerBeat: fresh.secondsPerBeat, countIn: Level.countIn, beats: level.totalBeats)
            fresh.begin(at: CACurrentMediaTime() + audio.outputDelay)
        } else {
            audio.startMetronome(secondsPerBeat: fresh.secondsPerBeat, countIn: Level.countIn, beats: level.totalBeats)
            // The click reaches the speaker a moment after it is scheduled.
            fresh.begin(at: CACurrentMediaTime() + audio.outputDelay)
        }
    }

    private func connectInput() async {
        guard usesMic else {
            audio.stopMic()
            return
        }
        await audio.startMic()
        if audio.micStatus != .listening {
            // Never a dead end: fall back to the touch fretboard.
            notice = audio.micStatus == .denied
                ? "Microphone access is off, so you are on the touch fretboard. You can allow it in Settings."
                : "No microphone was found, so you are on the touch fretboard."
            game.inputMode = .touch
        } else if game.tuning != .standard {
            // Stages are written for standard tuning; a guitar left in Drop D gets its low notes marked wrong.
            notice = "Your tuner is set to \(game.tuning.title). This stage is in standard tuning, so tune back first or some notes will be marked wrong."
        } else if let limit = level.micTempoLimit, (level.bpm ?? 0) > limit {
            notice = "Through the mic this strum is checked at \(limit) BPM, the fastest the mic can follow. On the touch strum bar it runs at \(level.bpm ?? limit)."
        } else {
            notice = nil
        }
    }

    // MARK: Pieces

    private var header: some View {
        @Bindable var game = game
        return HStack(spacing: 10) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.18), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to the map")

            Text(level.challenge)
                .font(.game(.headline))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)

            Picker("How you play", selection: $game.inputMode) {
                Image(systemName: "hand.tap.fill").tag(InputMode.touch)
                    .accessibilityLabel("Touch fretboard")
                Image(systemName: "mic.fill").tag(InputMode.mic)
                    .accessibilityLabel("Real \(level.track.noun) with microphone")
            }
            .pickerStyle(.segmented)
            .frame(width: 110)
        }
    }

    private var prompt: some View {
        VStack(spacing: 4) {
            Text(promptTitle)
                .font(.game(.title))
                .minimumScaleFactor(0.7)
            Text(promptDetail)
                .font(.game(.subheadline, weight: .semibold))
                .multilineTextAlignment(.center)
                .opacity(0.9)
        }
        .frame(maxWidth: .infinity)
        .card(padding: 14)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var noticeCard: some View {
        if audio.soundFailed {
            Label("FretQuest couldn't start its sound, so you won't hear notes or the click. Close any app that's using audio, then come back.",
                  systemImage: "speaker.slash.fill")
                .font(.game(.footnote, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(padding: 12)
        }
        if let notice {
            Text(notice)
                .font(.game(.footnote, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(padding: 12)
        }
    }

    private var promptTitle: String {
        guard let step = session.current else { return "Stage finished" }
        if sings, case .note = step { return "Sing \(level.label(ofStep: session.index))" }
        return "Play \(level.label(ofStep: session.index))"
    }

    private var promptDetail: String {
        switch session.current {
        case nil:
            return "Counting up your score."
        case .note(let position):
            let place = position.spokenLocation
            return place.prefix(1).uppercased() + place.dropFirst()
        case .chord:
            if let stroke = level.strokes?[session.index] {
                // The mic hears the chord and when it lands, not which way your hand moved.
                if usesMic, !sings { return "Strum \(stroke == .down ? "down" : "up") on the beat. Follow the arrows: the mic checks the chord and the timing, not the direction." }
                return session.nudge ?? "Swipe \(stroke == .down ? "down" : "up") the strum bar when the marker reaches the line."
            }
            if usesMic, !sings { return "Strum it on your \(level.track.noun)." }
            if let nudge = session.nudge { return nudge }
            if session.fingersPlaced {
                return session.isTimed ? "Strum when the marker reaches the line." : "Now swipe or tap the strum bar."
            }
            return "Tap the glowing dots, then strum."
        }
    }

    /// The note to play now glows. In a timed stage the note after it is outlined, so you can look ahead.
    private var dots: [FretPos: FretboardView.Dot] {
        var dots: [FretPos: FretboardView.Dot] = [:]
        if session.isTimed, session.index + 1 < level.steps.count,
           case .note(let next) = level.steps[session.index + 1] {
            dots[next] = .init(label: next.name, style: .upcoming)
        }
        switch session.current {
        case nil:
            return [:]
        case .note(let position):
            dots[position] = .init(label: position.name, style: .target)
        case .chord(let chord):
            for position in chord.fingered {
                let placed = session.placed.contains(position) || level.strokes != nil
                dots[position] = .init(label: position.name, style: placed ? .placed : .target)
            }
        }
        return dots
    }

    private var mutedStrings: Set<Int> {
        if case .chord(let chord) = session.current { return chord.mutedStrings }
        return []
    }

    /// Hear it or Restart, and the score. `stacked` puts them one above the other for a narrow column.
    @ViewBuilder
    private func footer(stacked: Bool) -> some View {
        let action = Group {
            if session.isTimed {
                Button {
                    start()
                } label: {
                    Label("Restart", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: stacked ? .infinity : nil)
                }
                .buttonStyle(ArcadeButtonStyle(color: .white))
            } else {
                Button {
                    hearIt()
                } label: {
                    Label("Hear it", systemImage: "speaker.wave.2.fill")
                        .frame(maxWidth: stacked ? .infinity : nil)
                }
                .buttonStyle(ArcadeButtonStyle(color: .white))
                .disabled(session.isFinished)
            }
        }
        let score = VStack(alignment: stacked ? .leading : .trailing, spacing: 2) {
            Text(session.combo > 1 ? "Combo ×\(session.combo)" : " ")
                .font(.game(.headline))
                .foregroundStyle(game.theme.accent)
            Text(scoreLine)
                .font(.game(.footnote, weight: .semibold))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Combo \(session.combo). \(scoreLine)")

        if stacked {
            VStack(alignment: .leading, spacing: 8) {
                score
                action
            }
        } else {
            HStack(spacing: 12) {
                action
                Spacer(minLength: 0)
                score
            }
        }
    }

    private var scoreLine: String {
        session.isTimed
            ? "On the beat: \(session.onBeatCount) of \(session.results.count)"
            : "Misses: \(session.misses)"
    }

    private func hearIt() {
        guard let step = session.current else { return }
        audio.play(step)
        guard usesMic else { return }
        // Don't let the microphone grade the app's own demo: stop listening
        // while it plays, then cut the sound before listening again.
        session.micPausedUntil = CACurrentMediaTime() + 1.6
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            audio.synth.silence()
        }
    }
}

/// The riff as a row of chips: done, now, and still to come.
private struct StepChips: View {
    let level: Level
    let index: Int
    let results: [StepResult]   // empty for untimed stages
    let accent: Color

    private static let hit = Color(red: 0.35, green: 0.95, blue: 0.50)
    private static let offBeat = Color(red: 1.0, green: 0.70, blue: 0.25)

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(level.steps.indices, id: \.self) { i in
                        let done = i < index
                        let good = i >= results.count || results[i] == .onBeat
                        HStack(spacing: 4) {
                            if done {
                                // A tick for a step played right, a cross for one off the beat.
                                Image(systemName: good ? "checkmark" : "xmark")
                                    .font(.system(size: 11, weight: .black))
                            }
                            Text(level.label(ofStep: i))
                                .font(.game(.subheadline))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        // Played notes light up green, so progress reads even with the sound off.
                        .background(
                            i == index ? accent : done ? (good ? Self.hit : Self.offBeat) : Color.white.opacity(0.14),
                            in: Capsule())
                        .foregroundStyle(i == index || done ? .black : .white)
                        .animation(.easeOut(duration: 0.15), value: done)
                        .id(i)
                    }
                }
                .padding(.horizontal, 2)
            }
            .onChange(of: index) { _, new in
                withAnimation { proxy.scrollTo(min(new, level.steps.count - 1), anchor: .center) }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(min(index + 1, level.steps.count)) of \(level.steps.count)")
    }
}

/// The visual metronome. Each coming note slides toward a fixed line and
/// should be played as it arrives. Before the first note it counts you in.
private struct BeatBar: View {
    let session: ChallengeSession
    let accent: Color

    var body: some View {
        TimelineView(.animation) { _ in
            let now = CACurrentMediaTime()
            let beat = session.secondsPerBeat
            let untilStart = (session.startTime ?? now) - now

            ZStack {
                Canvas { context, size in
                    let lineX = size.width * 0.78
                    let beatWidth = size.width * 0.22

                    // The lane, and the zone that counts as on the beat.
                    context.fill(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 14),
                                 with: .color(.black.opacity(0.4)))
                    let zone = CGFloat(session.tolerance / beat) * beatWidth
                    context.fill(Path(CGRect(x: lineX - zone, y: 0, width: zone * 2, height: size.height)),
                                 with: .color(accent.opacity(0.28)))
                    context.fill(Path(CGRect(x: lineX - 1.5, y: 0, width: 3, height: size.height)),
                                 with: .color(.white))

                    // The next few steps, sliding toward the line.
                    for step in session.index..<min(session.index + 5, session.level.steps.count) {
                        guard let due = session.dueTime(step) else { continue }
                        let x = lineX - CGFloat((due - now) / beat) * beatWidth
                        guard x > -20 else { continue }
                        let isCurrent = step == session.index
                        let circle = CGRect(x: x - 17, y: size.height / 2 - 17, width: 34, height: 34)
                        context.fill(Path(ellipseIn: circle), with: .color(isCurrent ? accent : .white.opacity(0.55)))
                        context.draw(
                            Text(session.level.label(ofStep: step))
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundStyle(.black),
                            at: CGPoint(x: x, y: size.height / 2))
                    }
                }

                if untilStart > 0 {
                    // Count-in: 4, 3, 2, 1.
                    Text("\(Int((untilStart / beat).rounded(.up)))")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 18)
                }
            }
        }
        .frame(height: 54)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement()
        .accessibilityLabel("Beat bar. \(session.level.bpm ?? 0) beats per minute. Play each note as it reaches the line.")
    }
}

/// Shows what the microphone hears: loudness, the note, and how in tune it is.
private struct MicHUD: View {
    let accent: Color
    /// Timed stage through the speaker, so no click: say how to get one.
    var clickHint = false
    @Environment(AudioEngine.self) private var audio

    var body: some View {
        let frame = audio.lastFrame
        let cents = frame.midi.map { ($0 - $0.rounded()) * 100 }

        HStack(spacing: 14) {
            Image(systemName: "waveform")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(accent)
                .symbolEffect(.variableColor.iterative, isActive: audio.micStatus == .listening)

            VStack(alignment: .leading, spacing: 8) {
                Text(heard(frame))
                    .font(.game(.headline))
                // Tuning needle: centre is perfectly in tune.
                ZStack {
                    Capsule().fill(.white.opacity(0.2)).frame(width: 160, height: 8)
                    Rectangle().fill(.white).frame(width: 2, height: 16)
                    if let cents {
                        Circle()
                            .fill(abs(cents) < 15 ? Color.green : .orange)
                            .frame(width: 16, height: 16)
                            .offset(x: CGFloat(cents) / 50 * 80)
                            .animation(.easeOut(duration: 0.1), value: cents)
                    }
                }
                .frame(width: 160, height: 16)
                Text(tuning(cents))
                    .font(.game(.caption, weight: .semibold))
                if clickHint {
                    Label("Plug in headphones, or play through an iRig or USB interface, to hear the click.", systemImage: "headphones")
                        .font(.game(.caption, weight: .semibold))
                        .opacity(0.8)
                }
            }
            Spacer(minLength: 0)
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Microphone. \(heard(frame)). \(tuning(cents))")
    }

    private func heard(_ frame: AnalysisFrame) -> String {
        if let midi = frame.midi { return "Hearing \(Pitch.name(Int(midi.rounded())))" }
        return frame.level > PitchDetector.silenceLevel ? "Hearing sound…" : "Listening… play now"
    }

    private func tuning(_ cents: Float?) -> String {
        guard let cents else { return "Play one string to check your tuning" }
        if abs(cents) < 15 { return "In tune" }
        return cents < 0 ? "A little flat" : "A little sharp"
    }
}
