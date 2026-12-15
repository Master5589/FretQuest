import Foundation

/// A stage a player wrote: a riff typed as note names or tab, for one course's instrument.
///
/// It travels as a short code ("FQ1-…") that can be pasted into a message, so
/// sharing needs no account and no server: the whole stage is inside the code.
struct CustomStage: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var title: String
    var track: Track
    /// Space-separated notes: names like "E2 F#2 Bb3", or tab as string:fret, such as "6:0 5:2".
    /// Strings are counted the usual way, 1 being the thinnest.
    var notes: String
    /// Beats per minute for a timed stage, or nil to play at your own pace.
    var bpm: Int?

    static let longest = 64
    static let tempos = 40...160

    // MARK: Share codes

    private static let prefix = "FQ1-"

    private struct Payload: Codable {
        let t: String       // title
        let i: String       // track
        let n: String       // notes
        let b: Int?         // bpm
    }

    var code: String {
        let payload = Payload(t: title, i: track.rawValue, n: notes, b: bpm)
        let data = (try? JSONEncoder().encode(payload)) ?? Data()
        let text = data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        return Self.prefix + text
    }

    init(title: String, track: Track, notes: String, bpm: Int? = nil) {
        self.title = title
        self.track = track
        self.notes = notes
        self.bpm = bpm
    }

    /// Reads a share code, wherever it sits in the pasted text. Nil if there is none, or it is damaged.
    init?(code text: String) {
        guard let start = text.range(of: Self.prefix) else { return nil }
        var body = String(text[start.upperBound...].prefix { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" })
            .replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while body.count % 4 != 0 { body += "=" }
        guard let data = Data(base64Encoded: body),
              let payload = try? JSONDecoder().decode(Payload.self, from: data),
              let track = Track(rawValue: payload.i) else { return nil }
        let stage = CustomStage(title: String(payload.t.prefix(40)), track: track, notes: payload.n,
                                bpm: payload.b.map { min(max($0, Self.tempos.lowerBound), Self.tempos.upperBound) })
        guard (try? stage.positions()) != nil else { return nil }
        self = stage
    }

    // MARK: Turning text into a stage

    enum Problem: Error, Equatable {
        case empty
        case tooLong
        case unknown(String)        // not a note name or string:fret
        case outOfRange(String)     // a real note the instrument cannot reach in one place

        var message: String {
            switch self {
            case .empty: return "Type some notes, like E2 G2 A2, or tab like 6:0 6:3 5:0."
            case .tooLong: return "Keep it to \(CustomStage.longest) notes or fewer."
            case .unknown(let token): return "\u{201C}\(token)\u{201D} isn't a note. Use names like F#3 or Bb2, or string:fret like 5:3."
            case .outOfRange(let token): return "\u{201C}\(token)\u{201D} is out of reach on this instrument."
            }
        }
    }

    /// Where each note is played, in standard tuning for the stage's instrument.
    func positions() throws -> [FretPos] {
        let tokens = notes.split(whereSeparator: { $0 == " " || $0 == "," || $0 == "\n" }).map(String.init)
        guard !tokens.isEmpty else { throw Problem.empty }
        guard tokens.count <= Self.longest else { throw Problem.tooLong }
        let instrument = track.instrument
        return try Tuning.using(instrument) {
            // Note names go in the first usual hand position that holds them all.
            let named = tokens.compactMap(Self.midi)
            let start = [0, 5, 7, 3, 9, 12].first { start in named.allSatisfy { spotIfAny($0, from: start, frets: 5) != nil } }
            return try tokens.map { token in
                if let midi = Self.midi(token) {
                    guard let start, let place = spotIfAny(midi, from: start, frets: 5) else { throw Problem.outOfRange(token) }
                    return place
                }
                let parts = token.split(separator: ":")
                guard parts.count == 2, let number = Int(parts[0]), let fret = Int(parts[1]) else { throw Problem.unknown(token) }
                let count = instrument.strings.count
                guard (1...count).contains(number), (0...15).contains(fret) else { throw Problem.outOfRange(token) }
                return FretPos(string: count - number, fret: fret)
            }
        }
    }

    /// "F#3", "Bb2" or "C4" as a MIDI note, or nil.
    static func midi(_ token: String) -> Int? {
        let letters: [Character: Int] = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
        var rest = Substring(token)
        guard let first = rest.first.map({ Character($0.uppercased()) }), var value = letters[first] else { return nil }
        rest = rest.dropFirst()
        if rest.first == "#" || rest.first == "♯" { value += 1; rest = rest.dropFirst() }
        else if rest.first == "b" || rest.first == "♭" { value -= 1; rest = rest.dropFirst() }
        guard let octave = Int(rest), (0...7).contains(octave) else { return nil }
        return value + 12 * (octave + 1)
    }

    /// The stage itself, ready to play. Nil if the notes have a problem.
    var level: Level? {
        guard let places = try? positions() else { return nil }
        let fretted = places.map(\.fret).filter { $0 > 0 }
        let low = fretted.min() ?? 0, high = fretted.max() ?? 0
        // An open string needs the nut on screen, so a stage that mixes open strings with
        // high frets shows the neck from the nut up; otherwise the open note could never be tapped.
        let hasOpen = places.contains { $0.fret == 0 }
        let start = (high <= 5 || hasOpen) ? 0 : low
        let width = start == 0 ? max(5, high) : max(5, high - low + 1)
        let palette = Tuning.using(track.instrument) { Array(Set(places)).sorted { $0.midi < $1.midi } }
        var level = Level(
            title: title, symbol: "pencil.and.scribble",
            skill: "A riff you wrote yourself.",
            cards: [card(title, "Your own stage. Tap each dot to hear the notes it uses, then play it through.", .notes(palette))],
            challenge: title, steps: places.map { .note($0) },
            startFret: start, fretCount: width, bpm: bpm)
        // Stable across launches (hashValue is not): between -1 and -1,000,000, clear of holiday stages.
        level.id = -1 - Level.id(track, id) % 1_000_000
        level.customTrack = track
        level.shareCode = code
        return level
    }
}
