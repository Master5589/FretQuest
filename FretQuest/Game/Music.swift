import Foundation

/// A stringed instrument a course is written for. String 0 is drawn at the
/// bottom of the fretboard, like the bottom line of tab: the thick low E on a guitar.
struct Instrument: Equatable {
    let name: String
    let strings: [Int]          // open strings in standard tuning, as MIDI note numbers
    let tunings: [AltTuning]    // the tunings offered for it, standard first

    static let guitar = Instrument(name: "guitar", strings: [40, 45, 50, 55, 59, 64],
                                   tunings: [.standard, .halfStepDown, .dropD, .dadgad, .openG, .openD])
    /// Re-entrant G C E A: the G string is the high G above middle C.
    static let ukulele = Instrument(name: "ukulele", strings: [67, 60, 64, 69], tunings: [.standard, .lowG])
    static let bass = Instrument(name: "bass", strings: [28, 33, 38, 43], tunings: [.standard, .halfStepDown, .dropD])

    /// The lowest note the instrument can play, for the pitch detector.
    var lowest: Int { strings.min()! - 2 }
}

/// A different way to tune the open strings. Offsets are in half steps from standard, string 0 first.
enum AltTuning: String, CaseIterable, Identifiable {
    case standard, halfStepDown, dropD, dadgad, openG, openD, lowG

    var id: String { rawValue }
    var title: String {
        switch self {
        case .standard: return "Standard"
        case .halfStepDown: return "Half step down"
        case .dropD: return "Drop D"
        case .dadgad: return "DADGAD"
        case .openG: return "Open G"
        case .openD: return "Open D"
        case .lowG: return "Low G"
        }
    }

    /// The open strings of an instrument in this tuning, as MIDI notes.
    func strings(for instrument: Instrument) -> [Int] {
        zip(instrument.strings, offsets(for: instrument)).map { $0 + $1 }
    }

    func offsets(for instrument: Instrument) -> [Int] {
        let none = Array(repeating: 0, count: instrument.strings.count)
        switch self {
        case .standard: return none
        case .halfStepDown: return none.map { _ in -1 }
        case .dropD: return [-2] + none.dropFirst()
        case .dadgad: return [-2, 0, 0, 0, -2, -2]
        case .openG: return [-2, -2, 0, 0, 0, -2]
        case .openD: return [-2, 0, 0, -1, -2, -2]
        case .lowG: return [-12, 0, 0, 0]
        }
    }
}

/// The open strings of whatever is being played right now. The game sets these
/// from the course you are on, your tuning and your capo; lessons are always
/// written for standard tuning, so the shapes stay the same and only the sound changes.
enum Tuning {
    static private(set) var open = Instrument.guitar.strings   // MIDI note numbers, string 0 first
    static private(set) var stringNames = names(for: Instrument.guitar.strings)
    /// Frets are counted from the capo, so every shape sounds this many half steps higher.
    static private(set) var capo = 0
    static var count: Int { open.count }

    static func set(_ instrument: Instrument, _ tuning: AltTuning = .standard, capo: Int = 0) {
        open = tuning.strings(for: instrument)
        stringNames = names(for: open)
        self.capo = capo
    }

    /// Runs `body` with an instrument in standard tuning and no capo, then puts things back.
    /// Courses are built this way, so their fret positions never depend on your settings.
    @discardableResult
    static func using<T>(_ instrument: Instrument, _ body: () throws -> T) rethrows -> T {
        let saved = (open, stringNames, capo)
        open = instrument.strings; stringNames = names(for: open); capo = 0
        defer { (open, stringNames, capo) = saved }
        return try body()
    }

    /// "low E" and "high E" when two strings share a name; otherwise just the note name.
    static func names(for strings: [Int]) -> [String] {
        strings.enumerated().map { index, midi in
            let name = Pitch.name(midi)
            let twins = strings.indices.filter { Pitch.name(strings[$0]) == name }
            guard twins.count > 1 else { return name }
            return strings[index] == twins.map { strings[$0] }.min() ? "low \(name)" : "high \(name)"
        }
    }
}

enum Pitch {
    static let names = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]

    static func pitchClass(_ midi: Int) -> Int { ((midi % 12) + 12) % 12 }
    static func name(_ midi: Int) -> String { names[pitchClass(midi)] }
    static func spoken(_ midi: Int) -> String { name(midi).replacingOccurrences(of: "♯", with: " sharp") }

    /// Every semitone multiplies the frequency by the twelfth root of two.
    static func frequency(_ midi: Float) -> Float { 440 * pow(2, (midi - 69) / 12) }
    static func midi(frequency: Float) -> Float { 69 + 12 * log2(frequency / 440) }
}

/// One spot on the fretboard.
struct FretPos: Hashable {
    let string: Int
    let fret: Int   // 0 = open string

    var midi: Int { Tuning.open[string] + Tuning.capo + fret }
    var name: String { Pitch.name(midi) }
    var spokenLocation: String {
        "\(Tuning.stringNames[string]) string, " + (fret == 0 ? "open" : "fret \(fret)")
    }
}

struct Chord: Hashable {
    let name: String
    /// Fret for each string, string 0 first. -1 means the string is not played.
    let frets: [Int]

    /// Where fingers go (open strings need no finger).
    var fingered: [FretPos] {
        frets.indices.filter { frets[$0] > 0 }.map { FretPos(string: $0, fret: frets[$0]) }
    }
    var soundingStrings: [Int] { frets.indices.filter { frets[$0] >= 0 } }
    var mutedStrings: Set<Int> { Set(frets.indices.filter { frets[$0] < 0 }) }
    /// Every string that rings, fretted or open, low string first.
    var positions: [FretPos] { soundingStrings.map { FretPos(string: $0, fret: frets[$0]) } }
    var pitchClasses: Set<Int> { Set(positions.map { Pitch.pitchClass($0.midi) }) }

    /// Common chords a beginner's shape is easily mistaken for, on an instrument with this many strings.
    static func lookAlikes(strings: Int) -> [Chord] {
        strings == 4 ? [Uke.c, Uke.am, Uke.em, Uke.g, Uke.f, Uke.d, Uke.dm, Uke.a] : [em, c, d, am, g, e, a, dm]
    }

    // Open chords
    static let em = Chord(name: "Em", frets: [0, 2, 2, 0, 0, 0])
    static let am = Chord(name: "Am", frets: [-1, 0, 2, 2, 1, 0])
    static let dm = Chord(name: "Dm", frets: [-1, -1, 0, 2, 3, 1])
    static let e = Chord(name: "E", frets: [0, 2, 2, 1, 0, 0])
    static let a = Chord(name: "A", frets: [-1, 0, 2, 2, 2, 0])
    static let d = Chord(name: "D", frets: [-1, -1, 0, 2, 3, 2])
    static let g = Chord(name: "G", frets: [3, 2, 0, 0, 0, 3])
    static let c = Chord(name: "C", frets: [-1, 3, 2, 0, 1, 0])
    static let f = Chord(name: "F", frets: [-1, -1, 3, 2, 1, 1])

    // Sevenths and colours
    static let e7 = Chord(name: "E7", frets: [0, 2, 0, 1, 0, 0])
    static let a7 = Chord(name: "A7", frets: [-1, 0, 2, 0, 2, 0])
    static let d7 = Chord(name: "D7", frets: [-1, -1, 0, 2, 1, 2])
    static let g7 = Chord(name: "G7", frets: [3, 2, 0, 0, 0, 1])
    static let cmaj7 = Chord(name: "Cmaj7", frets: [-1, 3, 2, 0, 0, 0])
    static let am7 = Chord(name: "Am7", frets: [-1, 0, 2, 0, 1, 0])
    static let dm7 = Chord(name: "Dm7", frets: [-1, -1, 0, 2, 1, 1])
    static let dsus4 = Chord(name: "Dsus4", frets: [-1, -1, 0, 2, 3, 3])
    static let dsus2 = Chord(name: "Dsus2", frets: [-1, -1, 0, 2, 3, 0])
    static let b7 = Chord(name: "B7", frets: [-1, 2, 1, 2, 0, 2])
    static let em7 = Chord(name: "Em7", frets: [0, 2, 0, 0, 0, 0])
    static let gmaj7 = Chord(name: "Gmaj7", frets: [3, 2, 0, 0, 0, 2])
    static let cadd9 = Chord(name: "Cadd9", frets: [-1, 3, 2, 0, 3, 0])
    static let dOverFSharp = Chord(name: "D/F♯", frets: [2, 0, 0, 2, 3, 2])

    // Barre chords
    static let bm = Chord(name: "Bm", frets: [-1, 2, 4, 4, 3, 2])
    static let fBarre = Chord(name: "F", frets: [1, 3, 3, 2, 1, 1])
    static let gBarre = Chord(name: "G", frets: [3, 5, 5, 4, 3, 3])
    static let aBarre = Chord(name: "A", frets: [5, 7, 7, 6, 5, 5])
    static let fSharpMinor = Chord(name: "F♯m", frets: [2, 4, 4, 2, 2, 2])
    static let cSharpMinor = Chord(name: "C♯m", frets: [-1, 4, 6, 6, 5, 4])

    // Power chords
    static let e5 = Chord(name: "E5", frets: [0, 2, 2, -1, -1, -1])
    static let f5 = Chord(name: "F5", frets: [1, 3, 3, -1, -1, -1])
    static let g5 = Chord(name: "G5", frets: [3, 5, 5, -1, -1, -1])
    static let a5 = Chord(name: "A5", frets: [-1, 0, 2, 2, -1, -1])
    static let c5 = Chord(name: "C5", frets: [-1, 3, 5, 5, -1, -1])
    static let d5 = Chord(name: "D5", frets: [-1, -1, 0, 2, 3, -1])
    static let d5High = Chord(name: "D5", frets: [-1, 5, 7, 7, -1, -1])
    static let a5High = Chord(name: "A5", frets: [5, 7, 7, -1, -1, -1])
}
