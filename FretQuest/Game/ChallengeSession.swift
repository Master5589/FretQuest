import Foundation
import Observation

enum InputMode: String {
    case touch   // play the on-screen fretboard
    case mic     // play a real guitar, checked through the microphone
    case voice   // hum, whistle or sing each note into the microphone; chords use the touch strum bar
}

/// How a step turned out in a stage that is played to a beat.
enum StepResult {
    case onBeat
    case early
    case late    // played after its beat, or not played at all
}

/// Tracks one run through a level's riff: which step is next, hits, misses and combo.
///
/// Easy stages wait for you. Timed stages do not: every step is due at a set
/// moment, and the run moves on whether or not you played it. All times are in
/// seconds on the device's uptime clock, the same clock audio buffers use.
@Observable
final class ChallengeSession {
    let level: Level

    private(set) var index = 0
    private(set) var misses = 0                  // wrong notes (untimed) or steps off the beat (timed)
    private(set) var stepMisses = 0
    private(set) var combo = 0
    private(set) var bestCombo = 0
    private(set) var hitCount = 0                // changes drive haptics and animation
    private(set) var missCount = 0
    private(set) var wrongCount = 0              // wrong notes or taps only; makes the fretboard shake
    private(set) var placed: Set<FretPos> = []   // fingers down for the current chord (touch mode)
    private(set) var strummed: Set<Int> = []
    private(set) var results: [StepResult] = []  // timed stages: one entry per finished step
    private(set) var startTime: Double?          // timed stages: when the first step is due
    /// Timed stages: how far from its beat each played step landed, in seconds (negative = early).
    @ObservationIgnored private(set) var offsets: [Double] = []

    /// The notes the microphone should check closely for the step being played now.
    var listeningFor: Set<Int> {
        switch current {
        case .note(let position): return [position.midi]
        case .chord(let chord): return chord.positions.first.map { [$0.midi] } ?? []
        case nil: return []
        }
    }
    var nudge: String?

    /// Makes a sound: (where on the fretboard, delay in seconds).
    @ObservationIgnored var play: (FretPos, Double) -> Void = { _, _ in }
    /// The mic is ignored until this time, so the app never grades its own demo.
    @ObservationIgnored var micPausedUntil = 0.0
    /// Listening through the microphone needs a little more slack than a tap on glass.
    @ObservationIgnored var usesMic = false
    /// Singing instead of playing: a note counts when its name matches, in any octave.
    @ObservationIgnored var sings = false
    /// Played on a real instrument through the mic: what earns the mic badge and counts for timing.
    var onRealInstrument: Bool { usesMic && !sings }
    /// Singing the same note twice in a row needs a break (a breath, or another pitch) in between.
    @ObservationIgnored private var voiceNeedsBreak = false

    // How many analysis frames in a row agreed (about 45 ms each).
    @ObservationIgnored private var rightStreak = 0
    @ObservationIgnored private var firstHeard = 0.0
    @ObservationIgnored private var wrongStreak = 0
    @ObservationIgnored private var wrongNote = -1
    @ObservationIgnored private var countedWrongNote = -1
    @ObservationIgnored private var justPlayed: Set<Int> = []       // note names in the step just finished
    @ObservationIgnored private var recentlyPlayed: [Set<Int>] = [] // the last few steps, possibly still ringing

    // When a step shares a note with an earlier one (the same note twice, say),
    // the old sound could pass for the new one. So wait for a new pluck.
    @ObservationIgnored private var needsAttack = false
    @ObservationIgnored private var attack = AttackDetector()
    @ObservationIgnored private var settling = 0
    /// True when the wait for a new pluck is because older sound shares a note with this step.
    @ObservationIgnored private var oldSoundShared = false
    /// True when this step strums the same chord as the one before. The chord is already known to be
    /// right, so a fresh strum landing is enough: no need to wait to recognise the chord again.
    @ObservationIgnored private var repeatStrum = false
    /// True just after a step was skipped: whatever is sounding right now is too old to count.
    @ObservationIgnored private var staleChecks = 0

    init(level: Level) { self.level = level }

    var current: Step? { index < level.steps.count ? level.steps[index] : nil }
    var isFinished: Bool { index >= level.steps.count }

    var fingersPlaced: Bool {
        guard case .chord(let chord) = current else { return false }
        // Strumming stages train the strumming hand, so the chord shape is held for you.
        return level.strokes != nil || placed.isSuperset(of: chord.fingered)
    }

    // MARK: Keeping time

    var isTimed: Bool { level.bpm != nil }
    var secondsPerBeat: Double { 60 / Double(level.bpm ?? 60) }

    /// How far from the beat a step may land and still count, in seconds either side.
    var tolerance: Double {
        let base = min(max(0.3 * secondsPerBeat, 0.15), 0.22)
        return usesMic ? base + 0.08 : base
    }

    /// When a step is due. Nil until the count-in has started.
    func dueTime(_ step: Int) -> Double? {
        guard let startTime, step < level.steps.count else { return nil }
        return startTime + level.beatOffsets[step] * secondsPerBeat
    }

    /// Starts the count-in. The first step is due `Level.countIn` beats later.
    func begin(at now: Double) {
        guard isTimed, startTime == nil else { return }
        startTime = now + Level.countIn * secondsPerBeat
    }

    /// Call often. Moves past any step whose beat has gone by unplayed.
    func tick(_ now: Double) {
        while let due = dueTime(index), let step = current, now > due + tolerance + recognitionTime(step) {
            advance(.late, wasPlayed: false)
        }
    }

    /// How long after a pluck the microphone needs before the step can be
    /// recognised. A step is only given up on once that time has also passed.
    private func recognitionTime(_ step: Step) -> Double {
        guard usesMic else { return 0 }
        switch step {
        case .note(let position): return Self.noteDelay(position.midi) + 0.2
        case .chord: return Self.chordDelay + 0.3
        }
    }

    var onBeatCount: Int { results.filter { $0 == .onBeat }.count }
    /// True once at least one step was really played, on the beat or not. A stage
    /// left to run out on its own does not count as practice.
    var playedAny: Bool { hitCount > 0 || !offsets.isEmpty }
    var accuracy: Double { level.steps.isEmpty ? 0 : Double(onBeatCount) / Double(level.steps.count) }

    /// Easy stages are cleared by finishing them. Timed stages need enough steps on the beat.
    var passed: Bool { isTimed ? accuracy >= level.passMark : true }

    var stars: Int {
        guard isTimed else { return misses <= 1 ? 3 : misses <= 4 ? 2 : 1 }
        guard passed else { return 0 }
        return accuracy >= 0.95 ? 3 : accuracy >= 0.8 ? 2 : 1
    }

    // MARK: Touch fretboard

    func tap(_ position: FretPos, at now: Double) {
        guard let current else { return }
        play(position, 0)
        switch current {
        case .note(let target):
            if position.midi == target.midi { played(at: now) } else { wrong(at: now) }
        case .chord(let chord):
            if chord.fingered.contains(position) { placed.insert(position) } else { wrong() }
        }
    }

    /// `down` is the way the finger was moving when it crossed this string.
    func strum(string: Int, delay: Double, down: Bool, at now: Double) {
        guard case .chord(let chord) = current else { return }
        guard fingersPlaced else {
            nudge = "Put your fingers down for \(chord.name) first."
            return
        }
        guard chord.frets[string] >= 0 else { return }
        play(FretPos(string: string, fret: chord.frets[string]), delay)
        strummed.insert(string)
        guard strummed.isSuperset(of: chord.soundingStrings) else { return }
        if let wanted = level.strokes?[index], wanted != (down ? .down : .up) {
            strummed = []
            wrong(at: now)
            nudge = wanted == .down ? "That went up. This strum goes down." : "That went down. This strum goes up."
        } else if !played(at: now) {
            strummed = []   // far too soon to count; strum again nearer the beat
        }
    }

    // MARK: Real guitar

    func hear(_ frame: AnalysisFrame) {
        guard let current, frame.time >= micPausedUntil else { return }
        if sings { return hearVoice(frame) }
        guard frame.level > PitchDetector.silenceLevel else {
            rightStreak = 0; wrongStreak = 0; countedWrongNote = -1
            needsAttack = false
            return
        }

        var mismatch: Float = 1
        var targetHeard = false
        if case .note(let target) = current {
            mismatch = frame.mismatch(forMidi: target.midi)
            targetHeard = frame.contains(note: target.midi, own: mismatch)
        }

        if staleChecks > 0 {
            // This step only just came up because the last one was skipped. If
            // its note is already sounding, that sound began before its turn,
            // so it cannot count: wait for a fresh pluck.
            staleChecks -= 1
            var alreadySounding = targetHeard
            if case .chord(let chord) = current {
                alreadySounding = ChordMatcher.matches(frame.chroma, target: chord, vocabulary: vocabulary(for: chord))
            }
            if alreadySounding {
                staleChecks = 0
                needsAttack = true
                attack.reset()
            }
        }

        if needsAttack {
            // A new pluck shows up in at least one of four ways; see `AttackDetector`.
            var probe = mismatch
            if case .chord(let chord) = current, let lowest = chord.positions.first {
                probe = frame.mismatch(forMidi: lowest.midi)
            }
            guard !attack.check(frame, mismatch: mismatch, probe: probe).isEmpty else { return }
            needsAttack = false
            if repeatStrum {
                // Same chord again: the new strum itself is the step. Judging the chord would
                // take another third of a second, which is what held fast strumming back.
                heardCurrentStep(at: frame.time - Self.strumDelay)
                return
            }
            // Give the new sound a moment to fill the slice being judged.
            // Chords are judged over a longer slice than single notes.
            if case .chord = current { settling = 4 } else { settling = 2 }
        }
        if settling > 0 {
            settling -= 1
            return
        }

        switch current {
        case .note(let target):
            if targetHeard {
                wrongStreak = 0
                if rightStreak == 0 { firstHeard = frame.time }
                rightStreak += 1
                if rightStreak >= 2 { heardCurrentStep(at: firstHeard - Self.noteDelay(target.midi)) }
                return
            }
            rightStreak = 0
            guard !isTimed else { return }   // timed stages score the beat, not stray notes
            // A wrong note only counts when it is really there (two ringing
            // strings can blend into a phantom pitch), it is held, and it is
            // not just an earlier step still ringing.
            guard let midi = frame.midi, frame.contains(note: Int(midi.rounded())) else {
                wrongStreak = 0
                return
            }
            let heard = Pitch.pitchClass(Int(midi.rounded()))
            if heard == wrongNote { wrongStreak += 1 } else { wrongNote = heard; wrongStreak = 1 }
            if wrongStreak == 6, heard != countedWrongNote, !recentlyPlayed.contains(where: { $0.contains(heard) }) {
                countedWrongNote = heard
                wrong()
            }

        case .chord(let chord):
            if ChordMatcher.matches(frame.chroma, target: chord, vocabulary: vocabulary(for: chord)) {
                if rightStreak == 0 { firstHeard = frame.time }
                rightStreak += 1
                if rightStreak >= 3 { heardCurrentStep(at: firstHeard - Self.chordDelay) }
            } else {
                rightStreak = 0
            }
        }
    }

    /// The chords a strum is compared against: the stage's own, plus common
    /// look-alikes. Without them a one-chord stage compares G against nothing,
    /// and a sloppy shape that is closer to Em would still pass.
    private func vocabulary(for chord: Chord) -> [Chord] {
        level.chords + Chord.lookAlikes(strings: chord.frets.count).filter { $0.pitchClasses != chord.pitchClasses }
    }

    /// Sing mode: one clear pitch, so compare its note name with the target's, ignoring the
    /// octave, within about 40 cents. Chord steps are left to the touch strum bar.
    private func hearVoice(_ frame: AnalysisFrame) {
        guard case .note(let target) = current else { return }
        guard frame.level > PitchDetector.silenceLevel, let midi = frame.midi else {
            rightStreak = 0
            voiceNeedsBreak = false
            return
        }
        let off = (midi - Float(target.midi)).truncatingRemainder(dividingBy: 12)
        let cents = (off > 6 ? off - 12 : off < -6 ? off + 12 : off) * 100
        guard abs(cents) <= 40 else {
            rightStreak = 0
            voiceNeedsBreak = false
            return
        }
        guard !voiceNeedsBreak else { return }
        if rightStreak == 0 { firstHeard = frame.time }
        rightStreak += 1
        if rightStreak >= 3 { heardCurrentStep(at: firstHeard - 0.05) }
    }

    /// Roughly how long after a pluck the detector first recognises a note:
    /// it needs about a dozen cycles of the note plus a short slice of audio.
    static func noteDelay(_ midi: Int) -> Double {
        12 / Double(Pitch.frequency(Float(midi))) + 0.01
    }

    /// Chords are judged over a longer stretch of sound, so they take longer to recognise.
    static let chordDelay = 0.11
    /// A strum shows up as a jump in sound within one slice of audio, about 46 ms; on average half of that has passed.
    static let strumDelay = 0.025

    private func heardCurrentStep(at time: Double) {
        // When older sound shares a note with this step, a detection well ahead
        // of the beat is more likely that old sound than an early attempt, so
        // it is ignored rather than marked early.
        var ignore = false
        if isTimed, oldSoundShared, let due = dueTime(index), time - due < -tolerance { ignore = true }
        if ignore || !played(at: time) {
            // Heard far ahead of its beat: that was not an attempt at this step.
            // Wait for a fresh pluck before listening for it again.
            rightStreak = 0
            needsAttack = true
            attack.reset()
        }
    }

    // MARK: Scoring

    /// The current step was played correctly at this moment.
    /// Returns false if that was too far ahead of the beat to be judged at all.
    @discardableResult
    private func played(at time: Double) -> Bool {
        guard isTimed else {
            advance(.onBeat, wasPlayed: true)
            return true
        }
        guard let due = dueTime(index) else { return false }   // still before the count-in
        let offset = time - due
        // More than a beat early is noodling during a count-in or a long chord, not an attempt.
        if offset < -(tolerance + secondsPerBeat) { return false }
        offsets.append(offset)
        advance(abs(offset) <= tolerance ? .onBeat : offset < 0 ? .early : .late, wasPlayed: true)
        return true
    }

    private func advance(_ result: StepResult, wasPlayed: Bool) {
        let finished = current
        if wasPlayed {
            justPlayed = finished?.pitchClasses ?? []
            recentlyPlayed = Array((recentlyPlayed + [justPlayed]).suffix(4))
        }
        if isTimed { results.append(result) }
        if result == .onBeat {
            combo += 1
            bestCombo = max(bestCombo, combo)
            hitCount += 1
        } else {
            misses += 1
            missCount += 1
            combo = 0
        }
        index += 1
        stepMisses = 0
        // Playing the same chord again? Your fingers are already there.
        if case .chord(let last) = finished, case .chord(let next) = current, last == next {} else { placed = [] }
        strummed = []
        nudge = nil
        rightStreak = 0; wrongStreak = 0; countedWrongNote = -1
        if case .chord(let last) = finished, case .chord(let next) = current, last == next, wasPlayed {
            repeatStrum = true
        } else {
            repeatStrum = false
        }
        needsAttack = oldSoundCouldPass(from: finished, to: current)
        // Singing the same note name again: wait for a breath or a change of pitch first.
        voiceNeedsBreak = sings && wasPlayed && finished.map { !$0.pitchClasses.isDisjoint(with: current?.pitchClasses ?? []) } == true
        oldSoundShared = needsAttack
        staleChecks = wasPlayed ? 0 : 2
        attack.reset()
        settling = 0
    }

    /// Could sound that is still ringing be mistaken for the next step?
    private func oldSoundCouldPass(from last: Step?, to next: Step?) -> Bool {
        guard let last, let next else { return false }
        switch (last, next) {
        case (.chord(let a), .chord(let b)):
            return a == b   // a different chord can't pass; the matcher compares them
        case (_, .note):
            // An open string can ring on for several steps.
            return recentlyPlayed.contains { !$0.isDisjoint(with: next.pitchClasses) }
        default:
            return !next.pitchClasses.isDisjoint(with: last.pitchClasses)
        }
    }

    /// A wrong note or a wrong tap. `now` is given for taps and strums on the touch screen.
    private func wrong(at now: Double? = nil) {
        wrongCount += 1
        stepMisses += 1
        missCount += 1
        if !isTimed {
            misses += 1
            combo = 0
            return
        }
        // In a timed stage the score is about the beat. Through the mic a wrong
        // note simply leaves the step unplayed until its beat passes. On glass a
        // wrong tap costs the step, or tapping every fret near the beat would win.
        guard !usesMic, let now, let due = dueTime(index), now >= due - tolerance - secondsPerBeat else { return }
        advance(.late, wasPlayed: false)
    }
}
