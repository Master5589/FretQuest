import Foundation

/// Which guitar you are learning. Each has its own 200 stages.
enum Track: String, CaseIterable, Identifiable {
    case electric, acoustic

    var id: String { rawValue }
    var title: String { self == .electric ? "Electric" : "Acoustic" }
    var symbol: String { self == .electric ? "bolt.fill" : "guitars.fill" }
    var pitch: String {
        self == .electric
            ? "Riffs, power chords, overdrive, solos and famous tunes."
            : "Open chords, fingerpicking, strumming patterns and songs to sing along to."
    }
}

enum Tier: Int, CaseIterable, Identifiable {
    case easy, intermediate, hard
    case encore   // after Hard: famous tunes on electric, strumming patterns on acoustic

    var id: Int { rawValue }
    func title(for track: Track) -> String {
        ["Easy", "Intermediate", "Hard", track == .electric ? "Famous Tunes" : "Strumming"][rawValue]
    }

    /// Easy stages are played at your own pace. From intermediate on, every
    /// stage has a tempo and each note has to land on its beat.
    var isTimed: Bool { self != .easy }

    func venue(for track: Track) -> String {
        track == .electric
            ? ["The Garage", "The Club", "The Arena", "The Stadium"][rawValue]
            : ["The Campfire", "The Coffeehouse", "The Concert Hall", "The Front Porch"][rawValue]
    }

    func blurb(for track: Track) -> String {
        track == .electric
            ? ["Strings, riffs and power chords", "Pentatonic licks, blues and lead lines", "Speed, exotic scales and the big stage",
               "Famous classical, folk and ragtime tunes, turned up loud"][rawValue]
            : ["Strings, first songs and open chords", "Fuller chords, fingerpicking and folk tunes", "Barre chords, classical pieces and arranging",
               "Strumming patterns, from steady downstrokes to off-beat grooves"][rawValue]
    }
}

/// One thing the player has to play in a challenge.
enum Step {
    case note(FretPos)
    case chord(Chord)

    var label: String {
        switch self {
        case .note(let position): return position.name
        case .chord(let chord): return chord.name
        }
    }

    var pitchClasses: Set<Int> {
        switch self {
        case .note(let position): return [Pitch.pitchClass(position.midi)]
        case .chord(let chord): return chord.pitchClasses
        }
    }
}

/// The interactive part of a lesson card.
enum Demo {
    case notes([FretPos])            // tap the dots to hear each note
    case chords([Chord])             // see the shape, strum it
    case amp(Chord)                  // same chord, clean vs. overdriven
    case bars([(String, Chord)])     // a chord chart, one box per bar
    case pattern(String, [Chord])    // a strumming pattern (see `rhythm`) and the chords it is played on
}

/// Which way a strum goes.
enum Stroke {
    case down, up
    var arrow: String { self == .down ? "↓" : "↑" }
}

struct LessonCard {
    let title: String
    let text: String
    let demo: Demo
}

struct Level: Identifiable {
    var id = 0                // 101-200 and 301-400 electric, 201-300 and 401-500 acoustic; set when the course is assembled
    var tier = Tier.easy      // set when the course is assembled
    let title: String
    let symbol: String        // SF Symbol name
    let skill: String         // shown on the results screen as "You learned"
    let cards: [LessonCard]
    let challenge: String     // name of the riff, tune or progression
    let steps: [Step]
    var startFret = 0         // 0 shows the open strings and the nut
    var fretCount = 5
    var overdrive = false
    var bpm: Int?             // beats per minute; nil means play at your own pace
    var beats: [Double]?      // how long each step lasts, in beats; see `length(ofStep:)`
    var passMark = 0.6        // share of steps that must land on the beat to clear a timed stage
    var strokes: [Stroke]?    // strumming stages: which way each step is strummed
    var lead = 0.0            // beats of silence before the first step, for patterns that start off the beat

    /// Beats of count-in before the first step is due.
    static let countIn = 4.0

    var track: Track { id <= 200 || (301...400).contains(id) ? .electric : .acoustic }
    var number: Int { id - (track == .electric ? 100 : 200) - (id > 300 ? 100 : 0) }
    var tone: StringSynth.Tone { track == .acoustic ? .acoustic : overdrive ? .overdrive : .clean }

    var chords: [Chord] {
        steps.compactMap { if case .chord(let chord) = $0 { return chord } else { return nil } }
    }

    /// The step's name, with its strum direction when it has one: "G ↓".
    func label(ofStep index: Int) -> String {
        steps[index].label + (strokes.map { " " + $0[index].arrow } ?? "")
    }

    /// A note gets one beat and a chord gets a whole bar unless the stage says otherwise.
    func length(ofStep index: Int) -> Double {
        if let beats, index < beats.count { return beats[index] }
        if case .chord = steps[index] { return 4 }
        return 1
    }

    /// The beat each step falls on, counting from 0 for the first step.
    var beatOffsets: [Double] {
        var offsets: [Double] = []
        var beat = lead
        for index in steps.indices {
            offsets.append(beat)
            beat += length(ofStep: index)
        }
        return offsets
    }

    var totalBeats: Double { (beatOffsets.last ?? 0) + (steps.isEmpty ? 0 : length(ofStep: steps.count - 1)) }

    /// The same stage at a set tempo, optionally with a stricter pass mark.
    func tempo(_ bpm: Int, passMark: Double? = nil) -> Level {
        var copy = self
        copy.bpm = bpm
        if let passMark { copy.passMark = passMark }
        return copy
    }

    static func all(for track: Track) -> [Level] { track == .electric ? electric : acoustic }
    var next: Level? {
        let all = Level.all(for: track)
        return all.firstIndex { $0.id == id }.flatMap { $0 + 1 < all.count ? all[$0 + 1] : nil }
    }

    /// Numbers the stages, sets their tier, and gives every timed stage a tempo
    /// that climbs gently through each tier.
    static func course(startingAt base: Int, easy: [Level], intermediate: [Level], hard: [Level], encore: [Level]) -> [Level] {
        var all: [Level] = []
        let tiers: [(Tier, [Level], ClosedRange<Double>)] = [
            (.easy, easy, 0...0), (.intermediate, intermediate, 54...76), (.hard, hard, 72...104), (.encore, encore, 50...96),
        ]
        for (tier, levels, tempos) in tiers {
            for (position, original) in levels.enumerated() {
                var level = original
                // Encore stages were added later: their ids sit above both first courses so saved stars keep their stage.
                level.id = tier == .encore ? base + 200 + position + 1 : base + all.count + 1
                level.tier = tier
                if tier.isTimed {
                    let progress = Double(position) / Double(max(levels.count - 1, 1))
                    var tempo = level.bpm ?? Int(tempos.lowerBound + progress * (tempos.upperBound - tempos.lowerBound))
                    // Steps closer together than half a second cannot be checked reliably.
                    let shortest = level.steps.indices.map { level.length(ofStep: $0) }.min() ?? 1
                    tempo = min(tempo, Int(120 * shortest))
                    level.bpm = tempo
                } else {
                    level.bpm = nil
                }
                all.append(level)
            }
        }
        return all
    }
}

// MARK: Shorthand for writing lessons

/// "F#4" -> MIDI note number.
func midi(_ name: Substring) -> Int {
    let semitones: [Character: Int] = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
    var value = semitones[name.first!]!
    var rest = name.dropFirst()
    if rest.first == "#" { value += 1; rest = rest.dropFirst() }
    return value + 12 * (Int(rest)! + 1)
}

/// Where to play a note: the highest string on which it falls inside the fret
/// window, which is where a guitarist would normally reach for it.
func spot(_ midi: Int, from start: Int = 0, frets: Int = 5) -> FretPos {
    guard let position = spotIfAny(midi, from: start, frets: frets) else {
        fatalError("\(Pitch.name(midi)) (MIDI \(midi)) is outside frets \(start)-\(start + frets)")
    }
    return position
}

func spotIfAny(_ midi: Int, from start: Int, frets: Int) -> FretPos? {
    let allowed = start == 0 ? 0...frets : start...(start + frets - 1)
    for string in (0..<6).reversed() where allowed.contains(midi - Tuning.open[string]) {
        return FretPos(string: string, fret: midi - Tuning.open[string])
    }
    return nil
}

/// Turns note names into fretboard positions: "E4 F#4 G4".
func spots(_ text: String, from start: Int = 0, frets: Int = 5) -> [FretPos] {
    text.split(separator: " ").map { spot(midi($0), from: start, frets: frets) }
}

func at(_ string: Int, _ fret: Int) -> FretPos { FretPos(string: string, fret: fret) }

/// Single notes to play, written as note names.
func pick(_ text: String, from start: Int = 0, frets: Int = 5) -> [Step] {
    spots(text, from: start, frets: frets).map { .note($0) }
}

/// Chords to play, in order.
func strum(_ chords: Chord...) -> [Step] { chords.map { .chord($0) } }

func card(_ title: String, _ text: String, _ demo: Demo) -> LessonCard {
    LessonCard(title: title, text: text, demo: demo)
}

// MARK: Stage builders

/// Interval patterns, in frets above the root.
enum Pattern {
    static let major = [0, 2, 4, 5, 7, 9, 11, 12]
    static let minor = [0, 2, 3, 5, 7, 8, 10, 12]
    static let harmonicMinor = [0, 2, 3, 5, 7, 8, 11, 12]
    static let melodicMinor = [0, 2, 3, 5, 7, 9, 11, 12]
    static let dorian = [0, 2, 3, 5, 7, 9, 10, 12]
    static let phrygian = [0, 1, 3, 5, 7, 8, 10, 12]
    static let lydian = [0, 2, 4, 6, 7, 9, 11, 12]
    static let mixolydian = [0, 2, 4, 5, 7, 9, 10, 12]
    static let locrian = [0, 1, 3, 5, 6, 8, 10, 12]
    static let majorPentatonic = [0, 2, 4, 7, 9, 12]
    static let minorPentatonic = [0, 3, 5, 7, 10, 12]
    static let blues = [0, 3, 5, 6, 7, 10, 12]
    static let wholeTone = [0, 2, 4, 6, 8, 10, 12]
    static let majorTriad = [0, 4, 7, 12]
    static let minorTriad = [0, 3, 7, 12]
    static let dominant7 = [0, 4, 7, 10, 12]
    static let major7 = [0, 4, 7, 11, 12]
    static let minor7 = [0, 3, 7, 10, 12]
    static let diminished7 = [0, 3, 6, 9, 12]
}

/// The order in which a scale or arpeggio is played.
enum RunOrder {
    case upAndDown   // 1 2 3 ... 8 ... 3 2 1
    case threes      // 1 2 3, 2 3 4, 3 4 5 ...
    case fours       // 1 2 3 4, 2 3 4 5 ...
    case thirds      // 1 3, 2 4, 3 5 ...

    func order(_ notes: [Int]) -> [Int] {
        switch self {
        case .upAndDown: return notes + notes.dropLast().reversed()
        case .threes: return (0...(notes.count - 3)).flatMap { notes[$0...($0 + 2)] }
        case .fours: return (0...(notes.count - 4)).flatMap { notes[$0...($0 + 3)] }
        case .thirds: return (0...(notes.count - 3)).flatMap { [notes[$0], notes[$0 + 2]] }
        }
    }
}

/// A stage built from a scale or arpeggio: the card shows its notes, the
/// challenge plays them in the given shape.
func run(_ title: String, _ symbol: String, _ skill: String, _ about: String,
         root: String, _ pattern: [Int], octaves: Int = 1, shape: RunOrder = .upAndDown,
         from start: Int = 0, frets: Int = 5, overdrive: Bool = false, bpm: Int? = nil) -> Level {
    let low = midi(Substring(root))
    var notes: [Int] = []
    for octave in 0..<octaves {
        notes += pattern.dropLast().map { low + 12 * octave + $0 }
    }
    notes.append(low + 12 * octaves)
    let place = { (note: Int) in spot(note, from: start, frets: frets) }
    return Level(title: title, symbol: symbol, skill: skill,
                 cards: [card(title, about, .notes(notes.map(place)))],
                 challenge: title, steps: shape.order(notes).map { .note(place($0)) },
                 startFret: start, fretCount: frets, overdrive: overdrive, bpm: bpm)
}

/// A stage built from a melody. The card shows every note the tune uses.
func tune(_ title: String, _ symbol: String, _ skill: String, _ name: String, _ about: String,
          _ notes: String, beats: [Double]? = nil, bpm: Int? = nil,
          from start: Int = 0, frets: Int = 5, overdrive: Bool = false) -> Level {
    let melody = spots(notes, from: start, frets: frets)
    let palette = Set(melody).sorted { $0.midi < $1.midi }
    return Level(title: title, symbol: symbol, skill: skill,
                 cards: [card(name, about, .notes(palette))],
                 challenge: name, steps: melody.map { .note($0) },
                 startFret: start, fretCount: frets, overdrive: overdrive, bpm: bpm, beats: beats)
}

/// A stage built from a chord progression, shown as a chord chart.
func changes(_ title: String, _ symbol: String, _ skill: String, _ about: String,
             _ bars: [(String, Chord)], frets: Int = 5, overdrive: Bool = false, bpm: Int? = nil) -> Level {
    Level(title: title, symbol: symbol, skill: skill,
          cards: [card(title, about, .bars(bars))],
          challenge: title, steps: bars.map { .chord($0.1) },
          fretCount: frets, overdrive: overdrive, bpm: bpm)
}

/// A stage built from every note of a scale inside one hand position (a "box").
func box(_ title: String, _ symbol: String, _ skill: String, _ about: String,
         notes names: String, from start: Int, frets: Int, overdrive: Bool = true) -> Level {
    let wanted = Set(names.split(separator: " ").map { Pitch.pitchClass(midi(Substring(String($0) + "4"))) })
    let lowest = Tuning.open[0] + start, highest = Tuning.open[5] + start + frets - 1
    let inside = (lowest...highest).filter { wanted.contains(Pitch.pitchClass($0)) }
        .compactMap { spotIfAny($0, from: start, frets: frets) }
    return Level(title: title, symbol: symbol, skill: skill,
                 cards: [card(title, about, .notes(inside))],
                 challenge: title, steps: inside.map { .note($0) },
                 startFret: start, fretCount: frets, overdrive: overdrive)
}

/// A strumming stage. `pattern` is one bar (or more) in eighth notes, played once
/// on each chord: D strums down, U strums up, and - leaves a gap.
func rhythm(_ title: String, _ symbol: String, _ skill: String, _ about: String,
            pattern: String, _ chords: [Chord]) -> Level {
    precondition(pattern.first { !"DU-".contains($0) } == nil, "Bad strumming pattern \(pattern)")
    var steps: [Step] = [], strokes: [Stroke] = [], slots: [Int] = []
    for (bar, chord) in chords.enumerated() {
        for (slot, mark) in pattern.enumerated() where mark != "-" {
            steps.append(.chord(chord))
            strokes.append(mark == "D" ? .down : .up)
            slots.append(bar * pattern.count + slot)
        }
    }
    let end = chords.count * pattern.count
    let beats = slots.indices.map { Double(($0 + 1 < slots.count ? slots[$0 + 1] : end) - slots[$0]) / 2 }
    return Level(title: title, symbol: symbol, skill: skill,
                 cards: [card(title, about, .pattern(pattern, chords))],
                 challenge: title, steps: steps, beats: beats, strokes: strokes, lead: Double(slots[0]) / 2)
}
