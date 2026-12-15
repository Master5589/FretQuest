import Foundation

/// A plucked-string synthesizer built on the Karplus-Strong algorithm.
///
/// There is one voice per guitar string, so a new note on a string replaces
/// the old one, as on a real guitar. Each voice is a short loop holding one
/// pitch period of the plucked string's shape. Every
/// time the loop repeats, neighbouring samples are averaged, which removes a
/// little high-frequency energy, just like a real string losing brightness as
/// it rings. No audio files are needed, so the whole guitar fits in code.
final class StringSynth {
    enum Tone {
        case acoustic    // bright and woody, fades quickly
        case clean       // electric guitar straight into the amp
        case overdrive   // electric guitar with the amp pushed until it clips
        case bass        // bass guitar: round, dark and long
    }

    let sampleRate: Float

    private struct Voice {
        var buffer: [Float]
        var delay: Float = 1      // loop length in samples (fractional, for tuning)
        var write = 0
        var previous: Float = 0
        var damping: Float = 0
        var framesLeft = 0
    }

    private struct Pluck {
        var framesLeft: Int
        var string: Int
        var midi: Int
        var velocity: Float
    }

    private let lock = AudioLock()
    private var voices: [Voice]
    private var pending: [Pluck] = []
    private var tone = Tone.clean
    private var cabinet: Float = 0
    private var lastInput: Float = 0
    private var pendingClicks: [(framesLeft: Int, accent: Bool)] = []
    private var pedals: PedalSettings?
    private let chain: PedalChain
    private var clickLevel: Float = 0
    private var clickPhase: Float = 0
    private var clickStep: Float = 0

    /// A simple drum kit for backing beats.
    enum Drum { case kick, snare, hat }
    private var pendingDrums: [(framesLeft: Int, drum: Drum)] = []
    private var kickLevel: Float = 0, kickPhase: Float = 0, kickFrequency: Float = 0
    private var snareLevel: Float = 0
    private var hatLevel: Float = 0, lastNoise: Float = 0
    private var noiseSeed: UInt32 = 22_222
    private var lastOutput: Float = 0

    init(sampleRate: Float = 44_100) {
        self.sampleRate = sampleRate
        chain = PedalChain(sampleRate: sampleRate)
        let size = Int(sampleRate / 30) + 4   // long enough for a bass, down to 30 Hz
        voices = Array(repeating: Voice(buffer: [Float](repeating: 0, count: size)), count: 6)
    }

    func setTone(_ tone: Tone) {
        lock.lock(); self.tone = tone; lock.unlock()
    }

    /// Routes the guitar through a pedalboard instead of the plain amp. Pass nil to unplug it.
    func setPedals(_ settings: PedalSettings?) {
        lock.lock()
        if pedals == nil || settings == nil { chain.reset() }
        pedals = settings
        lock.unlock()
    }

    /// Schedules a pluck. `seconds` lets a whole strum or riff be queued at once.
    func pluck(_ position: FretPos, after seconds: Double = 0, velocity: Float = 1) {
        lock.lock()
        pending.append(Pluck(framesLeft: Int(seconds * Double(sampleRate)), string: position.string,
                             midi: position.midi, velocity: velocity))
        lock.unlock()
    }

    /// Plucks an exact note on a string, ignoring the capo. The tuner uses this.
    func pluck(midi: Int, string: Int, after seconds: Double = 0) {
        lock.lock()
        pending.append(Pluck(framesLeft: Int(seconds * Double(sampleRate)), string: string, midi: midi, velocity: 1))
        lock.unlock()
    }

    /// Schedules one metronome click. The accented click is higher and louder.
    func click(after seconds: Double, accent: Bool = false) {
        lock.lock()
        pendingClicks.append((Int(seconds * Double(sampleRate)), accent))
        lock.unlock()
    }

    /// Schedules one drum hit.
    func drum(_ drum: Drum, after seconds: Double) {
        lock.lock()
        pendingDrums.append((Int(seconds * Double(sampleRate)), drum))
        lock.unlock()
    }

    func silence() {
        lock.lock()
        pending.removeAll()
        pendingClicks.removeAll()
        pendingDrums.removeAll()
        kickLevel = 0; snareLevel = 0; hatLevel = 0
        for i in voices.indices { voices[i].framesLeft = 0 }
        lock.unlock()
    }

    /// Fills `out` with the next `frames` mono samples. Called on the audio thread.
    func render(_ out: UnsafeMutablePointer<Float>, frames: Int) {
        lock.lock(); defer { lock.unlock() }

        // Each note starts on its exact sample, not at the top of the buffer it falls in:
        // a buffer is 5 to 23 ms, and snapping to it made the beat lumpy.
        var due: [(offset: Int, pluck: Pluck)] = []
        var i = 0
        while i < pending.count {
            if pending[i].framesLeft < frames {
                due.append((max(0, pending[i].framesLeft), pending[i]))
                pending.remove(at: i)
            } else {
                pending[i].framesLeft -= frames
                i += 1
            }
        }
        due.sort { $0.offset < $1.offset }

        for n in 0..<frames { out[n] = 0 }
        var cursor = 0
        for event in due {
            renderVoices(out + cursor, event.offset - cursor)
            start(event.pluck)
            cursor = event.offset
        }
        renderVoices(out + cursor, frames - cursor)

        // The noise burst that starts a string rarely averages to exactly zero,
        // and the string loop holds on to that offset. Filter it out, as the
        // coupling capacitor in a real guitar amp does.
        for n in 0..<frames {
            let input = out[n]
            lastOutput = input - lastInput + 0.995 * lastOutput
            lastInput = input
            out[n] = lastOutput
        }

        if let pedals {
            chain.process(out, frames: frames, pedals)
        } else if tone == .overdrive {
            // Hard gain into a soft clipper, then a low-pass "speaker cabinet".
            for n in 0..<frames {
                let driven = tanh(out[n] * 9) * 0.45
                cabinet += 0.35 * (driven - cabinet)
                out[n] = cabinet
            }
        } else {
            for n in 0..<frames { out[n] = tanh(out[n] * 1.2) * 0.8 }
        }

        // Metronome clicks and drums, mixed in after the amp so they stay clean,
        // each starting on its exact sample.
        let clicks = takeDue(&pendingClicks, frames: frames, offset: \.framesLeft)
        let drums = takeDue(&pendingDrums, frames: frames, offset: \.framesLeft)
        var nextClick = 0, nextDrum = 0
        for n in 0..<frames {
            while nextClick < clicks.count, clicks[nextClick].framesLeft <= n {
                let accent = clicks[nextClick].accent
                clickLevel = accent ? 0.5 : 0.3
                clickStep = 2 * Float.pi * (accent ? 1760 : 1175) / sampleRate
                clickPhase = 0
                nextClick += 1
            }
            while nextDrum < drums.count, drums[nextDrum].framesLeft <= n {
                switch drums[nextDrum].drum {
                case .kick: kickLevel = 0.7; kickFrequency = 120; kickPhase = 0
                case .snare: snareLevel = 0.35
                case .hat: hatLevel = 0.12
                }
                nextDrum += 1
            }
            if clickLevel > 0.001 {
                out[n] += sin(clickPhase) * clickLevel
                clickPhase += clickStep
                clickLevel *= 0.9975
            }
            if kickLevel > 0.001 || snareLevel > 0.001 || hatLevel > 0.001 {
                // A falling sine for the kick, noise for the snare and hi-hat.
                noiseSeed = noiseSeed &* 1_664_525 &+ 1_013_904_223
                let noise = Float(noiseSeed >> 8) / Float(1 << 24) * 2 - 1
                out[n] += sin(kickPhase) * kickLevel
                kickPhase += 2 * Float.pi * kickFrequency / sampleRate
                kickFrequency = max(45, kickFrequency * 0.9993)
                kickLevel *= 0.9993
                out[n] += noise * snareLevel
                snareLevel *= 0.9985
                out[n] += (noise - lastNoise) * hatLevel   // a crude high-pass: only the fizz
                lastNoise = noise
                hatLevel *= 0.996
            }
        }
    }

    /// Removes the events that start inside this buffer and returns them in order;
    /// counts the rest down by one buffer.
    private func takeDue<Event>(_ events: inout [Event], frames: Int, offset: WritableKeyPath<Event, Int>) -> [Event] {
        var due: [Event] = []
        var i = 0
        while i < events.count {
            if events[i][keyPath: offset] < frames {
                due.append(events[i])
                events.remove(at: i)
            } else {
                events[i][keyPath: offset] -= frames
                i += 1
            }
        }
        return due.sorted { $0[keyPath: offset] < $1[keyPath: offset] }
    }

    /// Every ringing string, for `frames` samples starting at `out`.
    private func renderVoices(_ out: UnsafeMutablePointer<Float>, _ frames: Int) {
        guard frames > 0 else { return }
        for v in voices.indices where voices[v].framesLeft > 0 {
            renderVoice(v, out, frames)
        }
    }

    private func start(_ pluck: Pluck) {
        let index = pluck.string
        let frequency = Pitch.frequency(Float(pluck.midi))
        // The averaging filter adds half a sample of delay, so subtract it to stay in tune.
        voices[index].delay = sampleRate / frequency - 0.5
        // Lose half the volume after `halfLife` seconds, whatever the pitch.
        let acoustic = tone == .acoustic
        let halfLife: Float = tone == .bass ? 1.3 : acoustic ? (frequency < 150 ? 0.7 : 0.45) : (frequency < 150 ? 0.9 : 0.6)
        voices[index].damping = pow(0.5, 1 / (halfLife * frequency))
        voices[index].previous = 0
        voices[index].framesLeft = Int(sampleRate * 4)

        // The pluck itself. A string pulled aside at one fifth of its length and
        // let go sends a lopsided pulse up and down the string, so load the
        // loop with that pulse shape. It is then low-passed so the overtones
        // fade the higher they go, and scaled to full volume. An acoustic
        // guitar keeps more of its overtones, so it sounds brighter.
        let cutoff = acoustic ? max(1500, frequency * 12) : tone == .bass ? max(350, frequency * 6) : max(600, frequency * 5)
        let smoothing = 1 - exp(-2 * Float.pi * cutoff / sampleRate)
        let period = sampleRate / frequency
        let size = voices[index].buffer.count
        let write = voices[index].write
        var smooth: Float = 0
        var peak: Float = 0
        // Fill oldest sample first so the low-pass has settled by the newest ones.
        for age in stride(from: size - 1, through: 0, by: -1) {
            let phase = Float(size - age).truncatingRemainder(dividingBy: period) / period
            let pulse: Float = phase < 0.2 ? 1 : -0.25   // averages to zero
            smooth += smoothing * (pulse - smooth)
            voices[index].buffer[(write - 1 - age + 2 * size) % size] = smooth
            if age < Int(period) + 2 { peak = max(peak, abs(smooth)) }
        }
        let gain = pluck.velocity / max(peak, 0.001)
        for i in voices[index].buffer.indices { voices[index].buffer[i] *= gain }
    }

    private func renderVoice(_ index: Int, _ out: UnsafeMutablePointer<Float>, _ frames: Int) {
        let count = min(frames, voices[index].framesLeft)
        let delay = voices[index].delay
        let damping = voices[index].damping
        var write = voices[index].write
        var previous = voices[index].previous

        voices[index].buffer.withUnsafeMutableBufferPointer { buffer in
            let size = buffer.count
            for n in 0..<count {
                var read = Float(write) - delay
                if read < 0 { read += Float(size) }
                let i0 = min(Int(read), size - 1)
                let i1 = i0 + 1 == size ? 0 : i0 + 1
                let fraction = read - Float(i0)
                let sample = buffer[i0] * (1 - fraction) + buffer[i1] * fraction

                buffer[write] = damping * 0.5 * (sample + previous)
                previous = sample
                write = write + 1 == size ? 0 : write + 1
                out[n] += sample * 0.3
            }
        }

        voices[index].write = write
        voices[index].previous = previous
        voices[index].framesLeft -= count
    }
}
