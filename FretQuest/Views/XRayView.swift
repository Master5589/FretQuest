import SwiftUI
import Observation

/// "See how it hears you": the listening code, drawn live. The raw sound, YIN's search for
/// the pitch, the twelve note-name bars a chord is judged by, and the four tests that spot a
/// new pluck. With "Built-in guitar" the synth plays straight into a detector in code, with
/// no microphone, so it works in a silent room or a Simulator.
struct XRayView: View {
    /// Start on the built-in guitar (the tour does), or on the microphone.
    var startWithBuiltIn = true

    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var model = XRayModel()
    @State private var source = XRayModel.Source.builtIn

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Picker("Listen to", selection: $source) {
                    Label("Built-in guitar", systemImage: "guitars.fill").tag(XRayModel.Source.builtIn)
                    Label("Microphone", systemImage: "mic.fill").tag(XRayModel.Source.mic)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 380)
                Spacer(minLength: 0)
                Text(model.status)
                    .font(.game(.footnote, weight: .semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.trailing)
            }

            panel("THE SOUND", "The last 46 milliseconds of sound, as the detector receives it.") {
                Waveform(samples: model.frame.samples.suffix(2048), accent: game.theme.accent)
                    .frame(height: 70)
            }

            HStack(alignment: .top, spacing: 10) {
                panel("FINDING THE PITCH (YIN)",
                      "How different the sound is from itself, shifted by each amount. A dip means it repeats there: that repeat length is the pitch.") {
                    YINCurve(curve: model.frame.yinCurve ?? [], dip: model.frame.yinDip,
                             sampleRate: model.frame.sampleRate, accent: game.theme.accent)
                        .frame(height: 120)
                    Text(model.frame.midi.map { "Heard \(Pitch.name(Int($0.rounded())))\(Int($0.rounded()) / 12 - 1)" } ?? "No clear pitch")
                        .font(.game(.headline))
                }
                panel("JUDGING A CHORD",
                      "How much of the sound falls on each of the 12 note names (bars), against the shape \(model.chord.name) should make (outlines).") {
                    ChromaBars(chroma: model.frame.chroma, template: model.template, accent: game.theme.accent)
                        .frame(height: 120)
                    Text("\(model.chord.name): \(Int((model.similarity * 100).rounded()))% match")
                        .font(.game(.headline))
                }
            }

            panel("SPOTTING A NEW PLUCK",
                  "An old note still ringing must not count as a new one. These are the four tests the game runs; any one lights up for a fresh pluck.") {
                HStack(spacing: 8) {
                    ForEach(AttackDetector.Test.allCases, id: \.self) { test in
                        let lit = model.lit.contains(test)
                        Text(test.rawValue)
                            .font(.game(.subheadline))
                            .foregroundStyle(lit ? .black : .white)
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background(lit ? game.theme.accent : .white.opacity(0.12), in: Capsule())
                            .animation(.easeOut(duration: 0.15), value: lit)
                            .accessibilityLabel("\(test.rawValue), \(lit ? "fired" : "off")")
                    }
                }
            }
        }
        .foregroundStyle(.white)
        .onAppear {
            source = startWithBuiltIn ? .builtIn : .mic
            model.start(source, audio: audio)
        }
        .onChange(of: source) { model.start(source, audio: audio) }
        .onDisappear { model.stop(audio: audio) }
    }

    private func panel<Content: View>(_ title: String, _ caption: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            content()
            Text(caption)
                .font(.game(.caption, weight: .semibold))
                .opacity(0.8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 12)
    }
}

/// Runs the X-ray: feeds frames from the built-in guitar or the microphone, and keeps
/// what the screen draws.
@Observable @MainActor
final class XRayModel {
    enum Source { case builtIn, mic }

    private(set) var frame = AnalysisFrame()
    private(set) var lit: Set<AttackDetector.Test> = []
    private(set) var chord = Chord.em
    private(set) var template: [Float] = []
    private(set) var similarity: Float = 0
    private(set) var status = ""

    @ObservationIgnored private var attack = AttackDetector()
    @ObservationIgnored private var feed: Task<Void, Never>?
    @ObservationIgnored private var target: Step = .note(at(0, 0))
    @ObservationIgnored private var litUntil = 0.0

    func start(_ source: Source, audio: AudioEngine) {
        stop(audio: audio)
        attack.reset()
        switch source {
        case .builtIn: runBuiltIn(audio: audio)
        case .mic: Task { await runMic(audio: audio) }
        }
    }

    func stop(audio: AudioEngine) {
        feed?.cancel()
        feed = nil
        audio.onFrame = nil
        audio.showsWorking = false
        audio.stopMic()
    }

    // MARK: Built-in guitar

    /// A short demo, looped: single notes, then chords. Each step is plucked on the synth you
    /// hear, and on a second, silent synth whose samples go straight into a detector in code.
    private func runBuiltIn(audio: AudioEngine) {
        let steps: [Step] = Tuning.using(.guitar) {
            [.note(at(0, 0)), .note(at(1, 0)), .note(at(2, 2)), .note(at(3, 2)), .note(at(4, 0)), .note(at(5, 3)),
             .chord(.em), .chord(.g), .chord(.c), .chord(.d)]
        }
        status = "The app's own guitar, played straight into the detector. No microphone involved."
        feed = Task { @MainActor [weak self] in
            let rate: Float = 44_100
            let synth = StringSynth(sampleRate: rate)
            synth.setTone(.clean)
            let detector = PitchDetector(sampleRate: rate)
            detector.showsWorking = true
            var buffer = [Float](repeating: 0, count: 2048)
            var slices = 0, index = 0
            let slicesPerStep = 26   // about 1.2 seconds a step
            while !Task.isCancelled {
                if slices % slicesPerStep == 0 {
                    let step = steps[index % steps.count]
                    self?.target = step
                    self?.attack.reset()
                    Tuning.using(.guitar) {
                        switch step {
                        case .note(let place): synth.pluck(place); audio.synth.pluck(place)
                        case .chord(let chord):
                            for (i, place) in chord.positions.enumerated() {
                                synth.pluck(place, after: Double(i) * 0.025)
                            }
                            audio.strum(chord)
                        }
                    }
                    index += 1
                }
                slices += 1
                buffer.withUnsafeMutableBufferPointer { pointer in
                    synth.render(pointer.baseAddress!, frames: pointer.count)
                }
                buffer.withUnsafeBufferPointer { pointer in
                    detector.process(pointer.baseAddress!, count: pointer.count, startTime: CACurrentMediaTime()) { frame in
                        self?.take(frame)
                    }
                }
                try? await Task.sleep(for: .milliseconds(46))
            }
        }
    }

    // MARK: Microphone

    private func runMic(audio: AudioEngine) async {
        audio.showsWorking = true
        await audio.startMic()
        guard audio.micStatus == .listening else {
            status = audio.micStatus == .denied
                ? "Microphone access is off. You can allow it in Settings, or watch the built-in guitar."
                : "No microphone found. Watch the built-in guitar instead."
            return
        }
        status = "Listening through the microphone. Play a note or a chord, or sing."
        audio.onFrame = { [weak self] frame in
            guard let self else { return }
            // Judge against what it seems to be hearing: the nearest note, and the closest common chord.
            if let midi = frame.midi { target = .note(FretPos.nearest(to: Int(midi.rounded()))) }
            take(frame)
        }
    }

    // MARK: Drawing what was heard

    private func take(_ frame: AnalysisFrame) {
        self.frame = frame
        // The chord: the one being played, or the closest common chord to what is heard.
        let candidates = Tuning.using(.guitar) { Chord.lookAlikes(strings: 6) }
        if case .chord(let played) = target {
            chord = played
        } else {
            chord = candidates.max { ChordMatcher.similarity(frame.chroma, ChordMatcher.template(for: $0))
                                   < ChordMatcher.similarity(frame.chroma, ChordMatcher.template(for: $1)) } ?? .em
        }
        template = Tuning.using(.guitar) { ChordMatcher.template(for: chord) }
        similarity = ChordMatcher.similarity(frame.chroma, template)

        guard frame.level > PitchDetector.silenceLevel else {
            if frame.time > litUntil { lit = [] }
            return
        }
        // The same four tests the game runs, against the note being played (or the chord's lowest note).
        let midi: Int
        switch target {
        case .note(let place): midi = Tuning.using(.guitar) { place.midi }
        case .chord(let chord): midi = Tuning.using(.guitar) { chord.positions.first?.midi ?? 40 }
        }
        let mismatch = frame.mismatch(forMidi: midi)
        let fired = attack.check(frame, mismatch: target.isChord ? 1 : mismatch, probe: mismatch)
        if !fired.isEmpty {
            lit = fired
            litUntil = frame.time + 0.35
            attack.reset()   // fresh baselines, so the next pluck can light it up again
        } else if frame.time > litUntil {
            lit = []
        }
    }
}

private extension Step {
    var isChord: Bool { if case .chord = self { return true } else { return false } }
}

private extension FretPos {
    /// Somewhere a note can be played on a guitar, for judging what the mic hears.
    static func nearest(to midi: Int) -> FretPos {
        Tuning.using(.guitar) { spotIfAny(midi, from: 0, frets: 12) ?? at(0, 0) }
    }
}

/// The raw sound, newest on the right.
private struct Waveform: View {
    let samples: ArraySlice<Float>
    let accent: Color

    var body: some View {
        Canvas { context, size in
            guard samples.count > 1 else { return }
            let peak = max(samples.map(abs).max() ?? 0, 0.01)
            var path = Path()
            for (i, sample) in samples.enumerated() {
                let point = CGPoint(x: CGFloat(i) / CGFloat(samples.count - 1) * size.width,
                                    y: size.height / 2 - CGFloat(sample / peak) * size.height / 2 * 0.9)
                if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            context.stroke(path, with: .color(accent), lineWidth: 1.2)
        }
        .accessibilityLabel("Sound wave")
    }
}

/// YIN's curve: low means "the sound repeats after this many samples". The picked dip is marked.
private struct YINCurve: View {
    let curve: [Float]
    let dip: Int?
    let sampleRate: Float
    let accent: Color

    var body: some View {
        Canvas { context, size in
            let shown = Array(curve.dropFirst())
            guard shown.count > 1 else { return }
            let top: Float = 1.5
            func point(_ lag: Int, _ value: Float) -> CGPoint {
                // Low values (the sound repeats) are drawn low, so a dip looks like a dip.
                CGPoint(x: CGFloat(lag) / CGFloat(shown.count) * size.width,
                        y: (1 - CGFloat(min(value, top) / top)) * size.height)
            }
            // The "clear dip" line at 0.2.
            var line = Path()
            line.move(to: CGPoint(x: 0, y: (1 - CGFloat(0.2 / top)) * size.height))
            line.addLine(to: CGPoint(x: size.width, y: (1 - CGFloat(0.2 / top)) * size.height))
            context.stroke(line, with: .color(.white.opacity(0.35)), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            var path = Path()
            for (i, value) in shown.enumerated() {
                if i == 0 { path.move(to: point(i, value)) } else { path.addLine(to: point(i, value)) }
            }
            context.stroke(path, with: .color(.white), lineWidth: 1.2)
            if let dip, dip > 0, dip - 1 < shown.count {
                let mark = point(dip - 1, shown[dip - 1])
                context.fill(Path(ellipseIn: CGRect(x: mark.x - 6, y: mark.y - 6, width: 12, height: 12)), with: .color(accent))
                let hz = Int((sampleRate / Float(dip)).rounded())
                context.draw(Text("\(hz) Hz").font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(accent),
                             at: CGPoint(x: min(mark.x + 30, size.width - 24), y: min(mark.y + 12, size.height - 8)))
            }
        }
        .accessibilityLabel(dip.map { "Pitch found at \(Int((sampleRate / Float($0)).rounded())) hertz" } ?? "No clear pitch")
    }
}

/// Twelve bars, one per note name, with the expected chord shape outlined over them.
private struct ChromaBars: View {
    let chroma: [Float]
    let template: [Float]
    let accent: Color

    var body: some View {
        GeometryReader { geometry in
            let peak = max(chroma.max() ?? 0, 0.01)
            let shapePeak = max(template.max() ?? 0, 0.01)
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(0..<12, id: \.self) { i in
                    VStack(spacing: 2) {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(accent)
                                .frame(height: (geometry.size.height - 16) * CGFloat(chroma[safe: i] / peak))
                            RoundedRectangle(cornerRadius: 3)
                                .strokeBorder(.white.opacity(0.8), lineWidth: 1.5)
                                .frame(height: (geometry.size.height - 16) * CGFloat(template[safe: i] / shapePeak))
                        }
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        Text(Pitch.name(i))
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .frame(height: 14)
                    }
                }
            }
        }
        .accessibilityLabel("Note-name bars")
    }
}

private extension Array where Element == Float {
    subscript(safe index: Int) -> Float { indices.contains(index) ? self[index] : 0 }
}
