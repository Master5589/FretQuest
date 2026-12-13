import Foundation

// More of the electric course's easy, intermediate and hard stages.
// Every tune used here is traditional or in the public domain.
extension Level {
    static let electric = course(
        .electric,
        easy: woven(electricEasy + electricEasyMore, electricRiffsEasy),
        intermediate: woven(electricIntermediate + electricIntermediateMore, electricRiffsIntermediate),
        hard: woven(electricHard + electricHardMore, electricRiffsHard),
        encore: electricHeadline)

    // MARK: Easy · The Garage (continued)
    static let electricEasyMore: [Level] = [
        tune("Walking the Bass Strings", "figure.walk",
             "Natural notes on the A and D strings: A, B, C, D, E.",
             "Bass walk",
             "The A string holds A, B and C. The D string carries on with D and E. Walk up and come back down.",
             "A2 B2 C3 D3 E3 D3 C3 B2 A2"),

        tune("The Thin Strings", "bell.fill",
             "Notes on the B and high E strings: C, D, E, F, G.",
             "Frère Jacques",
             "This French round from the 1700s says every phrase twice, which makes it easy to remember.",
             "C4 D4 E4 C4 C4 D4 E4 C4 E4 F4 G4 E4 F4 G4"),

        tune("String Skipping", "arrow.up.and.down",
             "Skipping strings: jump over a string without sounding it.",
             "Skip riff",
             "Riffs often leap from a thick string to one two strings away. Aim for the string you want and let your hand rest on the ones between.",
             "E2 D3 E2 E3 G2 D3 G2 E3", overdrive: true),

        tune("A Sharp in the Chord", "number",
             "A major is A, C sharp and E.",
             "A major climb",
             "The middle note of an A major chord is C♯, one fret above C. Climb the chord one note at a time and come back.",
             "A2 C#3 E3 A3 E3 C#3 A2"),

        tune("Minor and Major Thirds", "3.circle.fill",
             "A minor third is three frets. A major third is four.",
             "Thirds riff",
             "From E, three frets up is G: a minor third, dark. Four frets up is G♯: a major third, bright. One fret changes the mood.",
             "E2 G2 E2 G#2 E2 G2 A2 E2", overdrive: true),

        tune("Perfect Fifths", "5.circle.fill",
             "A perfect fifth is seven frets up: one string over and two frets along.",
             "Root and fifth",
             "The fifth is the strongest partner a note has, which is why power chords are built from it. Play each root, then its fifth.",
             "E2 B2 A2 E3 G2 D3 E2", overdrive: true),

        tune("A Marching Tune", "flag.fill",
             "A whole tune across the D and G strings.",
             "Yankee Doodle",
             "This marching song from the 1700s moves mostly by step, so your fingers hardly have to travel.",
             "G3 G3 A3 B3 G3 B3 A3 D3 G3 G3 A3 B3 G3 F#3"),

        changes("Rock Changes", "guitars.fill",
                "Three power chords, D5, C5 and G5, make a classic rock cadence.",
                "A great many rock choruses step down from D to C and land on G. All three are power chords, so your hand keeps one shape.",
                [("I", .d5), ("♭VII", .c5), ("IV", .g5), ("I", .d5)], overdrive: true),

        tune("Repeated Notes", "hare.fill",
             "Repeating a note cleanly before the melody moves on.",
             "Old MacDonald Had a Farm",
             "Most of this tune is notes said twice or three times. Keep each repeat as clear as the first.",
             "G3 G3 G3 D3 E3 E3 D3 B3 B3 A3 A3 G3"),

        Level(title: "Slides", symbol: "arrow.right",
              skill: "A slide glides one finger along the string to the next note.",
              cards: [card("Don't lift, glide",
                           "Pick a note, keep the finger pressed down, and slide it two frets higher. The pitch smears upward. Here every slide goes from the 3rd fret to the 5th.",
                           .notes([at(0, 3), at(0, 5), at(1, 3), at(1, 5)]))],
              challenge: "Slide riff",
              steps: [at(0, 3), at(0, 5), at(1, 3), at(1, 5), at(0, 5), at(0, 3)].map { .note($0) },
              overdrive: true),

        tune("Seven in a Row", "snowflake",
             "Alternate picking through a long run of the same note.",
             "Jingle Bells",
             "James Pierpont's song from 1857 opens with the same note seven times. Down, up, down, up: let the pick swing like a pendulum.",
             "E4 E4 E4 E4 E4 E4 E4 G4 C4 D4 E4"),

        tune("Major Against Minor", "circle.lefthalf.filled",
             "Major arpeggios sound bright and minor ones dark. Only the third is different.",
             "E major up, E minor down",
             "Go up through E, G♯ and B, then come down through B, G and E. The same chord, with one note moved one fret.",
             "E2 G#2 B2 E3 B2 G2 E2"),

        tune("Up the Thin String", "building.columns.fill",
             "A melody high on the thin E string, reaching the 5th fret.",
             "London Bridge",
             "This nursery tune sits almost entirely on one string, so you can watch the notes rise and fall along the neck.",
             "G4 A4 G4 F4 E4 F4 G4 D4 E4 F4 E4 F4 G4"),

        tune("Three-Note Tune", "cloud.fill",
             "A whole melody from just three notes and one leap.",
             "Mary Had a Little Lamb",
             "E, D and C carry nearly the entire song. Listen for the single leap up to G near the end.",
             "E4 D4 C4 D4 E4 E4 E4 D4 D4 D4 E4 G4 G4"),

        Level(title: "Boss Stage: First Gig", symbol: "crown.fill",
              skill: "Chords, fills and string changes working together in one riff.",
              cards: [card("Your first set list",
                           "Three power chords, with two-note fills that walk you from one to the next. Hit the chord, then play the fill.",
                           .chords([.a5, .d5, .e5]))],
              challenge: "First gig riff",
              steps: strum(.a5) + pick("C3 D3") + strum(.d5) + pick("C3 A2") + strum(.e5) + pick("G2 A2") + strum(.a5),
              overdrive: true),
    ]

    // MARK: Intermediate · The Club (continued)
    static let electricIntermediateMore: [Level] = [
        box("Pentatonic Position 2", "2.circle.fill",
            "The second pentatonic position begins where the first one ends.",
            "The five notes of A minor pentatonic repeat all over the neck. Position 2 sits at the 7th fret and shares its lower edge with position 1.",
            notes: "A C D E G", from: 7, frets: 4),

        box("Pentatonic Position 3", "3.circle.fill",
            "Position 3 reaches from the 9th fret to the 13th.",
            "This one needs a small stretch on two strings. It is where many guitarists go when a solo climbs.",
            notes: "A C D E G", from: 9, frets: 5),

        box("Pentatonic Position 4", "4.circle.fill",
            "Position 4 sits at the 12th fret, one octave above the open strings.",
            "At the 12th fret every note is the octave of the open string, so shapes you know from the nut reappear here.",
            notes: "A C D E G", from: 12, frets: 4),

        box("Pentatonic Position 5", "5.circle.fill",
            "Position 5 lies just below position 1 and completes the set.",
            "The fifth shape lives at the 2nd fret, right under the box you learned first. With all five you can solo anywhere on the neck.",
            notes: "A C D E G", from: 2, frets: 4),

        run("E Minor Pentatonic, Open", "bolt.horizontal.fill",
            "E minor pentatonic in open position: E, G, A, B, D.",
            "Slide the box down to the nut and the open strings do half the work. A huge share of classic rock riffs live right here.",
            root: "E2", Pattern.minorPentatonic, octaves: 2, overdrive: true),

        run("G Major Scale", "g.circle.fill",
            "G major has one sharp: F♯.",
            "Whole, whole, half, whole, whole, whole, half from G gives G A B C D E F♯ G. The seventh note needs a sharp to keep the pattern.",
            root: "G2", Pattern.major),

        run("A Major Scale", "a.circle.fill",
            "A major has three sharps: C♯, F♯ and G♯.",
            "Start the same recipe on A and three notes need sharps. This is the key of countless rock and country songs.",
            root: "A2", Pattern.major),

        run("E Major Scale", "e.circle.fill",
            "E major has four sharps: F♯, G♯, C♯ and D♯.",
            "The guitar's home key. The scale fits neatly on the three thick strings: open, 2nd fret, 4th fret.",
            root: "E2", Pattern.major),

        run("C Major Scale", "c.circle.fill",
            "C major uses only natural notes: C D E F G A B C.",
            "No sharps and no flats. On a piano these are the white keys, and every other major scale is this one shifted.",
            root: "C3", Pattern.major),

        run("A Minor Scale", "moon.fill",
            "A natural minor uses only natural notes: A B C D E F G A.",
            "Same notes as C major, but starting from A. Whole, half, whole, whole, half, whole, whole.",
            root: "A2", Pattern.minor),

        run("D Minor Scale", "moon.stars.fill",
            "D minor has one flat, B♭, shown here as A♯.",
            "Often called the saddest key. Its sixth note is one fret lower than in D major's cousin scales, and that flat gives it weight.",
            root: "D3", Pattern.minor),

        run("B Minor Scale", "moon.circle.fill",
            "B minor has two sharps, F♯ and C♯, the same as D major.",
            "B minor is the relative minor of D major: the same seven notes with a different home.",
            root: "B2", Pattern.minor, overdrive: true),

        Level(title: "Relative Major and Minor", symbol: "link",
              skill: "Every major scale shares all its notes with a minor scale that starts on its sixth note.",
              cards: [card("Same notes, different home",
                           "C major and A minor use the same seven notes. Start on C and it sounds bright; start on A and it sounds dark. Play one after the other.",
                           .notes(spots("A2 B2 C3 D3 E3 F3 G3 A3 B3 C4")))],
              challenge: "C major, then A minor",
              steps: pick("C3 D3 E3 F3 G3 A3 B3 C4 A2 B2 C3 D3 E3 F3 G3 A3")),

        run("Scale in Thirds", "3.square.fill",
            "Playing a scale in thirds: skip a note, step back, skip again.",
            "Instead of going straight up, play notes 1 and 3, then 2 and 4, then 3 and 5. It turns a plain scale into a melody.",
            root: "C3", Pattern.major, shape: .thirds),

        tune("Major and Minor Triads", "triangle.fill",
             "A triad is a three-note chord: major is root, major third, fifth; minor lowers the third.",
             "C major, then A minor",
             "Climb C, E, G and come back, then do the same with A, C, E. Two of the three notes are shared.",
             "C3 E3 G3 C4 G3 E3 A2 C3 E3 A3 E3 C3"),

        run("Dominant Seventh Arpeggio", "7.square.fill",
            "A dominant seventh arpeggio is root, third, fifth and flat seventh.",
            "Add the note two frets below the octave to a major triad and it turns bluesy. A7 is A, C♯, E and G.",
            root: "A2", Pattern.dominant7),

        run("E Blues Scale", "drop.fill",
            "The E blues scale: E, G, A, A♯, B, D.",
            "The minor pentatonic plus one blue note between A and B. In the open position it almost plays itself.",
            root: "E2", Pattern.blues, overdrive: true),

        tune("Boogie-Woogie Line", "tram.fill",
             "The boogie-woogie bass line: 1, 3, 5, 6, flat 7, and back down.",
             "Boogie in E",
             "Pianists invented this rolling line and guitarists borrowed it. Play it on E, then move the whole pattern to A.",
             "E2 G#2 B2 C#3 D3 C#3 B2 G#2 A2 C#3 E3 F#3 G3 F#3 E3 C#3"),

        run("D Dorian", "d.circle.fill",
            "Dorian is a minor scale with a brighter sixth note.",
            "Play the natural notes from D to D. It is minor, but the B natural lifts it. Funk, blues-rock and folk all lean on Dorian.",
            root: "D3", Pattern.dorian),

        run("G Mixolydian", "g.square.fill",
            "Mixolydian is a major scale with a flat seventh.",
            "Play the natural notes from G to G. It is major except for the F natural, which gives rock and blues their swagger.",
            root: "G2", Pattern.mixolydian),

        changes("Rock in A", "bolt.fill",
                "The I, flat VII and IV chords: a staple of rock rhythm guitar.",
                "Borrowing the chord two frets below home (G in the key of A) is one of rock's favourite moves.",
                [("I", .a5), ("♭VII", .g5), ("IV", .d5), ("I", .a5)], overdrive: true),

        changes("Minor-Key Rock", "bolt.circle.fill",
                "In a minor key the flat VI and flat VII chords lead back home.",
                "A, down to F, up to G, back to A. Those two major chords climbing into the minor home chord sound heroic.",
                [("i", .a5), ("♭VI", .f5), ("♭VII", .g5), ("i", .a5)], overdrive: true),

        tune("Melody on the Beat", "music.note",
             "Playing a melody in time, one note per beat.",
             "Ode to Joy",
             "You know these notes as power chords. Now play the melody itself, placing each note exactly on the click.",
             "E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 E4 D4 D4", overdrive: true),

        tune("A Medieval Melody", "flame.fill",
             "Stepwise motion in D minor: a melody that never leaps far.",
             "Dies Irae",
             "This chant is about 800 years old, and composers and film scores have quoted it ever since. It moves in small steps around D.",
             "F4 E4 F4 D4 E4 C4 D4 D4", overdrive: true),

        tune("Long and Short Notes", "metronome.fill",
             "Mixing one-beat notes with half-beat notes.",
             "Korobeiniki",
             "This Russian folk song from 1861 alternates a long note with two quick ones. Count 1, 2-and, 3, 4-and.",
             "E4 B3 C4 D4 C4 B3 A3 A3 C4 E4 D4 C4 B3 C4 D4 E4 C4 A3 A3",
             beats: [1, 0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 1.5, 0.5, 1, 1, 1, 1, 2]),

        tune("Octave Riff", "arrow.up.right",
             "Bouncing between a note and its octave to thicken a riff.",
             "Octave bounce",
             "Play a low note, then the same note one octave higher. The riff keeps its tune but sounds twice as wide.",
             "E2 E3 G2 G3 A2 A3 G2 G3", overdrive: true),

        changes("Sliding Power Chords", "arrow.left.arrow.right",
                "Moving one power chord shape along the low E string.",
                "F5 at the 1st fret, G5 at the 3rd, A5 at the 5th. Keep the shape locked and slide the whole hand.",
                [("F5", .f5), ("G5", .g5), ("A5", .a5High), ("G5", .g5)], frets: 7, overdrive: true),

        tune("Spider Walk", "ant.fill",
             "Finger independence: one finger per fret, in order.",
             "Spider walk",
             "Frets 1, 2, 3 and 4 with fingers 1, 2, 3 and 4, then the next string. It is not music, but every fast player warms up with it.",
             "F2 F#2 G2 G#2 A#2 B2 C3 C#3 D#3 E3 F3 F#3"),

        run("A Harmonic Minor", "wand.and.stars",
            "Harmonic minor raises the seventh note of the minor scale.",
            "Take A minor and sharpen the G. The big gap between F and G♯ is the sound of classical and metal lead guitar.",
            root: "A2", Pattern.harmonicMinor, overdrive: true),

        tune("Boss Stage: Club Encore", "crown.fill",
             "Holding a long riff together at a steady tempo.",
             "In the Hall of the Mountain King, complete",
             "Both halves of Grieg's theme, back to back, with no pauses. The click will not wait for you.",
             "E2 F#2 G2 A2 B2 G2 B2 A#2 F#2 A#2 A2 F2 A2 E2 F#2 G2 A2 B2 G2 B2 E3 D3 B2 G2 B2 D3",
             overdrive: true),
    ]

    // MARK: Hard · The Arena (continued)
    static let electricHardMore: [Level] = [
        run("A Major Pentatonic", "sun.max.fill",
            "The major pentatonic: A, B, C♯, E, F♯.",
            "Five notes of the major scale with the two tense ones left out. It is the sweet, open sound of country and southern rock.",
            root: "A2", Pattern.majorPentatonic, octaves: 2),

        tune("Sweet and Sour", "circle.lefthalf.filled",
             "Mixing minor and major pentatonic by sliding the minor third up to the major third.",
             "Sweet and sour lick",
             "Blues players blur the line between minor and major. Play C, then nudge it up one fret to C♯, and the lick smiles.",
             "A2 C3 C#3 E3 F#3 G3 A3 G3 E3 C#3 C3 A2", overdrive: true),

        run("E Phrygian", "e.square.fill",
            "Phrygian is a minor scale with a flat second.",
            "Play the natural notes from E to E. The F, one fret above the root, gives it a Spanish and heavy-metal darkness.",
            root: "E2", Pattern.phrygian, overdrive: true),

        run("F Lydian", "f.circle.fill",
            "Lydian is a major scale with a sharp fourth.",
            "Play the natural notes from F to F. The B natural, where a B♭ would normally be, makes it float.",
            root: "F2", Pattern.lydian),

        run("B Locrian", "b.circle.fill",
            "Locrian has a flat second and a flat fifth: the least stable mode.",
            "Play the natural notes from B to B. With no solid fifth to rest on, it never feels settled.",
            root: "B2", Pattern.locrian, overdrive: true),

        run("A Melodic Minor", "waveform.path",
            "Melodic minor raises both the sixth and seventh notes of the minor scale.",
            "A minor with F♯ and G♯: minor at the bottom, major at the top. Jazz and fusion players build whole solos from it.",
            root: "A2", Pattern.melodicMinor),

        run("The Whole-Tone Scale", "circle.hexagongrid.fill",
            "The whole-tone scale has six notes, all two frets apart.",
            "With no half steps there is no home note at all. It sounds like a dream sequence in an old film.",
            root: "C3", Pattern.wholeTone),

        run("Diminished Seventh Arpeggio", "tornado",
            "A diminished seventh arpeggio stacks notes three frets apart.",
            "Every note is a minor third from the next, so the shape repeats every three frets. Tense, dramatic and a neoclassical favourite.",
            root: "B2", Pattern.diminished7, octaves: 2, frets: 7, overdrive: true),

        tune("Seventh Arpeggios", "7.circle.fill",
             "Major seventh and minor seventh arpeggios: four-note chords played one note at a time.",
             "C major 7, then A minor 7",
             "C, E, G and B make a major seventh chord. A, C, E and G make a minor seventh. Notice they share three notes.",
             "C3 E3 G3 B3 G3 E3 A2 C3 E3 G3 E3 C3"),

        run("Two-Octave Arpeggio", "arrow.up.forward",
            "An arpeggio carried across all six strings in one position.",
            "A, C and E from the low E string to the high one without moving your hand. This is the outline of a sweep-picked arpeggio.",
            root: "A2", Pattern.minorTriad, octaves: 2, from: 5, frets: 4, overdrive: true),

        run("Two-Octave G Major", "square.stack.3d.up.fill",
            "A full two-octave major scale in one hand position.",
            "Starting from the 3rd fret, your four fingers cover frets 2 to 5 and the whole scale falls under them.",
            root: "G2", Pattern.major, octaves: 2, from: 2, frets: 4),

        run("Three Notes Per String", "3.circle.fill",
            "Three notes on every string makes scales even and fast.",
            "Lead players arrange scales three notes to a string so the picking pattern never changes. Here is A minor over two octaves.",
            root: "A2", Pattern.minor, octaves: 2, from: 5, frets: 6, overdrive: true),

        run("Sequences in Fours", "4.square.fill",
            "A sequence in fours: four notes up, step back, four more.",
            "The same idea as threes with one more note in each group. It is the backbone of fast pentatonic playing.",
            root: "A2", Pattern.minorPentatonic, shape: .fours, from: 5, frets: 4, overdrive: true),

        tune("Pedal Point", "pin.fill",
             "A pedal point keeps returning to one note while the other voice moves.",
             "Pedal point lick",
             "Bach used this constantly: a fixed note alternating with a line that walks down and back up. Here A is the anchor.",
             "A3 E4 A3 D4 A3 C4 A3 B3 A3 C4 A3 D4 A3 E4", overdrive: true),

        run("Harmonic Minor Run", "wand.and.rays",
            "E harmonic minor across two octaves.",
            "E minor with a D♯. Run it over two octaves and you have the raw material of neoclassical shred.",
            root: "E2", Pattern.harmonicMinor, octaves: 2, overdrive: true),

        tune("A Violin Showpiece", "music.note.list",
             "A theme built on repeated notes and small turns.",
             "Caprice No. 24",
             "Niccolò Paganini published this theme in 1820, and rock guitarists have been borrowing it ever since.",
             "A3 A3 A3 C4 B3 A3 E4 E4 E4 G#4 F#4 E4", overdrive: true),

        tune("Fast Turns", "arrow.triangle.2.circlepath",
             "A turn circles a note: above, on, below, on.",
             "Rondo alla Turca",
             "Mozart's Turkish march from 1783 is made of quick four-note turns that each land on a long note.",
             "B3 A3 G#3 A3 C4 D4 C4 B3 C4 E4 F4 E4 D#4 E4",
             beats: [0.5, 0.5, 0.5, 0.5, 2, 0.5, 0.5, 0.5, 0.5, 2, 0.5, 0.5, 0.5, 2]),

        tune("String-Skipping Arpeggios", "arrow.up.and.down",
             "Skipping strings inside an arpeggio for a wide, open sound.",
             "Wide A minor",
             "Instead of playing neighbouring strings, leap over one. The same three notes suddenly span the whole neck.",
             "A2 E3 C4 E3 A2 E3 C4 E4 C4 E3", overdrive: true),

        Level(title: "Blues Lead", symbol: "music.mic",
              skill: "Trading chords and licks through a blues progression.",
              cards: [card("Answer every chord",
                           "The rhythm chord asks a question and your lick answers it. Each lick uses the A blues scale and ends ready for the next chord.",
                           .notes(spots("A3 C4 D4 D#4 E4 G4")))],
              challenge: "Call and response in A",
              steps: strum(.a5) + pick("C4 D4 D#4 E4 G4 E4") + strum(.d5) + pick("E4 D#4 D4 C4 A3")
                  + strum(.e5) + pick("G3 A3") + strum(.a5),
              overdrive: true),

        tune("Chromatic Passing Tones", "ladybug.fill",
             "Passing tones fill the gaps between scale notes.",
             "Chromatic walk",
             "Slip an extra fret between two scale notes and a plain riff starts to slither. The extra notes pass by; they never stay.",
             "E2 G2 G#2 A2 A#2 B2 D3 D#3 E3 D3 B2 A2 G2 E2", overdrive: true),

        tune("Eighth Notes", "metronome.fill",
             "Eighth notes split each beat in two: count 1-and-2-and.",
             "Eighth-note study",
             "Some notes here last a full beat and some only half. Keep counting the 'and' between the clicks.",
             "E3 G3 A3 G3 E3 G3 A3 B3 A3 G3 E3",
             beats: [1, 0.5, 0.5, 1, 1, 0.5, 0.5, 1, 0.5, 0.5, 2], overdrive: true),

        box("Speed Builder: The Box", "speedometer",
            "The full pentatonic box at a quick, even tempo.",
            "Nothing new to learn here. The only question is whether every note still lands on the click when the click gets faster.",
            notes: "A C D E G", from: 5, frets: 4).tempo(104),

        run("Speed Builder: Scale Run", "hare.fill",
            "A two-octave minor scale at tempo, up and back.",
            "Three notes per string, two octaves, at 112 beats per minute. Stay relaxed: tension is what makes fast playing fall apart.",
            root: "A2", Pattern.minor, octaves: 2, from: 5, frets: 6, overdrive: true, bpm: 112),

        tune("Speed Builder: Trills", "bolt.fill",
             "Quick alternation between neighbouring notes while the line descends.",
             "Falling trills",
             "Rock back and forth between two notes, drop down a step, and do it again. Keep it even all the way to the bottom.",
             "E4 F4 E4 F4 E4 D4 E4 D4 C4 D4 C4 B3 C4 B3 A3", bpm: 116, overdrive: true),

        Level(title: "Master Stage: The Encore", symbol: "star.circle.fill",
              skill: "Everything at once, at tempo: power chords, pentatonic runs, arpeggios and a classical finale.",
              cards: [card("The encore",
                           "One long piece with no pauses: a two-octave pentatonic run, a harmonic minor descent, an arpeggio across the strings, Bach's Toccata and Grieg's Mountain King. Nine out of ten steps must land on the beat.",
                           .notes(spots("E2 G2 A2 B2 D3 E3 G3 A3 B3 D4 E4")))],
              challenge: "The Encore",
              steps: strum(.e5) + pick("E2 G2 A2 B2 D3 E3 G3 A3 B3 D4 E4")
                  + strum(.a5) + pick("A4 G#4 F4 E4 D4 C4 B3 A3")
                  + pick("A2 C3 E3 A3 C4 E4")
                  + pick("A4 G4 A4 G4 F4 E4 D4 C#4 D4")
                  + strum(.d5) + pick("E2 F#2 G2 A2 B2 G2 B2 E3") + strum(.e5),
              overdrive: true, bpm: 112, passMark: 0.9),
    ]
}
