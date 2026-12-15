import Accelerate
import Foundation

/// What the detector heard in one short slice of audio.
struct AnalysisFrame {
    var time = 0.0                                    // when this slice ended, on the device's uptime clock
    var level: Float = 0                              // loudness (RMS), 0…1
    var brightness: Float = 0                         // how much treble there is; jumps at a new pluck
    var midi: Float? = nil                            // fractional MIDI note, nil if no clear pitch
    var chroma = [Float](repeating: 0, count: 12)     // share of energy in each of the 12 note names

    /// The most recent raw audio, newest sample last, for checking specific notes.
    var samples: [Float] = []
    var sampleRate: Float = 44_100
    /// `mismatch` results worked out ahead of time on the audio thread, by MIDI note.
    var known: [Int: Float] = [:]
    /// For the X-ray screen only: how unlike itself the sound is at each lag (YIN's curve),
    /// and the lag of the dip it picked as the pitch.
    var yinCurve: [Float]? = nil
    var yinDip: Int? = nil

    /// Works out, on the thread that calls it, everything `contains(note:)` needs for these
    /// notes, plus the single pitch the detector heard. Done on the audio thread, this keeps
    /// the heavy part of listening off the main thread.
    mutating func prepare(_ notes: Set<Int>) {
        var wanted = notes
        if let midi { wanted.insert(Int(midi.rounded())) }
        for note in wanted {
            for candidate in [note, note + 12, note + 19] where known[candidate] == nil {
                known[candidate] = mismatch(forMidi: candidate)
            }
        }
    }

    /// Is this note sounding, possibly among other ringing strings?
    /// Pass `own` when you already have this note's mismatch, to save working it out again.
    func contains(note midi: Int, own given: Float? = nil) -> Bool {
        let own = given ?? mismatch(forMidi: midi)
        guard own < 0.65 else { return false }
        // A higher string that is still ringing can pass for part of a lower
        // note: every second overtone of a G lines up with the C below it, and
        // every overtone of an E lines up with the E an octave down. The real
        // note repeats at its own period clearly better than at a half or a
        // third of it, because its fundamental and odd overtones do not fit those.
        let borrowed = min(mismatch(forMidi: midi + 12), mismatch(forMidi: midi + 19))
        return borrowed - own > 0.15
    }

    /// How little of the sound is this note: 0 = nothing but this note,
    /// around 1 = no trace of it.
    ///
    /// A note with pitch period T repeats itself every T samples, and also
    /// every 2T, 3T and so on. So compare the newest slice of audio with the
    /// slices 1 to 12 periods earlier and average how different they are.
    /// Checking many periods back is what tells neighbouring frets apart, and
    /// because only the target's own period is tested, the answer holds up
    /// while other strings are still ringing. A plain "what is the one pitch?"
    /// detector fails there: two ringing strings blend into the pitch of neither.
    func mismatch(forMidi midi: Int) -> Float {
        if let cached = known[midi] { return cached }
        let window = 2048, repeats = 12
        let tolerance: Float = 0.0175   // about 30 cents of mistuning either way
        let period = sampleRate / Pitch.frequency(Float(midi))
        let longest = Float(repeats) * period
        let newest = samples.count - window
        guard newest > Int(longest * (1 + tolerance)) + 2 else { return 1 }

        return samples.withUnsafeBufferPointer { buffer -> Float in
            let base = buffer.baseAddress!
            var newestEnergy: Float = 0
            vDSP_svesq(base + newest, 1, &newestEnergy, vDSP_Length(window))

            var known: [Int: Float] = [:]
            func difference(_ lag: Int) -> Float {
                if let value = known[lag] { return value }
                var distance: Float = 0, energy: Float = 0
                vDSP_distancesq(base + newest - lag, 1, base + newest, 1, &distance, vDSP_Length(window))
                vDSP_svesq(base + newest - lag, 1, &energy, vDSP_Length(window))
                let value = newestEnergy + energy > 0 ? distance / (newestEnergy + energy) : 1
                known[lag] = value
                return value
            }

            // Try every slightly sharp or flat version of the period and keep the best.
            var best: Float = 2
            for stretched in Int(longest * (1 - tolerance))...Int(longest * (1 + tolerance)) + 1 {
                let candidate = Float(stretched) / Float(repeats)
                var total: Float = 0
                for n in 1...repeats { total += difference(Int((Float(n) * candidate).rounded())) }
                best = min(best, total / Float(repeats))
            }
            return best
        }
    }
}

/// Listens to raw microphone samples and works out what is being played.
///
/// Two different questions need two different algorithms:
/// - "Which single note is this?" uses YIN, which finds the delay at which the
///   waveform best matches a shifted copy of itself. That delay is the pitch period.
/// - "Which chord is this?" uses a chromagram: an FFT whose bins are folded
///   into the 12 note names, so a strummed chord shows up as three tall bars.
final class PitchDetector {
    /// Anything quieter than this is treated as silence.
    static let silenceLevel: Float = 0.003
    /// Frequencies counted in the chromagram. Below this, neighbouring notes
    /// are closer together than the FFT can separate; low strings are still
    /// heard through their overtones.
    static let chromaRange: ClosedRange<Float> = 107...1100

    private let sampleRate: Float
    /// Keep YIN's working for the X-ray screen. Off in normal play, where nothing needs it.
    var showsWorking = false
    private var lastCurve: [Float] = []
    private var lastDip: Int?
    /// The lowest pitch worth looking for, in Hz: a little under the instrument's lowest string.
    private let lowest: Float
    private let hop = 2048
    private let yinWindow = 2048
    private let fftSize = PitchDetector.fftLength
    private let log2n: vDSP_Length = 14
    private static let fftLength = 16_384

    private var ring: [Float]
    private var writeIndex = 0
    private var sinceLastFrame = 0
    private var lastInput: Float = 0
    private var lastFiltered: Float = 0

    private let fftSetup: FFTSetup
    private var window: [Float]
    private var binPitchClass: [Int]   // note name for each FFT bin, -1 if outside the guitar's range

    init(sampleRate: Float, lowestMidi: Int = Instrument.guitar.lowest) {
        self.sampleRate = sampleRate
        lowest = min(70, Pitch.frequency(Float(lowestMidi)) * 0.9)
        let size = Self.fftLength
        ring = [Float](repeating: 0, count: size)
        fftSetup = vDSP_create_fftsetup(14, FFTRadix(kFFTRadix2))!
        window = [Float](repeating: 0, count: size)
        vDSP_hann_window(&window, vDSP_Length(size), Int32(vDSP_HANN_NORM))

        binPitchClass = (0..<size / 2).map { bin in
            let frequency = Float(bin) * sampleRate / Float(size)
            guard Self.chromaRange.contains(frequency) else { return -1 }
            return Pitch.pitchClass(Int(Pitch.midi(frequency: frequency).rounded()))
        }
    }

    deinit { vDSP_destroy_fftsetup(fftSetup) }

    /// Feed in audio as it arrives. `onFrame` fires once per `hop` samples.
    /// `startTime` is when the first of these samples was captured.
    func process(_ samples: UnsafePointer<Float>, count: Int, startTime: Double = 0,
                 onFrame: (AnalysisFrame) -> Void) {
        for i in 0..<count {
            // Remove rumble below the guitar's range (handling noise, a constant
            // offset). Anything that never changes would look like it repeats
            // at every pitch at once.
            lastFiltered = samples[i] - lastInput + 0.995 * lastFiltered
            lastInput = samples[i]
            ring[writeIndex] = lastFiltered
            writeIndex = (writeIndex + 1) % fftSize
            sinceLastFrame += 1
            if sinceLastFrame == hop {
                sinceLastFrame = 0
                var frame = analyze()
                frame.time = startTime + Double(i + 1) / Double(sampleRate)
                onFrame(frame)
            }
        }
    }

    private func analyze() -> AnalysisFrame {
        // Unroll the ring buffer so the newest sample is last.
        var recent = [Float](repeating: 0, count: fftSize)
        let tail = fftSize - writeIndex
        recent.replaceSubrange(0..<tail, with: ring[writeIndex...])
        recent.replaceSubrange(tail..<fftSize, with: ring[..<writeIndex])

        var frame = AnalysisFrame()
        recent.withUnsafeBufferPointer {
            vDSP_rmsqv($0.baseAddress! + fftSize - hop, 1, &frame.level, vDSP_Length(hop))
        }
        guard frame.level > Self.silenceLevel else { return frame }

        // Treble content: the size of sample-to-sample jumps relative to the loudness.
        var jumps: Float = 0
        for i in (fftSize - hop)..<fftSize {
            let step = recent[i] - recent[i - 1]
            jumps += step * step
        }
        frame.brightness = (jumps / Float(hop)).squareRoot() / frame.level

        frame.sampleRate = sampleRate
        // Twelve periods of a bass's low E (41 Hz) plus the window: keep the whole buffer.
        frame.samples = recent
        frame.midi = yin(recent)
        if showsWorking {
            frame.yinCurve = lastCurve
            frame.yinDip = lastDip
        }
        frame.chroma = chroma(recent)
        return frame
    }

    // MARK: Single notes (YIN)

    private func yin(_ recent: [Float]) -> Float? {
        let maxLag = Int(sampleRate / lowest)  // lowest pitch we care about
        let minLag = Int(sampleRate / 1300)   // highest: 1300 Hz
        let start = fftSize - yinWindow - maxLag - 1

        // Step 1: how different is the signal from itself, shifted by each lag?
        var difference = [Float](repeating: 0, count: maxLag + 1)
        recent.withUnsafeBufferPointer { buffer in
            let base = buffer.baseAddress! + start
            for lag in 1...maxLag {
                vDSP_distancesq(base, 1, base + lag, 1, &difference[lag], vDSP_Length(yinWindow))
            }
        }

        // Step 2: divide by the running average so small lags don't win by default.
        var normalized = [Float](repeating: 1, count: maxLag + 1)
        var runningSum: Float = 0
        for lag in 1...maxLag {
            runningSum += difference[lag]
            if runningSum > 0 { normalized[lag] = difference[lag] * Float(lag) / runningSum }
        }

        if showsWorking { lastCurve = normalized; lastDip = nil }

        // Step 3: take the first clear dip, then walk to the bottom of it.
        // "Clear" normally means below 0.2. When other strings are still
        // ringing no dip gets that low, so allow anything close to the deepest one.
        let deepest = normalized[minLag...maxLag].min() ?? 1
        guard deepest < 0.5 else { return nil }
        let threshold = max(0.2, deepest + 0.1)
        var lag = max(minLag, 2)
        var best = -1
        while lag < maxLag {
            if normalized[lag] < threshold {
                while lag + 1 < maxLag, normalized[lag + 1] < normalized[lag] { lag += 1 }
                best = lag
                break
            }
            lag += 1
        }
        guard best > 0 else { return nil }
        if showsWorking { lastDip = best }

        // Step 4: fit a parabola through the dip for sub-sample accuracy.
        let a = normalized[best - 1], b = normalized[best], c = normalized[best + 1]
        let curve = a - 2 * b + c
        let shift = curve != 0 ? 0.5 * (a - c) / curve : 0
        return Pitch.midi(frequency: sampleRate / (Float(best) + shift))
    }

    // MARK: Chords (chromagram)

    private func chroma(_ recent: [Float]) -> [Float] {
        let half = fftSize / 2
        var windowed = [Float](repeating: 0, count: fftSize)
        vDSP_vmul(recent, 1, window, 1, &windowed, 1, vDSP_Length(fftSize))

        var real = [Float](repeating: 0, count: half)
        var imaginary = [Float](repeating: 0, count: half)
        var magnitude = [Float](repeating: 0, count: half)

        real.withUnsafeMutableBufferPointer { realPointer in
            imaginary.withUnsafeMutableBufferPointer { imaginaryPointer in
                var split = DSPSplitComplex(realp: realPointer.baseAddress!, imagp: imaginaryPointer.baseAddress!)
                windowed.withUnsafeBufferPointer { pointer in
                    pointer.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: half) {
                        vDSP_ctoz($0, 2, &split, 1, vDSP_Length(half))
                    }
                }
                vDSP_fft_zrip(fftSetup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                vDSP_zvabs(&split, 1, &magnitude, 1, vDSP_Length(half))
            }
        }

        var chroma = [Float](repeating: 0, count: 12)
        for bin in 0..<half where binPitchClass[bin] >= 0 {
            chroma[binPitchClass[bin]] += magnitude[bin]
        }
        let total = chroma.reduce(0, +)
        return total > 0 ? chroma.map { $0 / total } : chroma
    }
}

enum ChordMatcher {
    /// True when the chroma looks like `target` more than any other chord in `vocabulary`.
    static func matches(_ chroma: [Float], target: Chord, vocabulary: [Chord]) -> Bool {
        let score = similarity(chroma, template(for: target))
        guard score >= 0.72 else { return false }
        return vocabulary.allSatisfy { $0 == target || similarity(chroma, template(for: $0)) < score }
    }

    /// The chroma we expect from a chord. A string does not only produce its
    /// own note: its overtones land on other note names too (the 3rd overtone
    /// of E is a B, the 5th is a G sharp), so the template includes them.
    static func template(for chord: Chord) -> [Float] {
        var template = [Float](repeating: 0, count: 12)
        for position in chord.positions {
            let fundamental = Pitch.frequency(Float(position.midi))
            for overtone in 1...5 {
                let frequency = fundamental * Float(overtone)
                guard PitchDetector.chromaRange.contains(frequency) else { continue }
                let note = Pitch.pitchClass(Int(Pitch.midi(frequency: frequency).rounded()))
                template[note] += 1 / Float(overtone)
            }
        }
        return template
    }

    /// Cosine similarity: 1 means the same shape, 0 means nothing in common.
    static func similarity(_ a: [Float], _ b: [Float]) -> Float {
        var dot: Float = 0, aa: Float = 0, bb: Float = 0
        for i in 0..<12 {
            dot += a[i] * b[i]; aa += a[i] * a[i]; bb += b[i] * b[i]
        }
        return aa > 0 && bb > 0 ? dot / (aa * bb).squareRoot() : 0
    }
}
