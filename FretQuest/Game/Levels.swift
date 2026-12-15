import Foundation

/// Which instrument you are learning. Each has its own course of stages.
enum Track: String, CaseIterable, Identifiable, Codable {
    case electric, acoustic, ukulele, bass

    var id: String { rawValue }
    var title: String {
        switch self {
        case .electric: return "Electric"
        case .acoustic: return "Acoustic"
        case .ukulele: return "Ukulele"
        case .bass: return "Bass"
        }
    }
    var symbol: String {
        switch self {
        case .electric: return "bolt.fill"
        case .acoustic: return "guitars.fill"
        case .ukulele: return "sun.max.fill"
        case .bass: return "speaker.wave.3.fill"
        }
    }
    var pitch: String {
        switch self {
        case .electric: return "Rock riffs, power chords, overdrive, solos and shred showpieces."
        case .acoustic: return "Open chords, fingerpicking, strumming patterns and songs to sing along to."
        case .ukulele: return "Four nylon strings, happy chords, island strums and songs everyone knows."
        case .bass: return "Root notes, walking lines, grooves and locking in with the drums."
        }
    }
    var instrument: Instrument {
        switch self {
        case .electric, .acoustic: return .guitar
        case .ukulele: return .ukulele
        case .bass: return .bass
        }
    }
    /// The title for clearing every stage with a real instrument.
    var masterTitle: String {
        switch self {
        case .electric, .acoustic: return "\(title) Guitar Master"
        case .ukulele, .bass: return "\(title) Master"
        }
    }
    /// "guitar", "ukulele" or "bass", for sentences.
    var noun: String { instrument.name }
    var index: Int { Self.allCases.firstIndex(of: self)! }
}

enum Tier: Int, CaseIterable, Identifiable {
    case easy, intermediate, hard
    case encore   // after Hard: famous tunes on electric, strumming patterns on acoustic

    var id: Int { rawValue }
    func title(for track: Track) -> String {
        ["Easy", "Intermediate", "Hard", "Encore"][rawValue]
    }

    /// Easy stages are played at your own pace. From intermediate on, every
    /// stage has a tempo and each note has to land on its beat.
    var isTimed: Bool { self != .easy }

    func venue(for track: Track) -> String {
        [["The Garage", "The Club", "The Arena", "The Stadium"],
         ["The Campfire", "The Coffeehouse", "The Concert Hall", "The Front Porch"],
         ["The Beach", "The Luau", "The Bandstand", "The Ukulele Club"],
         ["The Rehearsal Room", "The Jazz Bar", "The Festival", "The Groove Room"]][track.index][rawValue]
    }

    func blurb(for track: Track) -> String {
        [["Strings, first riffs and power chords", "Pentatonic licks, blues, lead lines and rock riffs", "Speed, exotic scales and heavier riffs",
          "The headline set: the fastest riffs and shred pieces"],
         ["Strings, first songs and open chords", "Fuller chords, fingerpicking, folk tunes and strumming", "Barre chords, classical pieces and harder strums",
          "The finale: whole songs at full tempo"],
         ["Four strings, first chords and first songs", "More chords, melodies and the island strum", "Moving up the neck, minor keys and swing strums",
          "The finale: whole songs and medleys"],
         ["Root notes, the open strings and steady eighths", "Root-fifth lines, walking bass, the blues and first grooves", "Scales up the neck, modes and funk and Latin grooves",
          "The finale: the hardest grooves and bass medleys"]][track.index][rawValue]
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

    /// True when both steps strum the same chord.
    func sameChord(as other: Step) -> Bool {
        if case .chord(let a) = self, case .chord(let b) = other { return a == b }
        return false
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
    var id = 0                // fixed for good: worked out from the course and the title; see `Level.id`
    var number = 0            // the stage's place in its course, from 1; set when the course is assembled
    var tier = Tier.easy      // set when the course is assembled
    let title: String
    let symbol: String        // SF Symbol name
    let skill: String         // shown on the results screen as "You learned"
    let cards: [LessonCard]
    let challenge: String     // name of the riff, tune or progression
    var steps: [Step]
    var startFret = 0         // 0 shows the open strings and the nut
    var fretCount = 5
    var overdrive = false
    var bpm: Int?             // beats per minute; nil means play at your own pace
    var beats: [Double]?      // how long each step lasts, in beats; see `length(ofStep:)`
    var passMark = 0.6        // share of steps that must land on the beat to clear a timed stage
    var strokes: [Stroke]?    // strumming stages: which way each step is strummed
    var lead = 0.0            // beats of silence before the first step, for patterns that start off the beat
    /// Strumming stages only: the fastest tempo the microphone can check every strum at.
    /// The touch strum bar has no such limit, so on glass the stage plays at its full `bpm`.
    var micTempoLimit: Int?

    /// Beats of count-in before the first step is due.
    static let countIn = 4.0

    /// Set only on stages players make themselves, which have no place in a course.
    var customTrack: Track?

    /// A stage's id never changes once it ships, so stars stay on the right stage when stages
    /// are added or moved. It comes from the course and the title (which the tests keep unique),
    /// never from the stage's position. Renaming a shipped stage would move its stars: the
    /// stage-key test fails if one disappears.
    static func id(_ track: Track, _ title: String) -> Int {
        var hash: UInt32 = 2_166_136_261                   // FNV-1a: the same on every device and every launch
        for byte in title.utf8 { hash = (hash ^ UInt32(byte)) &* 16_777_619 }
        return (track.index + 1) * 1_000_000 + Int(hash % 1_000_000)
    }

    var track: Track {
        if let customTrack { return customTrack }
        return Track.allCases[min(max(id / 1_000_000 - 1, 0), Track.allCases.count - 1)]
    }
    var isCustom: Bool { customTrack != nil }
    /// Stages players made: the code that lets someone else play it.
    var shareCode: String?
    /// A seasonal bonus stage: shown only around the holidays, outside the course, and not scored.
    var isHoliday = false

    /// Is it the holiday season (December 1 to January 6)?
    static var isHolidaySeason: Bool {
        let parts = Calendar.current.dateComponents([.month, .day], from: .now)
        return parts.month == 12 || (parts.month == 1 && (parts.day ?? 0) <= 6)
    }

    /// Christmas songs as bonus stages for an instrument. They sit outside the course, so
    /// stars, unlocks and stage numbers never depend on the time of year.
    static func holiday(for track: Track) -> [Level] {
        Tuning.using(track.instrument) {
            Song.carols.flatMap(songStages).map { stage in
                var level = stage
                level.id = -Level.id(track, stage.title)
                level.customTrack = track
                level.isHoliday = true
                level.bpm = nil
                return level
            }
        }
    }
    var tone: StringSynth.Tone { track == .electric ? (overdrive ? .overdrive : .clean) : Self.tone(for: track) }
    static func tone(for track: Track) -> StringSynth.Tone {
        switch track {
        case .acoustic, .ukulele: return .acoustic
        case .bass: return .bass
        case .electric: return .clean
        }
    }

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

    static func all(for track: Track) -> [Level] {
        // Built once, in standard tuning, whatever tuning you have set.
        Tuning.using(track.instrument) {
            switch track {
            case .electric: return electric
            case .acoustic: return acoustic
            case .ukulele: return ukulele
            case .bass: return bass
            }
        }
    }
    var next: Level? {
        let all = Level.all(for: track)
        return all.firstIndex { $0.id == id }.flatMap { $0 + 1 < all.count ? all[$0 + 1] : nil }
    }

    /// `extra` spread evenly through `base`, so new kinds of stage arrive gradually instead of in a block.
    static func woven(_ base: [Level], _ extra: [Level]) -> [Level] {
        guard !extra.isEmpty else { return base }
        var result: [Level] = []
        let every = Double(base.count) / Double(extra.count)
        var next = 0
        for (i, level) in base.enumerated() {
            result.append(level)
            while next < extra.count, Double(i + 1) >= every * Double(next + 1) {
                result.append(extra[next])
                next += 1
            }
        }
        return result + extra[next...]
    }

    /// The stage before this one in its course, or nil for the first stage (and stages you made).
    var previous: Level? {
        guard !isCustom else { return nil }
        let all = Level.all(for: track)
        return all.firstIndex { $0.id == id }.flatMap { $0 > 0 ? all[$0 - 1] : nil }
    }

    /// Numbers the stages, sets their tier, and gives every timed stage a tempo
    /// that climbs gently through each tier. The encore is the finale: it starts
    /// where the hard tier ends and keeps climbing.
    static func course(_ track: Track, easy: [Level], intermediate: [Level], hard: [Level],
                       encore: [Level], tempos: [ClosedRange<Double>] = [54...76, 72...104, 96...120]) -> [Level] {
        var all: [Level] = []
        let tiers: [(Tier, [Level], ClosedRange<Double>)] = [
            (.easy, easy, 0...0), (.intermediate, intermediate, tempos[0]), (.hard, hard, tempos[1]), (.encore, encore, tempos[2]),
        ]
        for (tier, levels, tempos) in tiers {
            for (position, original) in levels.enumerated() {
                var level = original
                level.number = all.count + 1
                level.id = Level.id(track, level.title)
                level.tier = tier
                if tier.isTimed {
                    let progress = Double(position) / Double(max(levels.count - 1, 1))
                    var tempo = level.bpm ?? Int(tempos.lowerBound + progress * (tempos.upperBound - tempos.lowerBound))
                    // Through the mic, steps closer together than half a second cannot be checked reliably.
                    let shortest = level.steps.indices.map { level.length(ofStep: $0) }.min() ?? 1
                    let limit = Int(120 * shortest)
                    if level.strokes != nil {
                        // Strums keep the tier's climbing tempo. Through the mic, a strum of the same chord
                        // only has to be heard landing (about 0.2 s), but a new chord has to be recognised (0.5 s).
                        let changes = level.steps.indices.filter { $0 == 0 || !level.steps[$0].sameChord(as: level.steps[$0 - 1]) }
                        let shortestChange = changes.map { level.length(ofStep: $0) }.min() ?? 1
                        let micLimit = min(Int(120 * shortestChange), Int(300 * shortest))
                        level.micTempoLimit = tempo > micLimit ? micLimit : nil
                    } else {
                        tempo = min(tempo, limit)
                    }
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
    // Re-entrant tunings (a ukulele's high G) are not in pitch order, so go from the highest-sounding string down.
    for string in Tuning.open.indices.sorted(by: { Tuning.open[$0] > Tuning.open[$1] }) where allowed.contains(midi - Tuning.open[string]) {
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
    let lowest = Tuning.open.min()! + start, highest = Tuning.open.max()! + start + frets - 1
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
