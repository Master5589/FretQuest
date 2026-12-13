import Foundation

// Builders for the ukulele and bass courses. They place every note on whatever
// instrument `Tuning` holds while the course is built, and leave out anything
// that will not fit in one hand position instead of stopping the app.
// The course tests check that each tier still ends up full.

/// The tune moved by whole octaves until it fits one hand position, with where that position starts.
func fitted(_ notes: String) -> (notes: String, start: Int)? {
    for shift in [0, 12, -12, 24, -24, 36, -36] {
        if let moved = transposed(notes, by: shift), let start = handPosition(moved) { return (moved, start) }
    }
    return nil
}

/// A melody stage in the first hand position that holds it, moved by octaves if it has to be.
func melody(_ title: String, _ symbol: String, _ skill: String, _ name: String, _ about: String,
            _ notes: String, beats: [Double]? = nil, overdrive: Bool = false) -> Level? {
    guard let place = fitted(notes) else { return nil }
    return tune(title, symbol, skill, name, about, place.notes, beats: beats, from: place.start, overdrive: overdrive)
}

/// A scale or arpeggio stage, in the first hand position that holds every note.
func scale(_ title: String, _ symbol: String, _ skill: String, _ about: String,
           root: String, _ pattern: [Int], shape: RunOrder = .upAndDown) -> Level? {
    let notes = pattern.map { midi(Substring(root)) + $0 }
    guard let start = [0, 5, 7, 3, 9, 2, 12].first(where: { start in
        notes.allSatisfy { spotIfAny($0, from: start, frets: 5) != nil }
    }) else { return nil }
    return run(title, symbol, skill, about, root: root, pattern, shape: shape, from: start, frets: 5)
}

/// A song from the library, in the first hand position that holds it. Empty if it will not fit.
func songStages(_ song: Song) -> [Level] {
    guard let place = fitted(song.notes) else { return [] }
    return [tune(song.title, song.symbol, song.skill, song.name, song.about, place.notes,
                 beats: song.beats, from: place.start)]
}

/// Several songs back to back, if together they fit one hand position.
func bossStage(_ title: String, _ about: String, _ songs: [Song]) -> Level? {
    let notes = songs.map(\.notes).joined(separator: " ")
    let beats = songs.flatMap { $0.beats ?? Array(repeating: 1, count: $0.notes.split(separator: " ").count) }
    guard let place = fitted(notes) else { return nil }
    return tune("Boss Stage: \(title)", "crown.fill", "Playing several tunes back to back without stopping.",
                title, about, place.notes, beats: beats, from: place.start)
}

/// A first look at one chord: the shape on the card, then four strums.
func chordStage(_ chord: Chord, _ symbol: String, _ skill: String, _ about: String) -> Level {
    Level(title: "The \(chord.name) Chord", symbol: symbol, skill: skill,
          cards: [card(chord.name, about, .chords([chord]))],
          challenge: "\(chord.name), four strums", steps: Array(repeating: .chord(chord), count: 4))
}

/// A chord progression stage, one strum per bar.
func progression(_ title: String, _ symbol: String, _ skill: String, _ about: String, _ chords: [Chord]) -> Level {
    changes(title, symbol, skill, about, chords.map { ($0.name, $0) })
}

/// A repeating bass figure, written in half steps above each chord's root, played over a run of roots.
struct BassCell {
    let name: String
    let symbol: String
    let skill: String
    let about: String
    let notes: [(step: Int, beats: Double)]
    var minor = false
}

/// The cell played once on each root, moved by octaves to sit in one hand position. Nil if it cannot.
func groove(_ cell: BassCell, title: String, roots: String, about: String) -> Level? {
    let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    let pitches = roots.split(separator: " ").flatMap { root in cell.notes.map { midi(root) + $0.step } }
    let text = pitches.map { "\(names[(($0 % 12) + 12) % 12])\($0 / 12 - 1)" }.joined(separator: " ")
    guard pitches.allSatisfy({ $0 >= 12 }), let place = fitted(text) else { return nil }
    let beats = roots.split(separator: " ").flatMap { _ in cell.notes.map(\.beats) }
    return tune(title, cell.symbol, cell.skill, title, about, place.notes, beats: beats, from: place.start)
}
