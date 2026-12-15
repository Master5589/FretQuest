import Foundation

// The acoustic guitar course. Every tune used here is traditional or in the public domain.
extension Level {
    static let acousticEasy: [Level] = [
        // MARK: Easy · The Campfire
        Level(
            title: "Meet the Strings", symbol: "guitars.fill",
            skill: "The six open strings are E, A, D, G, B and E.",
            cards: [
                card("Six strings, six notes",
                     "Played open, with no fingers down, the strings ring E, A, D, G, B, E from thickest to thinnest. Tap each dot to hear it.",
                     .notes(spots("E2 A2 D3 G3 B3 E4"))),
                card("A box that sings",
                     "An acoustic guitar needs no amp. The strings shake the wooden top, and the hollow body turns that into sound that fills a room.",
                     .notes(spots("E2 E4"))),
            ],
            // A fingerpicked roll over all six open strings: music from the first note, and every string by name.
            challenge: "Open-string roll",
            steps: pick("E2 B3 G3 B3 A2 B3 G3 B3 D3 G3 B3 E4 B3 G3 D3 E2")),

        Level(
            title: "First Fretted Notes", symbol: "ruler.fill",
            skill: "Each fret is one half step. E, F and G sit on the thin E string; C and D on the B string.",
            cards: [
                card("Five notes, one famous tune",
                     "Press just behind a fret and the note rises one half step per fret. With only C, D, E, F and G you can play the melody of Beethoven's Ode to Joy (1824).",
                     .notes(spots("C4 D4 E4 F4 G4"))),
            ],
            challenge: "Ode to Joy",
            steps: pick("E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 E4 D4 D4")),

        Level(
            title: "Steps and Leaps", symbol: "star.fill",
            skill: "Melodies move by step (next-door notes) or by leap (skipping notes).",
            cards: [
                card("Jump, then walk home",
                     "Twinkle, Twinkle starts with a big leap from G up to D, then walks back down one step at a time. Its melody is a French tune from 1761.",
                     .notes(spots("G3 A3 B3 C4 D4 E4"))),
            ],
            challenge: "Twinkle, Twinkle, Little Star",
            steps: pick("G3 G3 D4 D4 E4 E4 D4 C4 C4 B3 B3 A3 A3 G3")),

        Level(
            title: "The Bass Strings", symbol: "arrow.down",
            skill: "The three thick strings carry the bass notes that anchor every chord.",
            cards: [
                card("Low and loud",
                     "The thick E, A and D strings are the bass of the guitar. Try the old knock-on-the-door rhythm, Shave and a Haircut, down low.",
                     .notes(spots("G2 A2 B2 C3"))),
            ],
            challenge: "Shave and a Haircut",
            steps: pick("C3 G2 G2 A2 G2 B2 C3")),

        Level(
            title: "First Chords", symbol: "hand.raised.fingers.spread.fill",
            skill: "A chord stacks a root, a third and a fifth. The third decides major or minor.",
            cards: [
                card("What is a chord?",
                     "A chord is several notes ringing together. The simplest kind, a triad, has three: the root, the third and the fifth. E minor is E, G and B.",
                     .chords([.em])),
                card("Two fingers, two chords",
                     "Move the same two fingers over one string, add one more, and E minor becomes A minor. Switching between them is your first chord change.",
                     .chords([.em, .am])),
            ],
            challenge: "Minor mood swing",
            steps: strum(.em, .am, .em)),

        Level(
            title: "Bright Major Chords", symbol: "sun.max.fill",
            skill: "Major chords sound bright. A, D and E are the I, IV and V chords of the key of A.",
            cards: [
                card("Raise the third",
                     "A major chord has a third one fret higher than a minor chord, and that single fret changes the mood from sad to sunny. Meet A, D and E.",
                     .chords([.a, .d, .e])),
            ],
            challenge: "Three bright chords",
            steps: strum(.a, .d, .e, .a)),

        Level(
            title: "G, C and D", symbol: "flame.fill",
            skill: "G, C and D are the I, IV and V of G major: three chords that carry thousands of folk songs.",
            cards: [
                card("Number the scale",
                     "Build a chord on the 1st, 4th and 5th notes of a major scale and you get the I, IV and V chords. In G those are G, C and D. I is home, IV steps away, V pulls you back.",
                     .chords([.g, .c, .d])),
            ],
            challenge: "Campfire classic",
            steps: strum(.g, .c, .d, .g)),

        Level(
            title: "Three-Four Time", symbol: "birthday.cake.fill",
            skill: "Three-four time counts 1-2-3, and a pickup is a note or two before the first full bar.",
            cards: [
                card("Count to three",
                     "Not every song counts to four. Happy Birthday counts 1-2-3, and its first two notes are a pickup that sneaks in before beat one. The tune dates from 1893.",
                     .notes(spots("G3 A3 B3 C4 D4"))),
            ],
            challenge: "Happy Birthday",
            steps: pick("G3 G3 A3 G3 C4 B3 G3 G3 A3 G3 D4 C4")),

        Level(
            title: "The Major Scale", symbol: "stairs",
            skill: "Every major scale follows whole, whole, half, whole, whole, whole, half.",
            cards: [
                card("A recipe for do-re-mi",
                     "A whole step is two frets, a half step is one. Follow W W H W W W H from C and you get C D E F G A B C, with no sharps at all.",
                     .notes(spots("C3 D3 E3 F3 G3 A3 B3 C4"))),
                card("The first five notes",
                     "The New Orleans standard When the Saints Go Marching In uses only the first five notes of the scale.",
                     .notes(spots("C4 D4 E4 F4 G4"))),
            ],
            challenge: "When the Saints Go Marching In",
            steps: pick("C4 E4 F4 G4 C4 E4 F4 G4 C4 E4 F4 G4 E4 C4 E4 D4")),

        Level(
            title: "Boss Stage: Campfire Song", symbol: "crown.fill",
            skill: "A song is a melody on top and chords underneath.",
            cards: [
                card("Tune, then chords",
                     "The traditional Spanish song La Cucaracha hops up a C chord, then steps down to land on G. Play the tune, then finish with the two chords it is built on.",
                     .notes(spots("G3 A3 B3 C4 E4"))),
            ],
            challenge: "La Cucaracha",
            steps: pick("G3 G3 G3 C4 E4 G3 G3 G3 C4 E4 C4 C4 B3 B3 A3 A3 G3") + strum(.g, .c)),

    ]

    static let acousticIntermediate: [Level] = [
        // MARK: Intermediate · The Coffeehouse
        Level(
            title: "The Minor Family", symbol: "moon.fill",
            skill: "Am, Dm and Em are the i, iv and v chords of A minor.",
            cards: [
                card("A sadder set of three",
                     "Minor keys have their own three main chords. In A minor they are A minor, D minor and E minor. D minor is the new shape: a small triangle on the thin strings.",
                     .chords([.am, .dm, .em])),
            ],
            challenge: "Minor mood",
            steps: strum(.am, .dm, .em, .am)),

        Level(
            title: "The F Chord", symbol: "bell.fill",
            skill: "The F chord unlocks the eight-chord loop from Pachelbel's Canon.",
            cards: [
                card("One finger, two strings",
                     "F is the first chord where one finger holds down two strings at once. Lay your first finger flat across the two thin strings at the 1st fret.",
                     .chords([.f])),
                card("Pachelbel's Canon",
                     "Written around 1680, the Canon repeats one chord loop from start to finish. In the key of C it goes like this.",
                     .bars([("I", .c), ("V", .g), ("vi", .am), ("iii", .em),
                            ("IV", .f), ("I", .c), ("IV", .f), ("V", .g)])),
            ],
            challenge: "Pachelbel's Canon",
            steps: strum(.c, .g, .am, .em, .f, .c, .f, .g)),

        Level(
            title: "Seventh Chords", symbol: "7.circle.fill",
            skill: "A seventh chord adds one restless note that pulls you back to the home chord.",
            cards: [
                card("The chord that wants to leave",
                     "Add a flat seventh to a major chord and it sounds unfinished, as if asking a question. D7 leans hard toward G; G7 leans toward C.",
                     .chords([.d7, .g7])),
            ],
            challenge: "Question and answer",
            steps: strum(.g, .c, .d7, .g)),

        Level(
            title: "A Minor-Key Song", symbol: "sunrise.fill",
            skill: "Minor-key songs borrow bright major chords for contrast.",
            cards: [
                card("House of the Rising Sun",
                     "This traditional folk song is in A minor, but most of its chords are major. The E major at the end is the surprise that drags you back to A minor.",
                     .bars([("i", .am), ("III", .c), ("IV", .d), ("VI", .f),
                            ("i", .am), ("III", .c), ("V", .e), ("V", .e)])),
            ],
            challenge: "House of the Rising Sun",
            steps: strum(.am, .c, .d, .f, .am, .c, .e)),

        Level(
            title: "Fingerpicking", symbol: "hand.point.up.left.fill",
            skill: "Fingerpicking: the thumb plays the bass strings and the fingers play the top three.",
            cards: [
                card("Roll the chord",
                     "Hold an A minor chord and play its strings one at a time, low to high and back. Thumb takes the bass, then index, middle and ring take one string each.",
                     .notes(spots("A2 E3 A3 C4 E4"))),
            ],
            challenge: "Rolling arpeggios",
            steps: pick("A2 E3 A3 C4 E4 C4 A3 E3 E2 B2 E3 G#3 B3 E4 A2")),

        Level(
            title: "Major Pentatonic", symbol: "bird.fill",
            skill: "The major pentatonic scale has five notes that never clash.",
            cards: [
                card("Five friendly notes",
                     "Drop the 4th and 7th notes from a major scale and five remain: in G they are G, A, B, D and E. The hymn tune of Amazing Grace uses nothing else.",
                     .notes(spots("D3 E3 G3 A3 B3 D4"))),
            ],
            challenge: "Amazing Grace",
            steps: pick("D3 G3 B3 G3 B3 A3 G3 E3 D3 D3 G3 B3 G3 B3 A3 D4")),

        Level(
            title: "Boom-Chick", symbol: "metronome.fill",
            skill: "Boom-chick: a bass note, then the chord, with the bass alternating between two notes.",
            cards: [
                card("Bass, strum, other bass, strum",
                     "Country and folk players split a chord in two. Thumb hits a bass note (boom), then the hand strums the rest (chick). The bass swaps between two notes of the chord.",
                     .chords([.c, .g])),
            ],
            challenge: "Boom-chick",
            steps: pick("C3") + strum(.c) + pick("E3") + strum(.c) + pick("G2") + strum(.g) + pick("D3") + strum(.g)),

        Level(
            title: "Suspended Chords", symbol: "hourglass",
            skill: "A suspended chord swaps the third for a neighbour note, then resolves back.",
            cards: [
                card("Hold your breath",
                     "Lift or add one finger on a D chord and the third disappears. Sus4 hangs above it, sus2 below. Neither is major or minor until you go back to D.",
                     .chords([.d, .dsus4, .dsus2])),
            ],
            challenge: "Suspense",
            steps: strum(.d, .dsus4, .d, .dsus2, .d)),

        Level(
            title: "Playing in G", symbol: "music.note",
            skill: "In the key of G major every F is played as F sharp.",
            cards: [
                card("One sharp",
                     "Follow the major scale recipe from G and the seventh note comes out as F♯. The Scottish song Auld Lang Syne sits in this key and touches that F♯ early on.",
                     .notes(spots("G3 A3 B3 C4 D4 E4 F#4 G4"))),
            ],
            challenge: "Auld Lang Syne",
            steps: pick("D3 G3 F#3 G3 B3 A3 G3 A3 B3 G3 G3 B3 D4 E4")),

        Level(
            title: "Boss Stage: Open Mic", symbol: "crown.fill",
            skill: "Harmonic minor raises one note (G to G sharp) to give a minor melody its pull.",
            cards: [
                card("Greensleeves",
                     "This English tune is over 400 years old. It is in A minor, but near the end the G becomes G♯, one fret from A, and that small change tugs the melody home.",
                     .notes(spots("E3 G#3 A3 B3 C4 D4 E4 F4"))),
            ],
            challenge: "Greensleeves",
            steps: pick("A3 C4 D4 E4 F4 E4 D4 B3 G3 A3 B3 C4 A3 A3 G#3 A3 B3 G#3 E3") + strum(.am)),

    ]

    static let acousticHard: [Level] = [
        // MARK: Hard · The Concert Hall
        Level(
            title: "Your First Barre Chord", symbol: "rectangle.portrait.fill",
            skill: "B minor is a barre chord, and it completes the I-V-vi-IV progression behind countless hits.",
            cards: [
                card("One finger, five strings",
                     "For B minor your first finger presses five strings at the 2nd fret while the others build an A minor shape in front of it. It takes strength, so squeeze close to the fret.",
                     .chords([.bm])),
                card("The four-chord loop",
                     "Chords I, V, vi and IV in that order sit under more hit songs than any other progression. In D they are D, A, B minor and G.",
                     .bars([("I", .d), ("V", .a), ("vi", .bm), ("IV", .g)])),
            ],
            challenge: "Four magic chords",
            steps: strum(.d, .a, .bm, .g)),

        Level(
            title: "The Full F Barre", symbol: "lock.open.fill",
            skill: "The six-string F barre chord, and the I-vi-IV-V progression of 1950s ballads.",
            cards: [
                card("All six strings",
                     "Bar the whole 1st fret and build an E shape in front of it. This full F is the chord every guitarist struggles with, and the one that opens up the whole neck.",
                     .chords([.fBarre])),
                card("The doo-wop changes",
                     "I, vi, IV, V: the slow-dance progression of the 1950s. In C it is C, A minor, F and G.",
                     .bars([("I", .c), ("vi", .am), ("IV", .fBarre), ("V", .g)])),
            ],
            challenge: "Doo-wop changes",
            steps: strum(.c, .am, .fBarre, .g)),

        Level(
            title: "A Classical Melody", symbol: "building.columns.fill",
            skill: "Classical guitar pieces carry one melody smoothly across several strings.",
            cards: [
                card("Minuet in G",
                     "This dance by Christian Petzold, long credited to Bach, runs up and down the G major scale. Watch for the string changes and keep the notes connected.",
                     .notes(spots("G3 A3 B3 C4 D4 E4 F#4 G4"))),
            ],
            challenge: "Minuet in G",
            steps: pick("D4 G3 A3 B3 C4 D4 G3 G3 E4 C4 D4 E4 F#4 G4 G3 G3")),

        Level(
            title: "Neighbour Notes", symbol: "pianokeys",
            skill: "A neighbour note sits one fret away from a main note and decorates it.",
            cards: [
                card("Für Elise",
                     "Beethoven's piano piece from 1810 opens by rocking between E and D♯, the note one fret below. Then it falls through the notes of an A minor chord.",
                     .notes(spots("E4 D#4 B3 D4 C4 A3"))),
            ],
            challenge: "Für Elise",
            steps: pick("E4 D#4 E4 D#4 E4 B3 D4 C4 A3 C3 E3 A3 B3 E3 G#3 B3 C4")),

        Level(
            title: "Shifting Position", symbol: "arrow.left.arrow.right",
            skill: "Shifting position: moving your whole hand along one string to reach higher notes.",
            cards: [
                card("Up the neck on one string",
                     "Spanish Romance, an anonymous 19th-century piece, plays its whole melody on the thin E string. Your hand slides from the 7th fret down to the open string and back.",
                     .notes(spots("E4 F#4 G4 A4 B4", frets: 7))),
            ],
            challenge: "Spanish Romance",
            steps: pick("B4 B4 B4 B4 A4 G4 G4 F#4 E4 E4 G4 B4", frets: 7),
            fretCount: 7),

        Level(
            title: "Jazz Colours", symbol: "cup.and.saucer.fill",
            skill: "Seventh chords built on a scale, and the ii-V-I that drives jazz.",
            cards: [
                card("Four-note chords",
                     "Stack one more note on each chord and the sound turns smooth and smoky. D minor 7 to G7 to C major 7 is the ii-V-I, the most common move in jazz.",
                     .chords([.cmaj7, .am7, .dm7, .g7])),
            ],
            challenge: "Coffeehouse jazz",
            steps: strum(.cmaj7, .am7, .dm7, .g7, .cmaj7)),

        Level(
            title: "Scales of the World", symbol: "globe",
            skill: "Different cultures divide the octave differently. Japan's In scale uses five notes with two half steps.",
            cards: [
                card("Sakura Sakura",
                     "This traditional Japanese melody about cherry blossoms uses a five-note scale with tight half steps, which gives it a sound unlike the Western pentatonic.",
                     .notes(spots("E3 F3 A3 B3 C4 E4"))),
            ],
            challenge: "Sakura Sakura",
            steps: pick("A3 A3 B3 A3 A3 B3 A3 B3 C4 B3 A3 B3 A3 F3")),

        Level(
            title: "The Andalusian Cadence", symbol: "theatermasks.fill",
            skill: "A minor, G, F, E: four chords stepping down, the sound of flamenco.",
            cards: [
                card("Four steps down",
                     "Spanish flamenco leans on one descending progression. Each chord is one step lower than the last, and the final E major refuses to settle.",
                     .bars([("i", .am), ("VII", .g), ("VI", .f), ("V", .e)])),
            ],
            challenge: "Flamenco steps",
            steps: strum(.am, .g, .f, .e) + pick("E4 F4 E4 D4 C4 B3 A3") + strum(.am)),

        Level(
            title: "Chord Melody", symbol: "heart.fill",
            skill: "Chord melody: placing a chord under the tune at each point where the harmony changes.",
            cards: [
                card("Aura Lee",
                     "In this American ballad from 1861 the harmony changes every few notes. Strum the chord, play the notes that belong to it, then move to the next chord.",
                     .chords([.c, .d7, .g7])),
            ],
            challenge: "Aura Lee",
            steps: strum(.c) + pick("G3 C4 B3 C4") + strum(.d7) + pick("D4 A3 D4")
                + strum(.g7) + pick("C4 B3 A3 B3") + strum(.c)),

        Level(
            title: "Boss Stage: Concert Hall", symbol: "trophy.fill",
            skill: "Arranging: the chords set the scene, then the melody tells the story.",
            cards: [
                card("Canon in D",
                     "Back to Pachelbel, in its original key. Play a short version of the chord loop, then the melody that walks down the D major scale, and finish on D.",
                     .notes(spots("F#4 E4 D4 C#4 B3 A3"))),
            ],
            challenge: "Canon in D",
            steps: strum(.d, .a, .bm, .g) + pick("F#4 E4 D4 C#4 B3 A3 B3 C#4") + strum(.d)),
    ]
}
