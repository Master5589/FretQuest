import Foundation

/// Every knob and footswitch on a pedalboard. Knobs run from 0 to 1.
struct PedalSettings: Equatable {
    var compressor = false
    var sustain: Float = 0.5

    var wah = false
    var wahPosition: Float = 0.5      // heel (0) to toe (1)

    var overdrive = false
    var overdriveGain: Float = 0.5
    var overdriveTone: Float = 0.6

    var distortion = false
    var distortionGain: Float = 0.6
    var distortionTone: Float = 0.5

    var fuzz = false
    var fuzzAmount: Float = 0.7
    var fuzzTone: Float = 0.5

    var chorus = false
    var chorusRate: Float = 0.3
    var chorusDepth: Float = 0.5

    var tremolo = false
    var tremoloRate: Float = 0.5
    var tremoloDepth: Float = 0.6

    var delay = false
    var delayTime: Float = 0.4
    var delayRepeats: Float = 0.4
    var delayMix: Float = 0.4

    var reverb = false
    var reverbSize: Float = 0.5
    var reverbMix: Float = 0.35
}

/// A guitar effects chain, written from scratch. The signal passes through the
/// effects in the order guitarists usually wire them:
/// compressor, wah, overdrive, distortion, fuzz, chorus, tremolo, delay, reverb, amp.
final class PedalChain {
    private let sampleRate: Float

    // Compressor: follows how loud the signal is.
    private var envelope: Float = 0

    // Wah: a resonant filter whose peak is moved by the pedal.
    private var wahLow: Float = 0
    private var wahBand: Float = 0

    // One low-pass "tone" filter after each kind of drive.
    private var overdriveTone: Float = 0
    private var distortionTone: Float = 0
    private var fuzzTone: Float = 0

    // Chorus: a short delay whose length wobbles.
    private var chorusLine: [Float]
    private var chorusWrite = 0
    private var chorusPhase: Float = 0

    // Tremolo: a volume wobble.
    private var tremoloPhase: Float = 0

    // Delay: a long loop of past sound.
    private var delayLine: [Float]
    private var delayWrite = 0

    // Reverb: four echo loops of different lengths, then two smearing filters.
    private var combs: [[Float]]
    private var combIndex = [0, 0, 0, 0]
    private var combDamp: [Float] = [0, 0, 0, 0]
    private var allpasses: [[Float]]
    private var allpassIndex = [0, 0]

    init(sampleRate: Float) {
        self.sampleRate = sampleRate
        let scale = sampleRate / 44_100
        chorusLine = [Float](repeating: 0, count: Int(0.05 * sampleRate))
        delayLine = [Float](repeating: 0, count: Int(1.2 * sampleRate))
        combs = [1557, 1617, 1491, 1422].map { [Float](repeating: 0, count: Int(Float($0) * scale)) }
        allpasses = [556, 441].map { [Float](repeating: 0, count: Int(Float($0) * scale)) }
    }

    /// Clears every echo and filter, so the old sound does not leak into the new.
    func reset() {
        envelope = 0; wahLow = 0; wahBand = 0
        overdriveTone = 0; distortionTone = 0; fuzzTone = 0
        for i in chorusLine.indices { chorusLine[i] = 0 }
        for i in delayLine.indices { delayLine[i] = 0 }
        for c in combs.indices { for i in combs[c].indices { combs[c][i] = 0 } }
        for a in allpasses.indices { for i in allpasses[a].indices { allpasses[a][i] = 0 } }
        combDamp = [0, 0, 0, 0]
    }

    /// One-pole low-pass coefficient for a cutoff in Hz.
    private func smoothing(_ cutoff: Float) -> Float {
        1 - exp(-2 * Float.pi * cutoff / sampleRate)
    }

    func process(_ buffer: UnsafeMutablePointer<Float>, frames: Int, _ s: PedalSettings) {
        // Work out anything that only depends on the knobs once per block.
        let wahTuning = 2 * sin(Float.pi * (350 * pow(2, s.wahPosition * 2.6)) / sampleRate)
        let overdriveCut = smoothing(800 + s.overdriveTone * 5000)
        let distortionCut = smoothing(1000 + s.distortionTone * 6000)
        let fuzzCut = smoothing(700 + s.fuzzTone * 4000)
        let chorusStep = 2 * Float.pi * (0.2 + s.chorusRate * 2.8) / sampleRate
        let tremoloStep = 2 * Float.pi * (2 + s.tremoloRate * 8) / sampleRate
        let delaySamples = Int((0.08 + s.delayTime * 0.72) * sampleRate)
        let combFeedback = 0.72 + 0.2 * s.reverbSize

        for n in 0..<frames {
            var x = buffer[n]

            if s.compressor {
                // Turn the volume down in proportion to how loud the signal is,
                // then make up the lost level. Quiet tails end up louder: sustain.
                let level = abs(x)
                envelope += (level - envelope) * (level > envelope ? 0.01 : 0.0004)
                x *= (1 + s.sustain * 3) / (1 + s.sustain * 10 * envelope)
            }

            if s.wah {
                // State-variable filter: keeps a narrow band around the pedal's frequency.
                wahLow += wahTuning * wahBand
                let high = x - wahLow - 0.22 * wahBand
                wahBand += wahTuning * high
                x = wahBand * 1.6 + x * 0.15
            }

            if s.overdrive {
                // Soft clipping: the peaks are rounded off smoothly, like a valve amp turned up.
                let driven = tanh(x * (1 + s.overdriveGain * 12))
                overdriveTone += overdriveCut * (driven - overdriveTone)
                x = overdriveTone * 0.5
            }

            if s.distortion {
                // Hard clipping: the peaks are sliced flat.
                let driven = max(-0.6, min(0.6, x * (1 + s.distortionGain * 40)))
                distortionTone += distortionCut * (driven - distortionTone)
                x = distortionTone * 0.55
            }

            if s.fuzz {
                // So much gain that the wave becomes nearly square, and lopsided:
                // the bottom half is squashed more than the top.
                var driven = x * (1 + s.fuzzAmount * 80)
                driven = driven > 0 ? driven / (driven + 0.1) : driven / (0.25 - driven) * 0.8
                fuzzTone += fuzzCut * (driven - fuzzTone)
                x = fuzzTone * 0.4
            }

            if s.chorus {
                // Read a copy from a few milliseconds ago; the gap drifts, so the
                // copy drifts slightly sharp and flat against the original.
                chorusLine[chorusWrite] = x
                chorusPhase += chorusStep
                if chorusPhase > 2 * Float.pi { chorusPhase -= 2 * Float.pi }
                let gap = (0.012 + 0.006 * s.chorusDepth * sin(chorusPhase)) * sampleRate
                var read = Float(chorusWrite) - gap
                if read < 0 { read += Float(chorusLine.count) }
                let i0 = Int(read) % chorusLine.count
                let i1 = (i0 + 1) % chorusLine.count
                let fraction = read - Float(Int(read))
                let copy = chorusLine[i0] * (1 - fraction) + chorusLine[i1] * fraction
                chorusWrite = (chorusWrite + 1) % chorusLine.count
                x = x * 0.65 + copy * 0.65
            }

            if s.tremolo {
                tremoloPhase += tremoloStep
                if tremoloPhase > 2 * Float.pi { tremoloPhase -= 2 * Float.pi }
                x *= 1 - s.tremoloDepth * 0.5 * (1 - cos(tremoloPhase))
            }

            if s.delay {
                var read = delayWrite - delaySamples
                if read < 0 { read += delayLine.count }
                let echo = delayLine[read]
                // Feed part of each echo back in, so it repeats and fades.
                delayLine[delayWrite] = x + echo * s.delayRepeats * 0.75
                delayWrite = (delayWrite + 1) % delayLine.count
                x += echo * s.delayMix
            }

            if s.reverb {
                var wet: Float = 0
                for c in 0..<4 {
                    let out = combs[c][combIndex[c]]
                    // Each trip round the loop loses a little treble, like sound off a wall.
                    combDamp[c] += 0.35 * (out - combDamp[c])
                    combs[c][combIndex[c]] = x * 0.25 + combDamp[c] * combFeedback
                    combIndex[c] = (combIndex[c] + 1) % combs[c].count
                    wet += out
                }
                for a in 0..<2 {
                    let stored = allpasses[a][allpassIndex[a]]
                    let out = stored - wet * 0.5
                    allpasses[a][allpassIndex[a]] = wet + stored * 0.5
                    allpassIndex[a] = (allpassIndex[a] + 1) % allpasses[a].count
                    wet = out
                }
                x += wet * s.reverbMix
            }

            // The amp: a gentle limit so nothing ever clips harshly.
            buffer[n] = tanh(x * 1.2) * 0.8
        }
    }
}
