import Foundation

// More of the acoustic course's easy, intermediate and hard stages.
// Every tune used here is traditional or in the public domain.
extension Level {
    static let acoustic = course(
        .acoustic,
        easy: acousticEasy + acousticEasyMore,
        intermediate: woven(acousticIntermediate + acousticIntermediateMore, Array(acousticGrooves[0..<10])),
        hard: woven(acousticHard + acousticHardMore, Array(acousticGrooves[10..<20])),
        encore: acousticFinale)

    // MARK: Easy · The Campfire (continued)
    static let acousticEasyMore: [Level] = [
        tune("Three Notes", "fork.knife",
             "Three notes, B, A and G, are enough for a tune.",
             "Hot Cross Buns",
             "An English street cry from the 1700s. Open B, then A and G on the next string down.",
             "B3 A3 G3 B3 A3 G3 G3 G3 G3 G3 A3 A3 A3 A3 B3 A3 G3"),

        tune("Climbing Five Notes", "sailboat.fill",
             "A melody that climbs the first five notes of the C major scale.",
             "Row, Row, Row Your Boat",
             "The tune rows gently up from C to G, one step at a time.",
             "C4 C4 C4 D4 E4 E4 D4 E4 F4 G4"),

        tune("A French Lullaby", "moon.stars.fill",
             "Small steps on the B and high E strings.",
             "Au clair de la lune",
             "This French song from the 1700s uses only three notes for its whole first line.",
             "C4 C4 C4 D4 E4 D4 C4 E4 D4 D4 C4"),

        changes("E and A", "arrow.left.arrow.right",
                "Changing between E and A: move all your fingers together.",
                "Both chords sit at the 1st and 2nd frets. Lift, shift and land as one shape rather than finger by finger.",
                [("E", .e), ("A", .a), ("E", .e), ("A", .a)]),

        changes("The Key of D", "d.circle.fill",
                "D, G and A are the I, IV and V chords of D major.",
                "The same three-chord idea you learned in G, moved to D. Thousands of folk and country songs need nothing more.",
                [("I", .d), ("IV", .g), ("V", .a), ("I", .d)]),

        changes("Steady Strumming", "metronome.fill",
                "Strumming a chord twice keeps the rhythm going between changes.",
                "You rarely strum a chord just once. Play each chord twice, evenly, and change without stopping.",
                [("G", .g), ("G", .g), ("C", .c), ("C", .c), ("D", .d), ("D", .d), ("G", .g), ("G", .g)]),

        tune("A Banjo Tune", "music.note",
             "A folk melody that uses only five notes: G, A, B, D and E.",
             "Oh! Susanna",
             "Stephen Foster's song from 1848 skips two notes of the scale entirely. You will meet this five-note scale again later.",
             "G3 A3 B3 D4 D4 E4 D4 B3 G3 A3 B3 B3 A3 G3 A3"),

        tune("One String at a Time", "hand.point.up.left.fill",
             "An arpeggio plays the notes of a chord one by one.",
             "E minor arpeggio",
             "Hold E minor with two fingers and play all six strings from thick to thin, then come back down.",
             "E2 B2 E3 G3 B3 E4 B3 G3 E3 B2 E2"),

        Level(title: "Bass Walk-Ups", symbol: "figure.walk",
              skill: "A bass walk-up leads from one chord to the next with single notes.",
              cards: [card("Walk to the next chord",
                           "Instead of jumping from G to C, walk there: G, A, B, then land on the C chord. Then walk back down through B and A to the G chord.",
                           .chords([.g, .c]))],
              challenge: "Walk up, walk down",
              steps: pick("G2 A2 B2") + strum(.c) + pick("B2 A2") + strum(.g)),

        changes("Relative Chords", "link",
                "Every major chord has a relative minor that shares two of its three notes.",
                "G and E minor share G and B. C and A minor share C and E. That is why these pairs flow into each other so easily.",
                [("G", .g), ("Em", .em), ("C", .c), ("Am", .am)]),

        changes("The Pull of E", "e.circle.fill",
                "In A minor, the E major chord builds tension that A minor releases.",
                "Play A minor, then E major, and stop. It feels unfinished. Go back to A minor and it settles.",
                [("i", .am), ("V", .e), ("i", .am), ("V", .e)]),

        tune("Skips and Steps", "leaf.fill",
             "Hearing the difference between a skip and a step.",
             "Lightly Row",
             "This German folk tune skips down a third, then again, and walks back up by step.",
             "G4 E4 E4 F4 D4 D4 C4 D4 E4 F4 G4 G4 G4"),

        run("G Major Scale", "g.circle.fill",
            "G major: G A B C D E F♯ G.",
            "Whole, whole, half, whole, whole, whole, half, starting from the 3rd fret of the thick string. The seventh note needs a sharp.",
            root: "G2", Pattern.major),

        tune("Phrases", "bird.fill",
             "A melody is built in phrases, like sentences.",
             "Go Tell Aunt Rhody",
             "Two short phrases: the first one asks, the second one answers and comes to rest on C.",
             "E4 E4 D4 C4 C4 D4 D4 F4 E4 D4 C4"),

        Level(title: "Boss Stage: Sing-Along", symbol: "crown.fill",
              skill: "Playing a tune, then the chords you would strum while singing it.",
              cards: [card("Jingle Bells",
                           "Play the chorus melody, then finish with the three chords that sit underneath it: C, G and back to C.",
                           .notes(spots("C4 D4 E4 G4")))],
              challenge: "Jingle Bells",
              steps: pick("E4 E4 E4 E4 E4 E4 E4 G4 C4 D4 E4") + strum(.c, .g, .c)),
    ]

    // MARK: Intermediate · The Coffeehouse (continued)
    static let acousticIntermediateMore: [Level] = [
        run("D Major Scale", "d.circle.fill",
            "D major has two sharps: F♯ and C♯.",
            "Start the major scale recipe on the open D string. Two notes need sharps to keep the pattern.",
            root: "D3", Pattern.major),

        run("A Major Scale", "a.circle.fill",
            "A major has three sharps: C♯, F♯ and G♯.",
            "From the open A string. Each new key adds one more sharp than the last.",
            root: "A2", Pattern.major),

        run("E Major Scale", "e.circle.fill",
            "E major has four sharps: F♯, G♯, C♯ and D♯.",
            "The guitar's home key. On the three thick strings it is simply open, 2nd fret, 4th fret.",
            root: "E2", Pattern.major),

        run("F Major Scale", "f.circle.fill",
            "F major has one flat, B♭, shown here as A♯.",
            "The first key with a flat instead of a sharp. The fourth note is lowered by one fret to keep the recipe.",
            root: "F2", Pattern.major),

        run("A Minor Scale", "moon.fill",
            "A natural minor uses only natural notes: A B C D E F G A.",
            "The same notes as C major, starting from A. Whole, half, whole, whole, half, whole, whole.",
            root: "A2", Pattern.minor),

        run("E Minor Scale", "moon.stars.fill",
            "E minor has one sharp, F♯, the same as G major.",
            "E minor is the relative minor of G major. On guitar it starts on the lowest note you have.",
            root: "E2", Pattern.minor),

        run("D Minor Scale", "moon.circle.fill",
            "D minor has one flat, B♭, shown here as A♯.",
            "The relative minor of F major. Many people hear it as the saddest of all keys.",
            root: "D3", Pattern.minor),

        changes("One, Four, Five in C", "c.circle.fill",
                "C, F and G are the I, IV and V chords of C major.",
                "The three-chord trick again, now in C. It is the first place most players really need the F chord.",
                [("I", .c), ("IV", .f), ("V", .g), ("I", .c)]),

        changes("One, Four, Five in E", "e.square.fill",
                "E, A and B7 are the main chords of E major.",
                "B major is awkward in open position, so guitarists play B7 instead. Its restless sound pulls straight back to E.",
                [("I", .e), ("IV", .a), ("V7", .b7), ("I", .e)]),

        changes("The Four-Chord Song in G", "4.circle.fill",
                "I, V, vi, IV in G: G, D, E minor, C.",
                "Four chords in this order sit under an enormous number of pop songs. Once your hands know it, you can accompany most of them.",
                [("I", .g), ("V", .d), ("vi", .em), ("IV", .c)]),

        changes("The Four-Chord Song in C", "4.square.fill",
                "I, V, vi, IV in C: C, G, A minor, F.",
                "The same progression in a new key. The numbers stay the same; only the chord names change.",
                [("I", .c), ("V", .g), ("vi", .am), ("IV", .f)]),

        changes("Starting on the Minor", "arrow.uturn.backward",
                "The same four chords starting on vi sound wistful instead of bright.",
                "Begin on A minor and the very same chords tell a sadder story: A minor, F, C, G.",
                [("vi", .am), ("IV", .f), ("I", .c), ("V", .g)]),

        changes("Doo-Wop in G", "heart.fill",
                "I, vi, IV, V in G: G, E minor, C, D.",
                "The slow-dance progression of the 1950s. Each chord shares notes with the one before, so the changes feel smooth.",
                [("I", .g), ("vi", .em), ("IV", .c), ("V", .d)]),

        changes("Two, Five, One", "2.circle.fill",
                "The ii, V7 and I chords: the strongest way home in any key.",
                "D minor leans on G7, and G7 leans on C. Each chord's root is a fourth above the last, and the ear follows.",
                [("ii", .dm), ("V7", .g7), ("I", .c), ("I", .c)]),

        changes("12-Bar Blues in A", "music.quarternote.3",
                "The blues pattern with seventh chords: A7, D7 and E7.",
                "Blues players make every chord a seventh. The short form here keeps the order of the full twelve bars.",
                [("I7", .a7), ("IV7", .d7), ("I7", .a7), ("V7", .e7), ("IV7", .d7), ("I7", .a7)]),

        changes("12-Bar Blues in E", "guitars.fill",
                "The blues in E: E7, A7 and B7.",
                "E is the acoustic blues player's favourite key because the open low E string rumbles under everything.",
                [("I7", .e7), ("IV7", .a7), ("I7", .e7), ("V7", .b7), ("IV7", .a7), ("I7", .e7)]),

        tune("Arpeggios Through the Changes", "sparkles",
             "Playing each chord of a progression as an arpeggio.",
             "C, A minor, F, G",
             "Hold each chord and pick four of its notes from low to high. The harmony moves, but your picking hand repeats one pattern.",
             "C3 E3 G3 C4 A2 E3 A3 C4 F3 A3 C4 F4 G2 D3 G3 B3"),

        tune("Alternating Thumb", "hand.thumbsup.fill",
             "The thumb alternates between two bass notes while a finger fills in above.",
             "Thumb and finger",
             "Thumb, finger, thumb, finger. The thumb swaps between two bass notes of the chord and never stops.",
             "C3 G3 E3 G3 C3 G3 E3 G3 G2 G3 D3 G3 G2 G3 D3 G3"),

        tune("A Scale Coming Down", "gift.fill",
             "A whole major scale, played straight down, makes a famous melody.",
             "Joy to the World",
             "The first line of this carol from 1719 is simply the D major scale from top to bottom, with a rhythm.",
             "D4 C#4 B3 A3 G3 F#3 E3 D3", beats: [1, 0.5, 0.5, 1.5, 0.5, 1, 1, 2]),

        tune("Dotted Rhythms", "tree.fill",
             "A dotted note lasts half as long again, and a short note follows to make up the beat.",
             "Deck the Halls",
             "This Welsh melody opens with a long note and a short one. Count 1-and-a-half, then catch up.",
             "G4 F4 E4 D4 C4 D4 E4 C4 D4 E4 F4 D4 E4 D4 C4 B3 C4",
             beats: [1.5, 0.5, 1, 1, 1, 1, 1, 1, 0.5, 0.5, 0.5, 0.5, 1.5, 0.5, 1, 1, 2]),

        tune("A Slow Waltz", "snowflake",
             "Long held notes need as much counting as fast ones.",
             "Silent Night",
             "Franz Gruber wrote this carol for guitar in 1818. Let the long notes ring for their full three beats.",
             "D4 E4 D4 B3 D4 E4 D4 B3 A4 A4 F#4 G4 G4 D4",
             beats: [1.5, 0.5, 1, 3, 1.5, 0.5, 1, 3, 2, 1, 3, 2, 1, 3]),

        tune("Rising Through a Chord", "sunrise.fill",
             "A melody can outline a chord by climbing its notes.",
             "Morning Has Broken",
             "This Gaelic melody starts by walking straight up a G major chord: G, B, D, then the G above.",
             "G3 B3 D4 G4 A4 F#4 E4 D4 E4 D4", beats: [1, 1, 1, 3, 3, 1, 1, 1, 3, 3]),

        tune("A Sea Shanty", "water.waves",
             "The Dorian mode: a minor sound with one brighter note.",
             "Drunken Sailor",
             "Sailors sang this to keep time while hauling ropes. The whole tune sits on two chords a step apart.",
             "A3 A3 A3 A3 A3 A3 A3 D3 F3 A3 G3 G3 G3 G3 G3 G3 G3 C3 E3 G3",
             beats: [1, 0.5, 0.5, 1, 0.5, 0.5, 1, 1, 1, 1, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 1, 1, 1]),

        Level(title: "Melody with Chords", symbol: "person.2.fill",
              skill: "Marking the chord changes of a tune you can already play.",
              cards: [card("Ode to Joy, harmonised",
                           "Strum C, play the melody, and strum G where the harmony changes near the end. Then finish on C.",
                           .chords([.c, .g]))],
              challenge: "Ode to Joy with chords",
              steps: strum(.c) + pick("E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4") + strum(.g) + pick("E4 D4 D4") + strum(.c)),

        run("C Major in Thirds", "3.square.fill",
            "Playing a scale in thirds: skip a note, step back, skip again.",
            "Notes 1 and 3, then 2 and 4, then 3 and 5. A plain scale turns into something that sounds like a melody.",
            root: "C3", Pattern.major, shape: .thirds),

        Level(title: "Relative Minor", symbol: "arrow.triangle.branch",
              skill: "A major scale and its relative minor share every note.",
              cards: [card("Same notes, different home",
                           "C major and A minor use the same seven notes. Begin on C and it is bright; begin on A and it is dark.",
                           .notes(spots("A2 B2 C3 D3 E3 F3 G3 A3 B3 C4")))],
              challenge: "C major, then A minor",
              steps: pick("C3 D3 E3 F3 G3 A3 B3 C4 A2 B2 C3 D3 E3 F3 G3 A3")),

        tune("Triads as Arpeggios", "triangle.fill",
             "A triad is three notes: root, third and fifth.",
             "G major, then E minor",
             "Climb G, B, D and come back, then do the same with E, G, B. Two of the three notes are the same.",
             "G2 B2 D3 G3 D3 B2 E2 G2 B2 E3 B2 G2"),

        changes("Colour Chords", "paintpalette.fill",
                "Add9 and sus4 chords add colour without changing the chord's job.",
                "Keep two fingers planted on the top strings and move the others. G, Cadd9, D and Dsus4 flow into each other with almost no effort.",
                [("G", .g), ("Cadd9", .cadd9), ("D", .d), ("Dsus4", .dsus4)]),

        changes("A Walking Bass Line", "figure.walk",
                "A slash chord puts a different note in the bass: D/F♯ is D with F♯ at the bottom.",
                "G, then D with F♯ in the bass, then E minor. The bass walks down G, F♯, E while the chords change above it.",
                [("G", .g), ("D/F♯", .dOverFSharp), ("Em", .em), ("C", .c)]),

        changes("Minor Sevenths", "7.circle.fill",
                "A minor seventh chord is a minor chord with a flat seventh on top: softer and more open.",
                "E minor 7 needs only one finger. A minor 7 and D minor 7 each lift one finger from a chord you know.",
                [("Em7", .em7), ("Am7", .am7), ("Dm7", .dm7), ("G7", .g7)]),
    ]

    // MARK: Hard · The Concert Hall (continued)
    static let acousticHardMore: [Level] = [
        changes("Barre Chords Up the Neck", "arrow.up.right",
                "One barre shape played at three frets gives three different major chords.",
                "The full F shape at the 1st fret is F. Slide it to the 3rd fret for G and the 5th for A. No new fingering to learn.",
                [("F", .fBarre), ("G", .gBarre), ("A", .aBarre), ("G", .gBarre)], frets: 7),

        changes("The A-Shape Barre", "rectangle.split.2x1.fill",
                "Minor barre chords with the root on the A string.",
                "The B minor shape is movable too. Two frets higher it becomes C♯ minor. Then relax back to open A.",
                [("Bm", .bm), ("C♯m", .cSharpMinor), ("Bm", .bm), ("A", .a)], frets: 6),

        changes("Canon in D, as Written", "bell.fill",
                "Pachelbel's full eight-chord loop in its original key.",
                "D, A, B minor, F♯ minor, G, D, G, A. Two of the eight are barre chords, which is why you learned the loop in C first.",
                [("I", .d), ("V", .a), ("vi", .bm), ("iii", .fSharpMinor),
                 ("IV", .g), ("I", .d), ("IV", .g), ("V", .a)]),

        run("A Harmonic Minor", "wand.and.stars",
            "Harmonic minor raises the seventh note of the minor scale.",
            "A minor with G♯ in place of G. The wide gap between F and G♯ is the sound of Spanish and classical guitar.",
            root: "A2", Pattern.harmonicMinor),

        run("A Melodic Minor", "waveform.path",
            "Melodic minor raises both the sixth and seventh notes.",
            "A minor with F♯ and G♯. Classical composers used it to smooth out the awkward gap in the harmonic minor.",
            root: "A2", Pattern.melodicMinor),

        run("Two-Octave G Major", "square.stack.3d.up.fill",
            "A full two-octave major scale in one hand position.",
            "With your hand at the 2nd fret, four fingers cover four frets and the whole scale lies under them.",
            root: "G2", Pattern.major, octaves: 2, from: 2, frets: 4),

        run("D Dorian", "d.square.fill",
            "Dorian is a minor scale with a brighter sixth note.",
            "Play the natural notes from D to D. Celtic and English folk tunes are full of this sound.",
            root: "D3", Pattern.dorian),

        run("E Phrygian", "e.circle.fill",
            "Phrygian is a minor scale with a flat second.",
            "Play the natural notes from E to E. The F right above the open E is the heart of flamenco.",
            root: "E2", Pattern.phrygian),

        tune("Broken Chords", "moon.fill",
             "Repeating three-note arpeggios while the harmony shifts slowly underneath.",
             "Moonlight Sonata",
             "Beethoven's sonata from 1801 is almost nothing but rolling triplets. Only one note changes at a time.",
             "G#3 C#4 E4 G#3 C#4 E4 G#3 C#4 E4 G#3 C#4 E4 A3 C#4 E4 A3 C#4 E4 A3 D4 F#4 A3 D4 F#4"),

        tune("Seventh-Chord Arpeggios", "7.square.fill",
             "Major seventh and minor seventh chords, one note at a time.",
             "C major 7, then A minor 7",
             "C, E, G and B make a major seventh chord. A, C, E and G make a minor seventh. Three of the four notes are shared.",
             "C3 E3 G3 B3 G3 E3 A2 C3 E3 G3 E3 C3"),

        tune("A Baroque Dance", "building.columns.fill",
             "A melody in quick pairs of notes that each lead to a longer one.",
             "Bourrée in E Minor",
             "Bach wrote this for the lute around 1710, and it has been a guitarist's rite of passage ever since.",
             "E4 F#4 G4 F#4 E4 D#4 E4 F#4 B3 C#4 D#4 E4 D4 C4 B3",
             beats: [0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 2]),

        tune("A Wide Melody", "wind",
             "Shaping a melody that climbs slowly and falls back.",
             "Londonderry Air",
             "This Irish air rises step by step, leaps to its highest note, and drifts down again.",
             "B3 C4 D4 E4 D4 E4 A4 G4 E4 D4 C4 A3",
             beats: [0.5, 0.5, 0.5, 1.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 2]),

        tune("Flowing Triplets", "drop.fill",
             "A long line of even notes that never stops moving.",
             "Jesu, Joy of Man's Desiring",
             "Bach's chorale from 1723 winds around the notes of the scale in an unbroken stream.",
             "G3 A3 B3 D4 C4 C4 E4 D4 D4 G4 F#4 G4 D4 B3 G3 A3 B3 C4"),

        changes("Jazz Two-Five-One in G", "cup.and.saucer.fill",
                "The ii7, V7 and Imaj7 chords in G: A minor 7, D7, G major 7.",
                "The same journey home as before, now in G and dressed in seventh chords.",
                [("ii7", .am7), ("V7", .d7), ("Imaj7", .gmaj7), ("Imaj7", .gmaj7)]),

        changes("Secondary Dominants", "arrow.turn.up.right",
                "A secondary dominant is a seventh chord borrowed to point at a chord other than home.",
                "A7 does not belong in the key of C, but it pulls so strongly to D minor that it sounds inevitable.",
                [("I", .c), ("VI7", .a7), ("ii", .dm), ("V7", .g7)]),

        changes("Around the Circle", "arrow.triangle.2.circlepath",
                "Chords whose roots fall by fifths: the circle progression.",
                "A minor, D minor, G7, C, F: each root is a fourth above the last. Then E major swings you back to A minor.",
                [("vi", .am), ("ii", .dm), ("V7", .g7), ("I", .c),
                 ("IV", .f), ("ii", .dm), ("V/vi", .e), ("vi", .am)]),

        Level(title: "Chord Melody in G", symbol: "bird.fill",
              skill: "Putting chords under a melody at the points where the harmony changes.",
              cards: [card("Amazing Grace, harmonised",
                           "Strum G and play the opening notes, change to C under 'sweet', then return to G for 'sound'.",
                           .chords([.g, .c]))],
              challenge: "Amazing Grace with chords",
              steps: strum(.g) + pick("D3 G3 B3 G3 B3") + strum(.c) + pick("A3 G3 E3") + strum(.g) + pick("D3")),

        tune("Travis Picking", "hand.raised.fingers.spread.fill",
             "Travis picking: a steady thumb on the bass strings with melody notes between.",
             "Travis study",
             "Named after Merle Travis. The thumb plays every beat on the low strings; the fingers answer on the high ones.",
             "C3 E4 G3 C4 E3 E4 G3 C4 G2 D4 G3 B3 D3 D4 G3 B3"),

        run("G Major in Thirds", "3.circle.fill",
            "A scale in thirds, in the key of G.",
            "The same skipping pattern you played in C, now across the bass strings.",
            root: "G2", Pattern.major, shape: .thirds),

        run("Sequences in Fours", "4.square.fill",
            "A sequence in fours: four notes up, step back, four more.",
            "Classical studies are full of this pattern. It trains your fingers to start a run from any note of the scale.",
            root: "C3", Pattern.major, shape: .fours),

        Level(title: "A Spanish Run", symbol: "theatermasks.fill",
              skill: "A flamenco-style run between two E major chords.",
              cards: [card("Phrygian with a major third",
                           "Strum E major, then run up and down a scale that has F natural and G♯ in it. That mixture is the sound of Spanish guitar.",
                           .notes(spots("E3 F3 G#3 A3 B3 C4")))],
              challenge: "Spanish run",
              steps: strum(.e) + pick("E3 F3 G#3 A3 B3 C4 B3 A3 G#3 F3 E3") + strum(.e)),

        run("Speed Builder: A Minor", "hare.fill",
            "A two-octave minor scale at a quick, even tempo.",
            "Nothing new to learn. The only question is whether every note still lands on the click when the click speeds up.",
            root: "A2", Pattern.minor, octaves: 2, bpm: 108),

        tune("Eighth Notes", "metronome.fill",
             "Eighth notes split each beat in two: count 1-and-2-and.",
             "Eighth-note study",
             "Some notes last a full beat and some only half. Keep counting the 'and' between the clicks.",
             "E3 G3 B3 G3 E3 G3 B3 E4 B3 G3 E3",
             beats: [1, 0.5, 0.5, 1, 1, 0.5, 0.5, 1, 0.5, 0.5, 2]),

        Level(title: "A Complete Melody", symbol: "music.note.list",
              skill: "Holding a full-length melody together from first note to last chord.",
              cards: [card("Ode to Joy, complete",
                           "Both lines of the theme. They start the same way, but the first ends in the air and the second comes home to C.",
                           .notes(spots("C4 D4 E4 F4 G4")))],
              challenge: "Ode to Joy, complete",
              steps: pick("E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 E4 D4 D4 E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 D4 C4 C4")
                  + strum(.c)),

        Level(title: "Master Stage: The Recital", symbol: "star.circle.fill",
              skill: "A full recital piece at tempo: barre chords, melody, arpeggios and a flowing Bach line.",
              cards: [card("The recital",
                           "Pachelbel's chords with both barre shapes, his melody, a D major arpeggio, Bach's Jesu line, and a scale that walks you home to D. Nine out of ten steps must land on the beat.",
                           .notes(spots("D3 E3 F#3 G3 A3 B3 C#4 D4 E4 F#4 G4")))],
              challenge: "The Recital",
              steps: strum(.d, .a, .bm, .fSharpMinor) + pick("F#4 E4 D4 C#4 B3 A3 B3 C#4")
                  + strum(.g, .d) + pick("D3 F#3 A3 D4 A3 F#3")
                  + pick("G3 A3 B3 D4 C4 C4 E4 D4 D4 G4 F#4 G4")
                  + strum(.g, .a) + pick("D4 C#4 B3 A3 G3 F#3 E3 D3") + strum(.d),
              bpm: 100, passMark: 0.9),
    ]
}
