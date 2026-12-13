import Foundation

// The ukulele course. Strings are G, C, E, A with the G tuned
// high (re-entrant), so string 0 is the high G. Every tune is traditional or in the public domain.

extension Chord {
    /// Ukulele shapes. Frets for the G, C, E and A strings.
    enum Uke {
        static let c = Chord(name: "C", frets: [0, 0, 0, 3])
        static let am = Chord(name: "Am", frets: [2, 0, 0, 0])
        static let f = Chord(name: "F", frets: [2, 0, 1, 0])
        static let g = Chord(name: "G", frets: [0, 2, 3, 2])
        static let g7 = Chord(name: "G7", frets: [0, 2, 1, 2])
        static let c7 = Chord(name: "C7", frets: [0, 0, 0, 1])
        static let dm = Chord(name: "Dm", frets: [2, 2, 1, 0])
        static let em = Chord(name: "Em", frets: [0, 4, 3, 2])
        static let d = Chord(name: "D", frets: [2, 2, 2, 0])
        static let a = Chord(name: "A", frets: [2, 1, 0, 0])
        static let a7 = Chord(name: "A7", frets: [0, 1, 0, 0])
        static let e7 = Chord(name: "E7", frets: [1, 2, 0, 2])
        static let d7 = Chord(name: "D7", frets: [2, 2, 2, 3])
        static let bb = Chord(name: "B♭", frets: [3, 2, 1, 1])
        static let am7 = Chord(name: "Am7", frets: [0, 0, 0, 0])
        static let cmaj7 = Chord(name: "Cmaj7", frets: [0, 0, 0, 2])
        static let gm = Chord(name: "Gm", frets: [0, 2, 3, 1])
        static let bm = Chord(name: "Bm", frets: [4, 2, 2, 2])
        static let dm7 = Chord(name: "Dm7", frets: [2, 2, 1, 3])
        static let em7 = Chord(name: "Em7", frets: [0, 2, 0, 2])
        static let e = Chord(name: "E", frets: [4, 4, 4, 2])
        static let b7 = Chord(name: "B7", frets: [2, 3, 2, 2])
        static let cm = Chord(name: "Cm", frets: [0, 3, 3, 3])
        static let gmaj7 = Chord(name: "Gmaj7", frets: [0, 2, 2, 2])
    }
}

extension Level {
    static let ukulele = course(
        .ukulele,
        easy: ukuleleEasy,
        intermediate: woven(ukuleleIntermediate, Array(ukuleleGrooves[0..<10])),
        hard: woven(ukuleleHard, Array(ukuleleGrooves[10..<20])),
        encore: ukuleleFinale,
        tempos: [54...72, 66...96, 88...112])

    private typealias U = Chord.Uke

    // MARK: Easy · The Beach

    static var ukuleleEasy: [Level] {
        var all: [Level] = [
            Level(
                title: "Meet the Strings", symbol: "sun.max.fill",
                skill: "The four open strings are G, C, E and A.",
                cards: [
                    card("Four strings, four notes",
                         "From the string nearest your chin to the one nearest the floor: G, C, E, A. The G is tuned high, so the C string is the lowest note. Tap each dot to hear it.",
                         .notes(spots("G4 C4 E4 A4"))),
                    card("My dog has fleas",
                         "Ukulele players remember the strings with a little tune: \u{201C}My dog has fleas.\u{201D} One word per string, top to bottom.",
                         .notes(spots("G4 C4 E4 A4"))),
                ],
                challenge: "My dog has fleas",
                steps: pick("G4 C4 E4 A4 G4 C4 E4 A4")),
        ]
        let intros: [Level?] = [
            melody("Up the A String", "arrow.right", "Frets 0, 2 and 3 on the A string: A, B and C.", "A, B, C",
                   "Your first fretted notes. Press just behind the fret with the tip of a finger. The A string is the one nearest the floor.",
                   "A4 B4 C5 B4 A4 B4 C5 C5"),
            melody("The E String", "arrow.right.circle", "Frets 0, 1 and 3 on the E string: E, F and G.", "E, F, G",
                   "One fret up from E is F, and two more is G. Use your first finger for F and your third for G.",
                   "E4 F4 G4 F4 E4 F4 G4 G4"),
            melody("The C String", "c.circle.fill", "Frets 0 and 2 on the C string: C and D.", "C, D, E",
                   "The C string is the lowest-sounding one. Fret 2 gives D, then step across to the open E.",
                   "C4 D4 E4 D4 C4 D4 E4 C4"),
            melody("Hot Cross Buns", "fork.knife", "Three notes, E, D and C, are enough for a tune.", "Hot Cross Buns",
                   "An English street cry from the 1700s. Open E, then D and open C on the string next to it.",
                   "E4 D4 C4 E4 D4 C4 C4 C4 C4 C4 D4 D4 D4 D4 E4 D4 C4"),
            melody("Mary's Lamb", "hare.fill", "Adding a G to the three-note tune.", "Mary Had a Little Lamb",
                   "A nursery rhyme from 1830. The same three notes, then a jump up to G.",
                   "E4 D4 C4 D4 E4 E4 E4 D4 D4 D4 E4 G4 G4"),
            melody("Ode to Joy", "sparkles", "Five notes, C to G, make Beethoven's most famous tune.", "Ode to Joy",
                   "From Beethoven's Ninth Symphony (1824). Every note is a neighbour of the one before.",
                   "E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 E4 D4 D4"),
            melody("Twinkle, Twinkle", "star.fill", "A jump from C up to G, then stepping back down.", "Twinkle, Twinkle, Little Star",
                   "A French tune from the 1760s that Mozart wrote variations on. The open G and A strings do a lot of the work.",
                   "C4 C4 G4 G4 A4 A4 G4 F4 F4 E4 E4 D4 D4 C4"),
            scale("The C Major Scale", "stairs", "The C major scale: C D E F G A B C.",
                  "Eight notes up and back down. Every white key on a piano, starting from C. It all fits in the first three frets.",
                  root: "C4", Pattern.major),
        ]
        all += intros.compactMap { $0 }
        all += [
            chordStage(U.c, "c.circle.fill", "C: one finger, third fret of the A string.",
                       "The easiest chord there is. Put your ring finger on the third fret of the A string and strum all four."),
            chordStage(U.am, "a.circle.fill", "Am: one finger, second fret of the G string.",
                       "A minor sounds sadder than C. Middle finger on the second fret of the G string."),
            progression("C to Am", "arrow.left.arrow.right", "Changing between two one-finger chords.",
                        "Lift one finger, put down another. Strum each chord once and keep going.",
                        [U.c, U.am, U.c, U.am]),
            chordStage(U.f, "f.circle.fill", "F: two fingers, adding the E string's first fret to Am.",
                       "Keep your Am finger where it is and add your first finger to the first fret of the E string."),
            progression("Am to F", "arrow.triangle.2.circlepath", "Keeping a finger down while you change.",
                        "Your middle finger stays on the G string for both chords. Only the first finger moves.",
                        [U.am, U.f, U.am, U.f]),
            chordStage(U.g7, "g.circle.fill", "G7: three fingers in a little triangle.",
                       "Middle on the second fret of the C string, first on the first fret of the E string, ring on the second fret of the A string."),
            progression("The Ukulele Four", "4.circle.fill", "C, Am, F, G7: four chords behind hundreds of songs.",
                        "This is the sound of the 1950s: C, A minor, F and G7, round and round.",
                        [U.c, U.am, U.f, U.g7, U.c, U.am, U.f, U.g7]),
            chordStage(U.c7, "music.note", "C7: one finger, first fret of the A string.",
                       "A C chord with a twist that wants to move on to F. First finger, first fret, A string."),
            progression("C7 to F", "arrow.forward", "A seventh chord leading to its home.",
                        "C7 leans towards F. Hear how F sounds like an arrival after it.",
                        [U.c, U.c7, U.f, U.c]),
            chordStage(U.g, "g.square.fill", "G: three fingers, like a small D-shape on a guitar.",
                       "First finger on the second fret of the C string, ring on the third fret of the E string, middle on the second fret of the A string."),
            progression("Three-Chord Song", "music.note.list", "C, F and G: enough for most folk songs.",
                        "The three chords every campfire song leans on. Strum once per bar.",
                        [U.c, U.f, U.g, U.c, U.f, U.c, U.g, U.c]),
            chordStage(U.dm, "d.circle.fill", "Dm: three fingers across the first and second frets.",
                       "Middle on the second fret of the G string, ring on the second fret of the C string, first on the first fret of the E string."),
            progression("C, Dm, G7", "arrow.up.forward", "A move that sounds like a question and an answer.",
                        "Dm and G7 pull you back to C every time.",
                        [U.c, U.dm, U.g7, U.c]),
            chordStage(U.a7, "a.square.fill", "A7: one finger, first fret of the C string.",
                       "A7 is a bright chord that leads to D minor. First finger, first fret, C string."),
        ]
        all += [Song.bugle, .westminster, .clementine, .bonnie, .camptown, .thisOldMan].flatMap(songStages)
        return all
    }

    // MARK: Intermediate · The Luau

    static var ukuleleIntermediate: [Level] {
        var all: [Level] = [
            chordStage(U.d, "d.square.fill", "D: three fingers in a row on the second fret.",
                       "First, middle and ring fingers side by side across the G, C and E strings, all on fret 2."),
            chordStage(U.a, "a.circle", "A: the A minor shape plus one finger on the C string.",
                       "Second fret of the G string, first fret of the C string. Bright and happy."),
            progression("Key of D", "sun.horizon.fill", "D, G and A7: three chords in a new key.",
                        "The same three-chord idea moved to D, where many fiddle tunes live.",
                        [U.d, U.g, U.a7, U.d, U.g, U.d, U.a7, U.d]),
            chordStage(U.em, "e.circle.fill", "Em: a three-finger shape on frets 2, 3 and 4.",
                       "Ring on the fourth fret of the C string, middle on the third of the E string, first on the second of the A string."),
            progression("Key of G", "leaf.fill", "G, Em, C and D: the four chords of a G-major song.",
                        "The Ukulele Four, moved to G.", [U.g, U.em, U.c, U.d, U.g, U.em, U.c, U.d]),
            chordStage(U.e7, "e.square.fill", "E7: the chord that leads home to A minor.",
                       "First on the first fret of the G string, middle on the second of the C string, ring on the second of the A string."),
            progression("A Minor Story", "moon.fill", "Am, Dm and E7: a minor key.",
                        "Minor keys sound moody. E7 makes you want to hear Am again.",
                        [U.am, U.dm, U.e7, U.am, U.dm, U.am, U.e7, U.am]),
            chordStage(U.bb, "b.circle.fill", "B♭: a small barre across the first fret.",
                       "Lay your first finger across the E and A strings at fret 1, then middle on fret 2 of the C string and ring on fret 3 of the G string."),
            progression("Key of F", "f.square.fill", "F, Dm, B♭ and C7.",
                        "With B♭ you can play in F, the key of many old Hawaiian songs.",
                        [U.f, U.dm, U.bb, U.c7, U.f, U.dm, U.bb, U.c7]),
            chordStage(U.d7, "7.circle.fill", "D7: the D shape with the A string at fret 3.",
                       "D7 leads to G. Add your little finger to the third fret of the A string."),
            progression("Circle of Sevenths", "circle.dashed", "A7, D7, G7, C: each chord pulls to the next.",
                        "Seventh chords chained together, each one falling to the next. This sound is all over ragtime and swing.",
                        [U.a7, U.d7, U.g7, U.c, U.a7, U.d7, U.g7, U.c]),
            chordStage(U.gm, "g.circle", "Gm: the G shape with the A string at fret 1.",
                       "A minor colour for the key of F."),
            progression("Twelve-Bar Blues in C", "music.quarternote.3", "The twelve-bar blues: C7, F and G7.",
                        "Twelve bars that have carried blues, jazz and rock and roll for a century.",
                        [U.c7, U.f, U.c7, U.c7, U.f, U.f, U.c7, U.c7, U.g7, U.f, U.c7, U.g7]),
            chordStage(U.em7, "e.circle", "Em7: two fingers, both on fret 2.",
                       "A soft, open chord. Second fret of the C string and the A string."),
            progression("Jazz Turnaround", "music.mic", "Cmaj7, Am7, Dm7, G7.",
                        "The four chords that end a jazz tune and send it round again.",
                        [U.cmaj7, U.am7, U.dm7, U.g7, U.cmaj7, U.am7, U.dm7, U.g7]),
            progression("The Hawaiian Vamp", "sun.horizon", "D7, G7, C: the little tag that ends island songs.",
                        "Two seventh chords that fall home to C. Hawaiian players repeat it between verses.",
                        [U.d7, U.g7, U.c, U.c, U.d7, U.g7, U.c, U.c]),
            progression("Twelve-Bar Blues in G", "music.quarternote.3", "The blues moved to G: G, C and D7.",
                        "Same twelve bars, new key.",
                        [U.g, U.c, U.g, U.g, U.c, U.c, U.g, U.g, U.d7, U.c, U.g, U.d7]),
        ]
        let runs: [Level?] = [
            scale("The F Major Scale", "stairs", "F major: one flat, B♭.", "F, G, A, B♭, C, D, E, F.", root: "F4", Pattern.major),
            scale("The G Major Scale", "stairs", "G major: one sharp, F♯.", "G, A, B, C, D, E, F♯, G.", root: "G4", Pattern.major),
            scale("A Natural Minor", "moon.stars.fill", "A minor: the same notes as C major, starting from A.",
                  "No sharps, no flats, but it sounds sad because it starts and ends on A.", root: "A4", Pattern.minor),
            scale("C Major Pentatonic", "5.circle.fill", "Five notes with no clashes: C D E G A.",
                  "Leave out F and B and nothing can sound wrong. Island melodies use this a lot.", root: "C4", Pattern.majorPentatonic),
            scale("A Minor Pentatonic", "5.square.fill", "A C D E G: the blues and rock scale.",
                  "The same five notes as C major pentatonic, starting on A.", root: "A4", Pattern.minorPentatonic),
            scale("C Major Arpeggio", "triangle.fill", "The notes of a C chord one at a time.",
                  "C, E, G and C again. Picking a chord apart is called an arpeggio.", root: "C4", Pattern.majorTriad),
            scale("C Major in Threes", "3.circle.fill", "Playing a scale in groups of three.",
                  "C D E, D E F, E F G… Groups build speed and control.", root: "C4", Pattern.major, shape: .threes),
        ]
        all += runs.compactMap { $0 }
        all += [Song.scarborough, .goodKing, .christmasTree, .weWish, .godRest, .oCome,
                .firstNoel, .hark, .surprise, .lullaby, .goingHome, .morningMood].flatMap(songStages)
        return all
    }

    // MARK: Hard · The Bandstand

    static var ukuleleHard: [Level] {
        var all: [Level] = [
            chordStage(U.bm, "b.square.fill", "Bm: a barre on fret 2 with the G string at fret 4.",
                       "Lay your first finger across the C, E and A strings at fret 2, ring finger on fret 4 of the G string."),
            progression("Key of D, Full Set", "music.note.house.fill", "D, Bm, G and A7.",
                        "The four chords of a D-major song.", [U.d, U.bm, U.g, U.a7, U.d, U.bm, U.g, U.a7]),
            chordStage(U.e, "e.circle.fill", "E: the hardest common ukulele chord.",
                       "Fret 4 on the G, C and E strings, fret 2 on the A string. Some players barre fret 4 with one finger."),
            progression("Key of A", "a.square", "A, D, E and back.", "E major finally lets you play in A.",
                        [U.a, U.d, U.e, U.a, U.d, U.a, U.e, U.a]),
            chordStage(U.b7, "b.circle", "B7: a barre at fret 2 with the C string at 3.",
                       "B7 leads to E minor."),
            progression("E Minor Mood", "cloud.rain.fill", "Em, Am, B7.", "A minor key with a strong pull home.",
                        [U.em, U.am, U.b7, U.em, U.am, U.em, U.b7, U.em]),
            chordStage(U.cm, "c.square.fill", "Cm: a three-string barre at fret 3.",
                       "Lay your ring finger across the C, E and A strings at fret 3."),
            progression("Minor Swing", "wind", "Am, Dm, E7 with a Cm surprise.",
                        "Gypsy-jazz style changes in A minor.", [U.am, U.dm, U.am, U.e7, U.dm, U.cm, U.am, U.e7]),
            progression("Gmaj7 Colours", "paintpalette.fill", "Gmaj7, Em7, Am7, D7.",
                        "Soft major sevenths in G, the sound of bossa nova.", [U.gmaj7, U.em7, U.am7, U.d7, U.gmaj7, U.em7, U.am7, U.d7]),
            progression("Ragtime Circle", "circle.dashed.inset.filled", "E7, A7, D7, G7, C: five chords falling home.",
                        "Each seventh chord pulls to the next, all the way round to C. Change fast and keep it light.",
                        [U.c, U.e7, U.a7, U.d7, U.g7, U.c, U.g7, U.c]),
            progression("Minor Blues in A", "cloud.moon.fill", "The twelve-bar blues in a minor key.",
                        "Am, Dm and E7 in the blues form.",
                        [U.am, U.dm, U.am, U.am, U.dm, U.dm, U.am, U.am, U.e7, U.dm, U.am, U.e7]),
        ]
        let runs: [Level?] = [
            scale("D Major Scale", "stairs", "D major: two sharps, F♯ and C♯.", "Higher up the neck.", root: "D4", Pattern.major),
            scale("A Major Scale", "stairs", "A major: three sharps.", "F♯, C♯ and G♯.", root: "A4", Pattern.major),
            scale("A Harmonic Minor", "theatermasks.fill", "A minor with a raised seventh, G♯.",
                  "That one raised note gives the scale its Middle Eastern sound.", root: "A4", Pattern.harmonicMinor),
            scale("D Dorian", "moon.haze.fill", "Dorian: a minor scale with a bright sixth.",
                  "D to D on the white notes.", root: "D4", Pattern.dorian),
            scale("G Mixolydian", "sun.dust.fill", "Mixolydian: a major scale with a flat seventh.",
                  "G to G on the white notes. Bluesy and bright.", root: "G4", Pattern.mixolydian),
            scale("A Blues Scale", "music.note", "The minor pentatonic plus the blue note, E♭.",
                  "Six notes that sound like the blues.", root: "A4", Pattern.blues),
            scale("G7 Arpeggio", "triangle", "The notes of G7: G, B, D, F.", "A dominant seventh, one note at a time.",
                  root: "G4", Pattern.dominant7),
            scale("A Minor Seventh Arpeggio", "triangle.lefthalf.filled", "A, C, E, G.", "The notes of Am7.",
                  root: "A4", Pattern.minor7),
            scale("C Major in Fours", "4.square.fill", "Groups of four up the scale.", "C D E F, D E F G…",
                  root: "C4", Pattern.major, shape: .fours),
            scale("C Major in Thirds", "arrow.up.right", "Skipping every other note.", "C E, D F, E G…",
                  root: "C4", Pattern.major, shape: .thirds),
            scale("Whole-Tone Dream", "cloud.fill", "Six notes, all a whole step apart.",
                  "The dreamy scale from old cartoons and Debussy.", root: "C4", Pattern.wholeTone),
        ]
        all += runs.compactMap { $0 }
        let songs: [Song] = [.swanLake, .gymnopedie, .bridal, .spring, .symphony40, .facile, .anthem, .rondo,
                             .canCan, .blueDanube, .marseillaise, .entertainer, .littleFugue, .granVals, .moonlight]
        all += songs.flatMap(songStages)
        return all
    }

    // MARK: Encore · The Ukulele Club

    private struct UkeGroove {
        let name: String
        let symbol: String
        let pattern: String
        let skill: String
        let about: String
    }

    private static let ukeGrooves: [UkeGroove] = [
        UkeGroove(name: "One Strum a Bar", symbol: "1.circle.fill", pattern: "D-------",
                  skill: "Holding a chord for a whole bar.", about: "Strum down on beat 1 and let it ring through 2, 3, 4. On a ukulele, a down strum goes from the G string to the A string."),
        UkeGroove(name: "Two Strums a Bar", symbol: "2.circle.fill", pattern: "D---D---",
                  skill: "Strumming on beats 1 and 3.", about: "Down on 1, ring through 2, down on 3, ring through 4."),
        UkeGroove(name: "Four Downs", symbol: "4.circle.fill", pattern: "D-D-D-D-",
                  skill: "A down strum on every beat.", about: "Strum with the pad of your index finger, a light flick from the wrist."),
        UkeGroove(name: "The First Up", symbol: "arrow.up.circle.fill", pattern: "D-D-D-DU",
                  skill: "One up strum after beat 4.", about: "Count 1 & 2 & 3 & 4 &. The up strum lands on the last '&'."),
        UkeGroove(name: "Down, Down-Up", symbol: "arrow.up.arrow.down", pattern: "D-DUD-DU",
                  skill: "Splitting beats 2 and 4.", about: "Your hand moves down on every number and up on every '&', hitting the strings or not."),
        UkeGroove(name: "Straight Eighths", symbol: "waveform", pattern: "DUDUDUDU",
                  skill: "Down and up on every half beat.", about: "Eight light, even strums a bar."),
        UkeGroove(name: "The Island Strum", symbol: "sun.max.fill", pattern: "D-DU-UDU",
                  skill: "The classic ukulele strum: down, down-up, up-down-up.", about: "Your hand swings down on beat 3 but misses the strings. That gap gives it the bounce."),
        UkeGroove(name: "Hold and Roll", symbol: "pause.circle.fill", pattern: "D---DUDU",
                  skill: "A long strum, then a quick run.", about: "Let the first strum ring for two beats, then roll into the next bar."),
        UkeGroove(name: "Ragtime Bounce", symbol: "figure.dance", pattern: "DUD-DUD-",
                  skill: "Short bursts with a gap.", about: "Down-up-down, rest, down-up-down, rest."),
        UkeGroove(name: "Waltz", symbol: "3.circle.fill", pattern: "D-D-D-",
                  skill: "Three beats to a bar.", about: "ONE two three, ONE two three. The waltz time of old dance halls."),
        UkeGroove(name: "Waltz with Ups", symbol: "3.square.fill", pattern: "D-DUDU",
                  skill: "A flowing three-beat strum.", about: "1, 2 &, 3 &."),
        UkeGroove(name: "Offbeat Ups", symbol: "arrow.up.to.line", pattern: "-U-U-U-U",
                  skill: "Strumming only between the beats.", about: "Count the beats out loud and strum up on each '&'. The sound of ska and reggae."),
        UkeGroove(name: "Swing Shuffle", symbol: "music.note", pattern: "DU-UDU-U",
                  skill: "A lilting, skipping strum.", about: "Down-up, up, down-up, up. Let it swing."),
        UkeGroove(name: "The Push", symbol: "forward.fill", pattern: "D-DU-U-U",
                  skill: "Pushing the chord ahead of the beat.", about: "Accent the ups so the chord seems to arrive early."),
        UkeGroove(name: "Train Beat", symbol: "tram.fill", pattern: "DUDUDUD-",
                  skill: "A rolling, chugging strum with a breath at the end.", about: "Keep it even, like wheels on a track."),
        UkeGroove(name: "Pop Drive", symbol: "bolt.fill", pattern: "D-D-DUDU",
                  skill: "Two plain downs, then a run.", about: "1, 2, 3 & 4 &."),
        UkeGroove(name: "Syncopation", symbol: "metronome.fill", pattern: "D--U-UD-",
                  skill: "Strums that land between the beats.", about: "Down on 1, then ups on the '&' of 2 and 3, then down on 4."),
        UkeGroove(name: "Calypso", symbol: "beach.umbrella.fill", pattern: "D-DUD-D-",
                  skill: "A Caribbean strum.", about: "Down, down-up, down, down."),
        UkeGroove(name: "Double Time", symbol: "hare.fill", pattern: "DUDU-UDU",
                  skill: "A busy strum with one missed beat.", about: "Down-up, down-up, (miss) up, down-up."),
        UkeGroove(name: "The Grand Finale", symbol: "crown.fill", pattern: "D-DUDUDU",
                  skill: "A full, driving strum.", about: "One down, then down-ups to the end of the bar. Play it big."),
    ]

    private static let ukePairs: [[Chord]] = [
        [U.c, U.am], [U.c, U.f], [U.f, U.g7], [U.am, U.f], [U.g, U.c],
        [U.c, U.g7], [U.d, U.a7], [U.dm, U.g7], [U.f, U.c7], [U.am, U.dm],
    ]
    private static let ukeFours: [[Chord]] = [
        [U.c, U.am, U.f, U.g7], [U.f, U.dm, U.bb, U.c7], [U.g, U.em, U.c, U.d], [U.am, U.f, U.c, U.g],
        [U.c, U.f, U.g7, U.c], [U.d, U.bm, U.g, U.a7], [U.am, U.dm, U.e7, U.am], [U.c, U.a7, U.dm, U.g7],
        [U.f, U.c7, U.f, U.bb], [U.g, U.c, U.d7, U.g],
    ]
    private static let ukeSongs: [[Chord]] = [
        [U.c, U.c, U.f, U.c, U.c, U.g7, U.c, U.c], [U.c, U.am, U.f, U.g7, U.c, U.am, U.f, U.g7],
        [U.g, U.g, U.c, U.g, U.d, U.d, U.g, U.g], [U.am, U.am, U.dm, U.am, U.e7, U.e7, U.am, U.am],
        [U.f, U.f, U.bb, U.f, U.c7, U.c7, U.f, U.f], [U.c, U.a7, U.dm, U.g7, U.c, U.a7, U.dm, U.g7],
        [U.d, U.d, U.g, U.d, U.a7, U.a7, U.d, U.d], [U.c, U.e7, U.am, U.c7, U.f, U.g7, U.c, U.c],
    ]

    /// One stage per strumming pattern, on a new chord every bar.
    static let ukuleleGrooves: [Level] = ukeGrooves.enumerated().map { i, groove in
        let chords = i < 3 ? [ukePairs[i][0], ukePairs[i][0], ukePairs[i][1], ukePairs[i][1]] : ukeFours[i % ukeFours.count]
        let names = chords.map(\.name).joined(separator: ", ")
        return rhythm(groove.name, groove.symbol, groove.skill, "\(groove.about) Chords: \(names).",
                      pattern: groove.pattern, chords)
    }

    /// The finale: whole songs on the hardest patterns, then two medleys.
    static var ukuleleFinale: [Level] {
        let songs = ukeGrooves.enumerated().suffix(6).map { i, groove in
            let chords = ukeSongs[i % ukeSongs.count]
            return rhythm("\(groove.name): The Whole Song", groove.symbol, "Holding a pattern steady through a whole song.",
                          "Eight bars: \(chords.map(\.name).joined(separator: ", ")). Play it through like a real song, steady to the end.",
                          pattern: groove.pattern, chords)
        }
        let medleys: [Level?] = [
            bossStage("Campfire Medley", "Clementine, My Bonnie and Camptown Races, one after another with no break.",
                      [.clementine, .bonnie, .camptown]),
            bossStage("Holiday Medley", "Good King Wenceslas, O Christmas Tree and We Wish You a Merry Christmas, back to back.",
                      [.goodKing, .christmasTree, .weWish]),
        ]
        return songs + medleys.compactMap { $0 }
    }
}
