import Foundation

// The electric guitar course. Every tune used here is in the public domain.
extension Level {
    static let electricEasy: [Level] = [
        // MARK: Easy · The Garage
        Level(
            title: "Meet the Strings", symbol: "guitars.fill",
            skill: "The six open strings are E, A, D, G, B and E.",
            cards: [
                card("Six strings, six notes",
                     "Played open, with no fingers down, the strings ring E, A, D, G, B, E from thickest to thinnest. Tap each dot to hear it.",
                     .notes(spots("E2 A2 D3 G3 B3 E4"))),
                card("Pickups, not a sound hole",
                     "An electric guitar is quiet on its own. Magnets under the strings, called pickups, turn each vibration into a signal for the amp.",
                     .notes(spots("E2 E4"))),
            ],
            // A riff from the first note, not a roll call: it still visits all six strings by name.
            challenge: "Open-string riff",
            steps: pick("E2 E2 A2 E2 D3 E2 A2 E2 G3 B3 E4 B3 G3 D3 A2 E2")),

        Level(
            title: "Frets & Half Steps", symbol: "ruler.fill",
            skill: "Each fret raises the pitch by one half step.",
            cards: [
                card("Frets are a ruler for sound",
                     "Press a string behind a fret and the ringing part gets shorter, so the note gets higher. One fret is one half step, the smallest step in most music.",
                     .notes((0...5).map { at(0, $0) })),
            ],
            challenge: "Your first riff",
            steps: pick("E2 G2 A2 B2 A2 G2 E2")),

        Level(
            title: "Alternate Picking", symbol: "arrow.up.arrow.down",
            skill: "Alternate picking: down, up, down, up keeps repeated notes even.",
            cards: [
                card("The most famous four notes",
                     "Beethoven opened his Fifth Symphony in 1808 with three short notes and one long one. Pick the repeats down-up-down so your hand never stops moving.",
                     .notes(spots("G3 D#3 F3 D3"))),
            ],
            challenge: "Beethoven's Fifth",
            steps: pick("G3 G3 G3 D#3 F3 F3 F3 D3")),

        Level(
            title: "The Musical Alphabet", symbol: "textformat.abc",
            skill: "Natural notes run A to G. B to C and E to F are one fret apart; the rest are two.",
            cards: [
                card("Seven letters, then repeat",
                     "Notes are named A to G, then start over an octave higher. Most neighbours sit two frets apart, but B to C and E to F are only one. Sharps (♯) fill the gaps.",
                     .notes(spots("E2 F2 G2 A2 B2 C3 D3 E3"))),
            ],
            challenge: "Octave climb",
            steps: pick("E2 F2 G2 A2 B2 C3 D3 E3")),

        Level(
            title: "Power Chords", symbol: "bolt.fill",
            skill: "A power chord is just the root and the fifth: the sound of rock guitar.",
            cards: [
                card("Two notes, huge sound",
                     "A power chord is a root note and the note seven frets above it, the fifth, plus the root again an octave up. It is neither major nor minor.",
                     .chords([.e5])),
                card("Plug in",
                     "Overdrive pushes the amp until the signal clips, adding grit and sustain. Power chords stay clear even when it is loud. Hear the difference.",
                     .amp(.e5)),
            ],
            challenge: "Overdrive stomp",
            steps: strum(.e5, .g5, .a5, .g5, .e5),
            overdrive: true),

        Level(
            title: "One Shape, Any Chord", symbol: "arrow.left.arrow.right",
            skill: "Slide the power chord shape along the neck to play any chord.",
            cards: [
                card("The movable shape",
                     "Keep your fingers in the same shape and slide: one fret up from E5 is F5, three frets up is G5. Beethoven's Ode to Joy goes E E F G G F E D. Play each note as a power chord.",
                     .chords([.e5, .f5, .g5, .d5])),
            ],
            challenge: "Ode to Joy, turned up",
            steps: strum(.e5, .e5, .f5, .g5, .g5, .f5, .e5, .d5),
            overdrive: true),

        Level(
            title: "Pedal Tones", symbol: "pin.fill",
            skill: "A pedal tone is one note you keep returning to while a melody moves around it.",
            cards: [
                card("Home base",
                     "Many heavy riffs bounce off the open low E string: play a note, come back to E, play another, come back again. The E is the pedal tone.",
                     .notes(spots("E2 G2 A2 A#2"))),
            ],
            challenge: "Pedal to the metal",
            steps: pick("E2 G2 E2 A2 E2 A#2 E2 A2"),
            overdrive: true),

        Level(
            title: "The Minor Scale", symbol: "moon.fill",
            skill: "The natural minor scale: whole, half, whole, whole, half, whole, whole.",
            cards: [
                card("The dark scale",
                     "A whole step is two frets, a half step is one. Follow whole, half, whole, whole, half, whole, whole from E and you get E minor: E F♯ G A B C D E.",
                     .notes(spots("E2 F#2 G2 A2 B2 C3 D3 E3"))),
                card("Grieg's troll riff",
                     "Edvard Grieg wrote In the Hall of the Mountain King in 1875. It creeps up the first five notes of the minor scale, then borrows notes from outside it for menace.",
                     .notes(spots("E2 F#2 G2 A2 B2 A#2 F2"))),
            ],
            challenge: "In the Hall of the Mountain King",
            steps: pick("E2 F#2 G2 A2 B2 G2 B2 A#2 F#2 A#2 A2 F2 A2"),
            overdrive: true),

        Level(
            title: "Octaves", symbol: "arrow.up.right",
            skill: "An octave is the same note, higher: two strings up and two frets up.",
            cards: [
                card("Same name, twice as fast",
                     "A string vibrating twice as fast sounds the same note one octave up. From any note on the two thick strings, go two strings up and two frets up to find it.",
                     .notes([at(0, 0), at(2, 2), at(0, 3), at(2, 5), at(1, 0), at(3, 2)])),
            ],
            challenge: "Octave jumps",
            steps: [at(0, 0), at(2, 2), at(0, 3), at(2, 5), at(1, 0), at(3, 2)].map { .note($0) }),

        Level(
            title: "Boss Stage: Garage Show", symbol: "crown.fill",
            skill: "A riff mixes chord hits with single notes that connect them.",
            cards: [
                card("Chords hit, notes move",
                     "Put it together: a power chord lands, two single notes walk you to the next chord. That push and pull is what makes a riff.",
                     .chords([.e5, .g5, .a5])),
            ],
            challenge: "The garage riff",
            steps: strum(.e5) + pick("G2 A2") + strum(.g5) + pick("A2 B2") + strum(.a5) + pick("G2") + strum(.e5),
            overdrive: true),

    ]

    static let electricIntermediate: [Level] = [
        // MARK: Intermediate · The Club
        Level(
            title: "Minor Pentatonic", symbol: "flame.fill",
            skill: "The A minor pentatonic box is home base for rock and blues solos.",
            cards: [
                card("Five notes, no wrong ones",
                     "Penta means five. The minor pentatonic keeps five notes of the minor scale and drops the two that clash most. In A: A, C, D, E, G.",
                     .notes(spots("A2 C3 D3 E3 G3 A3", from: 5, frets: 4))),
                card("The box",
                     "At the 5th fret these notes make a box under your fingers. Learn it once and you can slide it to any key.",
                     .notes(spots("A2 C3 D3 E3 G3 A3 C4 D4 E4 G4 A4 C5", from: 5, frets: 4))),
            ],
            challenge: "Up and down the box",
            steps: pick("A2 C3 D3 E3 G3 A3 G3 E3 D3 C3 A2", from: 5, frets: 4),
            startFret: 5, fretCount: 4, overdrive: true),

        Level(
            title: "Your First Solo", symbol: "music.mic",
            skill: "A lick is a short phrase built from a scale. Solos are licks strung together.",
            cards: [
                card("Say something short",
                     "You do not play a scale in a solo, you pick a few notes from it and make a phrase, like a sentence. Start high, wander down, land on A, the home note.",
                     .notes(spots("A2 C3 D3 E3 G3 A3", from: 5, frets: 4))),
            ],
            challenge: "Solo lick in A",
            steps: pick("E3 G3 A3 G3 E3 D3 C3 D3 A2", from: 5, frets: 4),
            startFret: 5, fretCount: 4, overdrive: true),

        Level(
            title: "The Blues Scale", symbol: "drop.fill",
            skill: "The blues scale adds one blue note, the flat fifth, to the minor pentatonic.",
            cards: [
                card("One extra note",
                     "Squeeze a D♯ between D and E and the pentatonic turns into the blues scale. That in-between note sounds tense on its own, so pass through it, never stop on it.",
                     .notes(spots("A2 C3 D3 D#3 E3 G3 A3", from: 5, frets: 4))),
            ],
            challenge: "Blue note lick",
            steps: pick("A2 C3 D3 D#3 E3 G3 A3 G3 E3 D#3 D3 C3 A2", from: 5, frets: 4),
            startFret: 5, fretCount: 4, overdrive: true),

        Level(
            title: "12-Bar Blues", symbol: "music.quarternote.3",
            skill: "The 12-bar blues arranges the I, IV and V chords in a fixed pattern.",
            cards: [
                card("One map, endless songs",
                     "Blues and early rock and roll share one map: twelve bars built from the chords on notes 1, 4 and 5 of the scale. In A those are A, D and E.",
                     .chords([.a5, .d5, .e5])),
                card("The pattern",
                     "Four bars of I. Two of IV, two of I. Then V, IV, I, and a V turnaround that launches you back to the top.",
                     .bars([("I", .a5), ("I", .a5), ("I", .a5), ("I", .a5),
                            ("IV", .d5), ("IV", .d5), ("I", .a5), ("I", .a5),
                            ("V", .e5), ("IV", .d5), ("I", .a5), ("V", .e5)])),
            ],
            challenge: "Blues in A, the short version",
            steps: strum(.a5, .d5, .a5, .e5, .d5, .a5),
            overdrive: true),

        Level(
            title: "The Boogie Line", symbol: "tram.fill",
            skill: "The boogie pattern rocks between the fifth and the sixth above each root.",
            cards: [
                card("Root, fifth, sixth, fifth",
                     "Early rock and roll rhythm guitar is one small move: play the root, the fifth, reach two frets higher for the sixth, and come back. Then do the same on the IV and V.",
                     .notes(spots("A2 E3 F#3 D3 A3 B3"))),
            ],
            challenge: "Boogie in A",
            steps: pick("A2 E3 F#3 E3 D3 A3 B3 A3 E2 B2 C#3 B2")),

        Level(
            title: "The Major Scale", symbol: "stairs",
            skill: "Every major scale follows whole, whole, half, whole, whole, whole, half.",
            cards: [
                card("A recipe for do-re-mi",
                     "Every major scale uses the same recipe: W W H W W W H. Start on D and the first four notes are D, E, F♯, G.",
                     .notes([at(2, 0), at(2, 2), at(2, 4), at(2, 5)])),
                card("Pachelbel's Canon",
                     "Johann Pachelbel's Canon, written around 1680, has a melody that simply walks down the D major scale. It is a favourite for rock guitar covers.",
                     .notes(spots("F#4 E4 D4 C#4 B3 A3"))),
            ],
            challenge: "Canon in D lead line",
            steps: pick("F#4 E4 D4 C#4 B3 A3 B3 C#4"),
            overdrive: true),

        Level(
            title: "Arpeggios", symbol: "sparkles",
            skill: "An arpeggio is a chord played one note at a time.",
            cards: [
                card("Chords, unrolled",
                     "A G major chord is G, B and D. Play them one by one and you have an arpeggio. Mozart's Eine kleine Nachtmusik (1787) opens by bouncing between exactly those notes.",
                     .notes(spots("G3 B3 D4 D3"))),
            ],
            challenge: "Eine kleine Nachtmusik",
            steps: pick("G3 D3 G3 D3 G3 D3 G3 B3 D4 C4 A3 C4 A3 C4 A3 F#3 A3 D3")),

        Level(
            title: "Roots on the A String", symbol: "arrow.down.right",
            skill: "Power chords can start on the A string too, which keeps chord changes close together.",
            cards: [
                card("A second home row",
                     "The same shape works one string over. A5 is open, C5 starts at the 3rd fret, D5 at the 5th. Jumping from A up to C, the flat third, is a classic rock move.",
                     .chords([.a5, .c5, .d5High])),
            ],
            challenge: "Three-chord climb",
            steps: strum(.a5, .c5, .d5High, .c5, .a5),
            fretCount: 7, overdrive: true),

        Level(
            title: "The Ostinato", symbol: "bell.fill",
            skill: "An ostinato is a short figure repeated over and over while the music changes around it.",
            cards: [
                card("Four notes on repeat",
                     "Mykola Leontovych built Carol of the Bells (1916) from a single four-note figure. Later the same figure reappears two notes higher. Lock into it like a machine.",
                     .notes(spots("A3 B3 C4 D4 E4"))),
            ],
            challenge: "Carol of the Bells",
            steps: pick("C4 B3 C4 A3 C4 B3 C4 A3 E4 D4 E4 C4 E4 D4 E4 C4")),

        Level(
            title: "Boss Stage: Club Night", symbol: "crown.fill",
            skill: "Harmonic minor raises the seventh note, creating a dramatic pull back to the root.",
            cards: [
                card("Bach, plugged in",
                     "Bach's Toccata and Fugue in D minor is the sound of a haunted organ. The C♯, one fret below D, is the raised seventh that makes it so dramatic. Rock guitarists love it.",
                     .notes(spots("D4 E4 F4 G4 A4 C#4"))),
            ],
            challenge: "Toccata in D minor",
            steps: pick("A4 G4 A4 G4 F4 E4 D4 C#4 D4 A3 G3 A3 E3 F3 C#3 D3"),
            overdrive: true),

    ]

    static let electricHard: [Level] = [
        // MARK: Hard · The Arena
        Level(
            title: "Hammer-ons & Pull-offs", symbol: "hammer.fill",
            skill: "Legato: sound a second note with your fretting hand instead of picking again.",
            cards: [
                card("Let the left hand play",
                     "Pick an open string, then hammer a finger down on the 2nd fret: a new note with no pick. Flick the finger off sideways to pull off back to the open string. Smooth and fast.",
                     .notes(spots("D3 E3 G3 A3 B3 D4 E4"))),
            ],
            challenge: "Legato ladder",
            steps: pick("D3 E3 D3 G3 A3 G3 B3 D4 B3 E4"),
            overdrive: true),

        Level(
            title: "The Full Box", symbol: "square.grid.3x3.fill",
            skill: "The pentatonic box covers all six strings: two octaves under one hand position.",
            cards: [
                card("Two octaves, one position",
                     "The box does not stop at the D string. Keep the same two-notes-per-string idea all the way to the thin E and you can solo across two octaves without moving your hand.",
                     .notes(spots("A2 C3 D3 E3 G3 A3 C4 D4 E4 G4 A4 C5", from: 5, frets: 4))),
            ],
            challenge: "Two-octave run",
            steps: pick("A2 C3 D3 E3 G3 A3 C4 D4 E4 G4 A4 C5", from: 5, frets: 4),
            startFret: 5, fretCount: 4, overdrive: true),

        Level(
            title: "Sequences", symbol: "repeat",
            skill: "A sequence repeats a small pattern, starting one note higher each time.",
            cards: [
                card("Groups of three",
                     "Play three notes up the scale, go back one, play three more. Fast solos are often just a simple sequence like this, repeated at speed.",
                     .notes(spots("A2 C3 D3 E3 G3 A3", from: 5, frets: 4))),
            ],
            challenge: "Threes",
            steps: pick("A2 C3 D3 C3 D3 E3 D3 E3 G3 E3 G3 A3", from: 5, frets: 4),
            startFret: 5, fretCount: 4, overdrive: true),

        Level(
            title: "An Exotic Scale", symbol: "globe",
            skill: "Phrygian dominant: a flat second next to a major third gives an unmistakable sound.",
            cards: [
                card("One fret, then three",
                     "Start on E, go up just one fret to F, then leap three frets to G♯. That lopsided start is the Phrygian dominant scale. The folk melody Hava Nagila is built from it.",
                     .notes(spots("E3 F3 G#3 A3 B3 C4 D4 E4"))),
            ],
            challenge: "Hava Nagila",
            steps: pick("E3 E3 G#3 F3 E3 G#3 G#3 B3 A3 G#3 A3 A3 C4 B3 A3 G#3 F3 E3"),
            overdrive: true),

        Level(
            title: "The Chromatic Scale", symbol: "ladybug.fill",
            skill: "The chromatic scale uses all twelve notes, one fret at a time.",
            cards: [
                card("Every single fret",
                     "Climb one fret at a time and you play every note there is. Bizet's Habanera from the opera Carmen (1875) slides down the chromatic scale to sound sly.",
                     .notes(spots("A3 A#3 B3 C4 C#4 D4"))),
            ],
            challenge: "Habanera",
            steps: pick("A3 A#3 B3 C4 C#4 D4 C#4 C4 C4 C4 B3 A#3 A3")),

        Level(
            title: "Seventh Chords", symbol: "7.circle.fill",
            skill: "A dominant seventh chord adds a flat seventh: restless, bluesy and eager to move on.",
            cards: [
                card("Four notes instead of three",
                     "Add the note two frets below the root to a major chord and it becomes a seventh chord. Blues players use them on every chord of the 12-bar pattern.",
                     .chords([.a7, .d7, .e7])),
            ],
            challenge: "Seventh-chord blues",
            steps: strum(.a7, .d7, .a7, .e7, .d7, .a7)),

        Level(
            title: "Barre Chords", symbol: "rectangle.portrait.fill",
            skill: "A barre chord uses one finger as a movable nut, so one shape plays every major chord.",
            cards: [
                card("Your finger is the nut",
                     "Lay your first finger flat across all six strings and build an E chord shape in front of it. At the 1st fret that is F, at the 3rd it is G, at the 5th it is A.",
                     .chords([.fBarre, .gBarre, .aBarre])),
            ],
            challenge: "Barre climb",
            steps: strum(.fBarre, .gBarre, .aBarre, .gBarre),
            fretCount: 7),

        Level(
            title: "Lead Meets Rhythm", symbol: "hare.fill",
            skill: "Scale runs sound strongest when they land on a chord hit.",
            cards: [
                card("The chase",
                     "The second half of Grieg's Mountain King theme runs up the E minor scale to the high E, tumbles back down, and you finish it with a power chord.",
                     .notes(spots("E2 F#2 G2 A2 B2 D3 E3"))),
            ],
            challenge: "Mountain King: the chase",
            steps: pick("E2 F#2 G2 A2 B2 G2 B2 E3 D3 B2 G2 B2 D3") + strum(.e5),
            overdrive: true),

        Level(
            title: "Neoclassical Lead", symbol: "building.columns.fill",
            skill: "Classical melodies and a rock tone: the heart of neoclassical guitar.",
            cards: [
                card("Beethoven's trill",
                     "Für Elise (1810) opens by rocking between E and the note one fret below it, then falls through an A minor arpeggio. Played with overdrive it sounds like a shred solo.",
                     .notes(spots("E4 D#4 B3 D4 C4 A3"))),
            ],
            challenge: "Für Elise",
            steps: pick("E4 D#4 E4 D#4 E4 B3 D4 C4 A3 C3 E3 A3 B3 E3 G#3 B3 C4"),
            overdrive: true),

        Level(
            title: "Boss Stage: Headliner", symbol: "trophy.fill",
            skill: "Riffs and fills: power chords answered by pentatonic licks and a blues walk-up.",
            cards: [
                card("Call and response",
                     "The big finish trades off: a chunky chord, a quick lick from E minor pentatonic (E, G, A, B, D), another chord, and a chromatic walk back up to E.",
                     .notes(spots("E2 G2 A2 A#2 B2 D3 E3 G3"))),
            ],
            challenge: "The headline riff",
            steps: strum(.e5) + pick("D3 E3 G3") + strum(.a5) + pick("G3 E3 D3") + strum(.e5)
                + pick("G2 A2 A#2 B2") + strum(.e5),
            overdrive: true),
    ]
}
