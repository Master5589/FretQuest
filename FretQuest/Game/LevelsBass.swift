import Foundation

// The bass course. Four strings, E A D G, an octave below a
// guitar's lowest four. Every tune is traditional or in the public domain.

extension Level {
    static let bass = course(
        .bass,
        easy: bassEasy,
        intermediate: woven(bassIntermediate, Array(bassGrooves[0..<8])),
        hard: woven(bassHard, Array(bassGrooves[8..<16])),
        encore: bassFinale,
        tempos: [54...76, 66...100, 92...116])

    /// Four steady beats on each root.
    private static func roots(_ names: String) -> String {
        names.split(separator: " ").flatMap { Array(repeating: String($0), count: 4) }.joined(separator: " ")
    }

    // MARK: Easy · The Rehearsal Room

    static var bassEasy: [Level] {
        let stages: [Level?] = [
            melody("Meet the Strings", "speaker.wave.3.fill", "The four open strings are E, A, D and G.", "Open-string roll call",
                   "From the thickest string to the thinnest: E, A, D, G. They are the same notes as a guitar's lowest four, an octave lower. Pluck with the side of your fingertip, not the tip.",
                   "E1 A1 D2 G2 G2 D2 A1 E1"),
            melody("Two-Finger Pluck", "hand.raised.fingers.spread.fill", "Plucking with two fingers, one after the other.", "Walking fingers",
                   "Bass players alternate their first and middle fingers, like legs walking. Two plucks on each string.",
                   "E1 E1 A1 A1 D2 D2 G2 G2"),
            melody("The E String", "e.circle.fill", "Frets 0, 1 and 3 on the E string: E, F and G.", "E, F, G",
                   "Press just behind the fret. Use your first finger for F and your third for G.",
                   "E1 F1 G1 F1 E1 F1 G1 G1"),
            melody("The A String", "a.circle.fill", "A, B and C on the A string.", "A, B, C",
                   "Open A, then fret 2 for B and fret 3 for C.", "A1 B1 C2 B1 A1 B1 C2 C2"),
            melody("The D String", "d.circle.fill", "D, E and F on the D string.", "D, E, F",
                   "Open D, fret 2 for E, fret 3 for F.", "D2 E2 F2 E2 D2 E2 F2 F2"),
            melody("The G String", "g.circle.fill", "G, A and B on the G string.", "G, A, B",
                   "The thinnest string. Open G, fret 2 for A, fret 4 for B.", "G2 A2 B2 A2 G2 A2 B2 B2"),
            melody("Root Notes: C, F, G", "music.note.house.fill", "Playing the root: the note a chord is named after.", "Roots in C",
                   "A band's bass player often just plays each chord's root, four beats to a bar. Here are C, F, G and back to C.",
                   roots("C2 F1 G1 C2")),
            melody("Root Notes: G, C, D", "music.note.house", "Roots in the key of G.", "Roots in G",
                   "G, C, D, G: the same idea in a new key.", roots("G1 C2 D2 G1")),
            melody("Root Notes: E, A, B", "music.note", "Roots in the key of E.", "Roots in E",
                   "E is the bass's home key: the lowest open string.", roots("E1 A1 B1 E1")),
            melody("Root Notes: A Minor", "moon.fill", "Roots of a minor song.", "Roots in A minor",
                   "A minor, D minor, E, A minor.", roots("A1 D2 E2 A1")),
            melody("Hot Cross Buns", "fork.knife", "Three notes make a tune.", "Hot Cross Buns",
                   "An English street cry from the 1700s, down low.", "E2 D2 C2 E2 D2 C2 C2 C2 C2 C2 D2 D2 D2 D2 E2 D2 C2"),
            melody("Ode to Joy", "sparkles", "Beethoven's tune on bass.", "Ode to Joy",
                   "From Beethoven's Ninth Symphony (1824). Every note is a neighbour of the one before.",
                   "E2 E2 F2 G2 G2 F2 E2 D2 C2 C2 D2 E2 E2 D2 D2"),
            scale("The C Major Scale", "stairs", "C major: C D E F G A B C.",
                  "Eight notes up and back. On bass it starts on the A string's third fret.", root: "C2", Pattern.major),
            scale("The G Major Scale", "stairs", "G major, from the E string's third fret.",
                  "G, A, B, C, D, E, F♯, G.", root: "G1", Pattern.major),
            scale("A Natural Minor", "moon.stars.fill", "A minor from the open A string.",
                  "The same notes as C major, starting from A.", root: "A1", Pattern.minor),
            melody("Octave Shape", "arrow.up.right.square.fill", "The same note, an octave higher: two strings over, two frets up.",
                   "Octaves", "E on the E string, then E on the D string, fret 2. The shape works anywhere on the neck.",
                   "E1 E2 A1 A2 E1 E2 A1 A2"),
            melody("Root and Fifth", "5.circle.fill", "The fifth: one string over, two frets up.", "Root, fifth",
                   "The fifth is the most useful note after the root. It sits one string higher and two frets up.",
                   "E1 B1 A1 E2 D2 A2 A1 E2"),
            melody("Chromatic Walk", "figure.walk", "Every fret in a row.", "Half steps",
                   "One finger per fret, from open E up to A. Keep your fingers close to the strings.",
                   "E1 F1 F#1 G1 G#1 A1 G#1 G1 F#1 F1 E1"),
            melody("The Spider", "ant.fill", "One finger per fret across the strings.", "Finger workout",
                   "Frets 1, 2, 3, 4 on each string in turn. The classic warm-up.",
                   "F1 F#1 G1 G#1 A#1 B1 C2 C#2 D#2 E2 F2 F#2 G#2 A2 A#2 B2"),
            melody("Steady Eighths", "metronome.fill", "Two notes to every beat on one root.", "Eighth notes on E",
                   "Rock bass lives on steady eighth notes. Keep them even.", "E1 E1 E1 E1 E1 E1 E1 E1 A1 A1 A1 A1 A1 A1 A1 A1"),
        ]
        return stages.compactMap { $0 } + [Song.bugle, .westminster, .clementine, .bonnie, .camptown, .thisOldMan].flatMap(songStages)
    }

    // MARK: Intermediate · The Jazz Bar

    static var bassIntermediate: [Level] {
        let runs: [Level?] = [
            scale("E Minor Pentatonic", "5.square.fill", "E G A B D: the rock bass scale.",
                  "Five notes that fit over almost any rock song in E.", root: "E1", Pattern.minorPentatonic),
            scale("A Minor Pentatonic", "5.circle", "The same shape from A.", "A C D E G.", root: "A1", Pattern.minorPentatonic),
            scale("G Major Pentatonic", "sun.max.fill", "G A B D E: bright and safe.", "A country and pop favourite.",
                  root: "G1", Pattern.majorPentatonic),
            scale("F Major Scale", "stairs", "F major, from the E string's first fret.", "One flat: B♭.", root: "F1", Pattern.major),
            scale("D Major Scale", "stairs", "D major from the open D string.", "Two sharps: F♯ and C♯.", root: "D2", Pattern.major),
            scale("E Blues Scale", "music.quarternote.3", "The minor pentatonic plus the blue note.", "E G A B♭ B D E.",
                  root: "E1", Pattern.blues),
            scale("C Major Arpeggio", "triangle.fill", "The notes of a C chord.", "C, E, G, C.", root: "C2", Pattern.majorTriad),
            scale("A Minor Arpeggio", "triangle", "The notes of A minor.", "A, C, E, A.", root: "A1", Pattern.minorTriad),
            scale("G Major in Threes", "3.circle.fill", "A scale in groups of three.", "G A B, A B C, B C D…",
                  root: "G1", Pattern.major, shape: .threes),
            melody("Twelve-Bar Blues Roots", "music.mic", "The twelve-bar blues, root notes.", "Twelve-bar blues in A",
                   "A A A A, D D A A, E D A E: the form of the blues, one root per bar, four beats each.",
                   roots("A1 A1 A1 A1 D2 D2 A1 A1 E2 D2 A1 E2")),
            melody("Walking the Blues", "figure.walk.motion", "A walking line: one note per beat, always moving.",
                   "Walking in A", "Root, third, fifth, sixth on each chord of a short blues.",
                   "A1 C#2 E2 F#2 D2 F#2 A2 B2 A1 C#2 E2 F#2 E2 G#2 B2 C#2"),
        ]
        return runs.compactMap { $0 }
            + [Song.scarborough, .goodKing, .christmasTree, .weWish, .godRest, .oCome,
               .firstNoel, .hark, .surprise, .lullaby, .goingHome, .morningMood].flatMap(songStages)
    }

    // MARK: Hard · The Festival

    static var bassHard: [Level] {
        let runs: [Level?] = [
            scale("A Harmonic Minor", "theatermasks.fill", "A minor with a raised seventh.", "The G♯ gives it a dramatic pull.",
                  root: "A1", Pattern.harmonicMinor),
            scale("D Dorian", "moon.haze.fill", "Dorian: minor with a bright sixth.", "The funk and jazz minor scale.",
                  root: "D2", Pattern.dorian),
            scale("G Mixolydian", "sun.dust.fill", "Mixolydian: major with a flat seventh.", "The sound of a groove that never resolves.",
                  root: "G1", Pattern.mixolydian),
            scale("E Phrygian", "flame.fill", "Phrygian: minor with a flat second.", "Dark and Spanish-sounding.",
                  root: "E1", Pattern.phrygian),
            scale("F Lydian", "sparkle", "Lydian: major with a raised fourth.", "Floaty and bright.", root: "F1", Pattern.lydian),
            scale("G Dominant Seventh", "triangle.lefthalf.filled", "G, B, D, F.", "The chord tones of G7.", root: "G1", Pattern.dominant7),
            scale("C Major Seventh", "triangle.righthalf.filled", "C, E, G, B.", "The chord tones of Cmaj7.", root: "C2", Pattern.major7),
            scale("A Minor Seventh", "triangle.bottomhalf.filled", "A, C, E, G.", "The chord tones of Am7.", root: "A1", Pattern.minor7),
            scale("Diminished Seventh", "square.split.diagonal.fill", "Four notes, each a minor third apart.",
                  "A tense, spooky arpeggio.", root: "B1", Pattern.diminished7),
            scale("C Major in Fours", "4.square.fill", "Groups of four up the scale.", "C D E F, D E F G…",
                  root: "C2", Pattern.major, shape: .fours),
            scale("G Major in Thirds", "arrow.up.right", "Skipping every other note.", "G B, A C, B D…",
                  root: "G1", Pattern.major, shape: .thirds),
            scale("Whole-Tone Scale", "cloud.fill", "All whole steps.", "Six notes, dreamy and unsettled.", root: "E1", Pattern.wholeTone),
            melody("Jazz Walk in F", "music.note.list", "Walking through a jazz turnaround.", "Walking in F",
                   "F, D minor, G minor, C7: one note per beat, landing on each root at the start of the bar.",
                   "F1 A1 C2 D2 D2 F2 A2 F2 G1 A#1 D2 E2 C2 E2 G2 E2"),
            melody("Motown-Style Line", "music.microphone", "A busy, melodic line in the style of 1960s soul.",
                   "Soul line in A", "Root, octave and a run back down. Keep it smooth.",
                   "A1 A2 G2 E2 D2 D2 C#2 B1 A1 A2 G2 E2 D2 E2 F#2 G#2"),
        ]
        return runs.compactMap { $0 }
            + [Song.zarathustra, .rachmaninoff, .bridal, .spring, .anthem, .canCan, .marseillaise, .bolero,
               .entertainer, .funeralMarch, .mars, .valkyries, .preludeC, .celloSuite, .moonlight]
                .flatMap(songStages)
    }

    // MARK: Encore · The Groove Room

    private static let bassCells: [BassCell] = [
        BassCell(name: "Whole Notes", symbol: "1.circle.fill", skill: "One note per bar.",
                 about: "Pluck on beat 1 and let it ring for four beats.", notes: [(0, 4)]),
        BassCell(name: "Half Notes", symbol: "2.circle.fill", skill: "Two notes per bar.",
                 about: "Beats 1 and 3.", notes: [(0, 2), (0, 2)]),
        BassCell(name: "Quarter-Note Roots", symbol: "4.circle.fill", skill: "A root on every beat.",
                 about: "The steady pulse under a whole band.", notes: [(0, 1), (0, 1), (0, 1), (0, 1)]),
        BassCell(name: "Driving Eighths", symbol: "bolt.fill", skill: "Eighth notes on every root.",
                 about: "The engine of rock and punk.", notes: Array(repeating: (0, 0.5), count: 8)),
        BassCell(name: "Root-Fifth", symbol: "5.circle.fill", skill: "Root on 1, fifth on 3.",
                 about: "The bedrock of country and folk bass.", notes: [(0, 2), (7, 2)]),
        BassCell(name: "Root-Fifth Bounce", symbol: "arrow.up.and.down", skill: "Root and fifth on every beat.",
                 about: "Bouncing between the two strongest notes.", notes: [(0, 1), (7, 1), (0, 1), (7, 1)]),
        BassCell(name: "Octave Jump", symbol: "arrow.up.right.square.fill", skill: "Root and its octave.",
                 about: "Two strings over, two frets up.", notes: [(0, 1), (12, 1), (0, 1), (12, 1)]),
        BassCell(name: "Disco Octaves", symbol: "sparkles", skill: "Octaves in eighth notes.",
                 about: "The sound of 1970s dance floors.", notes: [(0, 0.5), (12, 0.5), (0, 0.5), (12, 0.5), (0, 0.5), (12, 0.5), (0, 0.5), (12, 0.5)]),
        BassCell(name: "Country Two-Step", symbol: "figure.dance", skill: "Root, then the fifth below.",
                 about: "Boom-chick: root on 1 and 3, the low fifth on 2 and 4.", notes: [(0, 1), (-5, 1), (0, 1), (-5, 1)]),
        BassCell(name: "Walking Up", symbol: "figure.walk", skill: "Four steps up from the root.",
                 about: "Root, second, third, fourth: a walk into the next chord.", notes: [(0, 1), (2, 1), (4, 1), (5, 1)]),
        BassCell(name: "Chord Tones", symbol: "triangle.fill", skill: "Root, third, fifth, third.",
                 about: "Outlining a major chord.", notes: [(0, 1), (4, 1), (7, 1), (4, 1)]),
        BassCell(name: "Minor Chord Tones", symbol: "triangle", skill: "Root, minor third, fifth, third.",
                 about: "Outlining a minor chord.", notes: [(0, 1), (3, 1), (7, 1), (3, 1)], minor: true),
        BassCell(name: "Soul Pickup", symbol: "music.microphone", skill: "A long root, a pickup and an octave.",
                 about: "Dotted root, a quick repeat, fifth, octave: in the style of 1960s soul.", notes: [(0, 1.5), (0, 0.5), (7, 1), (12, 1)]),
        BassCell(name: "Gallop", symbol: "hare.fill", skill: "Two short, one long.",
                 about: "The galloping rhythm of heavy metal.", notes: [(0, 0.5), (0, 0.5), (0, 1), (0, 0.5), (0, 0.5), (0, 1)]),
        BassCell(name: "Boogie", symbol: "music.quarternote.3", skill: "Root, third, fifth, sixth.",
                 about: "The boogie-woogie line under early rock and roll.", notes: [(0, 1), (4, 1), (7, 1), (9, 1)]),
        BassCell(name: "Latin Tumbao", symbol: "sun.horizon.fill", skill: "A Latin rhythm that anticipates the beat.",
                 about: "Root held for a beat and a half, the fifth, then the octave pushed early.", notes: [(0, 1.5), (7, 1), (12, 1.5)]),
        BassCell(name: "Reggae Drop", symbol: "leaf.fill", skill: "A laid-back, roomy line.",
                 about: "A long root, then a short root and fifth.", notes: [(0, 2), (0, 1), (7, 1)]),
        BassCell(name: "Funk Octaves", symbol: "waveform.path", skill: "A syncopated octave line.",
                 about: "Root, octave, root, flat seventh, fifth, root.", notes: [(0, 0.5), (12, 0.5), (0, 0.5), (10, 0.5), (7, 1), (0, 1)]),
        BassCell(name: "Chromatic Climb", symbol: "stairs", skill: "Root, third, then half steps up.",
                 about: "Climbing by frets into the next chord.", notes: [(0, 1), (4, 1), (5, 1), (6, 1)]),
        BassCell(name: "The Big Finish", symbol: "crown.fill", skill: "Root, fifth and octave in eighths.",
                 about: "Everything at once. Play it big.", notes: [(0, 0.5), (7, 0.5), (12, 0.5), (7, 0.5), (0, 0.5), (7, 0.5), (12, 0.5), (10, 0.5)]),
    ]

    private static let majorKeys = ["C2 F1 G1 C2", "G1 C2 D2 G1", "E1 A1 B1 E1", "A1 D2 E2 A1", "C2 A1 F1 G1",
                                    "F1 A#1 C2 F1", "D2 G1 A1 D2", "G1 E1 C2 D2", "B1 E1 F#1 B1"]
    private static let minorKeys = ["A1 D2 E2 A1", "E1 A1 B1 E1", "D2 G1 A1 D2", "G1 C2 D2 G1", "B1 E1 F#1 B1",
                                    "C2 F1 G1 C2", "F#1 B1 C#2 F#1"]

    /// A cell in each of the first keys it fits, as stages.
    private static func grooveStages(_ cell: BassCell) -> [Level] {
        (cell.minor ? minorKeys : majorKeys).compactMap { roots -> Level? in
            let names = roots.split(separator: " ").map { $0.dropLast().replacingOccurrences(of: "#", with: "♯") }
            return groove(cell, title: "\(cell.name): \(names.joined(separator: ", "))", roots: roots,
                          about: "\(cell.about) Over \(names.joined(separator: ", ")), one bar each.")
        }
    }

    /// One stage per groove, in the first key it fits.
    static let bassGrooves: [Level] = bassCells.compactMap { grooveStages($0).first }

    /// The finale: the hardest grooves in a second key, then two medleys down low.
    static var bassFinale: [Level] {
        let grooves = bassCells.suffix(4).compactMap { grooveStages($0).dropFirst().first }
        let medleys: [Level?] = [
            bossStage("Thunder", "Chopin's Funeral March, the Ride of the Valkyries and Mars, all on the low strings.",
                      [.funeralMarch, .valkyries, .mars]),
            bossStage("Big Tunes", "The Can-Can, La Marseillaise and The Entertainer, back to back.",
                      [.canCan, .marseillaise, .entertainer]),
        ]
        return Array(bassGrooves.suffix(4)) + grooves + medleys.compactMap { $0 }
    }
}
