import Foundation

/// Standard guitar tuning. String 0 is the thick low E, string 5 is the thin high E.
enum Tuning {
    static let open = [40, 45, 50, 55, 59, 64]   // MIDI note numbers
    static let stringNames = ["low E", "A", "D", "G", "B", "high E"]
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

    var midi: Int { Tuning.open[string] + fret }
    var name: String { Pitch.name(midi) }
    var spokenLocation: String {
        "\(Tuning.stringNames[string]) string, " + (fret == 0 ? "open" : "fret \(fret)")
    }
}

struct Chord: Hashable {
    let name: String
    /// Fret for each string, low E first. -1 means the string is not played.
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
