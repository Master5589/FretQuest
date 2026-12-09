import Foundation

// Stages 101-200 of the electric course: famous tunes, played loud.
// Every tune here is traditional or in the public domain.

/// A famous tune: its notes, written as note names, and how many beats each lasts (nil: one each).
struct Song {
    let title: String
    let symbol: String
    let name: String
    let skill: String
    let about: String
    let notes: String
    var beats: [Double]? = nil
}

/// The first usual hand position, five frets wide, that holds every note of a tune.
/// `avoiding` skips a position, and any other that would put every note in the same spot.
func handPosition(_ notes: String, avoiding home: Int? = nil) -> Int? {
    let pitches = notes.split(separator: " ").map { midi($0) }
    let place = { (start: Int) in pitches.map { spotIfAny($0, from: start, frets: 5) } }
    return [0, 5, 7, 3, 9, 12].first { start in
        start != home && !place(start).contains(nil) && (home.map { place(start) != place($0) } ?? true)
    }
}

/// The same tune moved by some semitones, or nil if it would leave the guitar's range.
func transposed(_ notes: String, by shift: Int) -> String? {
    let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    let moved = notes.split(separator: " ").map { midi($0) + shift }
    guard moved.allSatisfy({ (40...81).contains($0) }) else { return nil }
    return moved.map { "\(names[$0 % 12])\($0 / 12 - 1)" }.joined(separator: " ")
}

/// Two stages for a song: first where it sits most easily, then somewhere new on the neck.
func stages(_ song: Song) -> [Level] {
    let count = song.notes.split(separator: " ").count
    precondition(song.beats.map { $0.count == count } ?? true, "\(song.name): \(count) notes but \(song.beats!.count) beats")
    guard let home = handPosition(song.notes) else { fatalError("\(song.name) does not fit in one hand position") }
    let first = tune(song.title, song.symbol, song.skill, song.name, song.about, song.notes,
                     beats: song.beats, from: home, overdrive: true)

    // The same pitches in another position if they fit; otherwise an octave up or down.
    var notes = song.notes, how: String
    if let other = handPosition(song.notes, avoiding: home) {
        how = "the same notes from fret \(other) to fret \(other + 4). Each one is now on a different string or fret"
    } else if let up = transposed(song.notes, by: 12), handPosition(up) != nil {
        notes = up
        how = "every note an octave higher. Same tune, new place on the neck"
    } else if let down = transposed(song.notes, by: -12), handPosition(down) != nil {
        notes = down
        how = "every note an octave lower. Same tune, new place on the neck"
    } else {
        fatalError("\(song.name) has nowhere else to go")
    }
    let second = tune("\(song.title): New Position", song.symbol, "Moving a tune to a new place on the neck.",
                      "\(song.name), moved", "\(song.name) again, with \(how), so your hand learns a new shape.",
                      notes, beats: song.beats, from: handPosition(notes, avoiding: notes == song.notes ? home : nil)!,
                      overdrive: true)
    return [first, second]
}

/// A boss stage: several songs back to back.
func medley(_ title: String, _ about: String, _ songs: [Song]) -> Level {
    let notes = songs.map(\.notes).joined(separator: " ")
    let beats = songs.flatMap { $0.beats ?? Array(repeating: 1, count: $0.notes.split(separator: " ").count) }
    guard let start = handPosition(notes) else { fatalError("\(title) does not fit in one hand position") }
    return tune("Boss Stage: \(title)", "crown.fill", "Playing several tunes back to back without stopping.",
                title, about, notes, beats: beats, from: start, overdrive: true)
}

extension Level {
    /// Ten sets of four or five songs, each played in two positions, then a medley of three of them.
    static let electricSongs: [Level] = {
        func set(_ songs: [Song], _ boss: Level) -> [Level] { songs.flatMap(stages) + [boss] }
        var all: [Level] = []
        all += set([.bugle, .westminster, .clementine, .bonnie, .camptown],
                   medley("Campfire Medley", "Clementine, My Bonnie and Camptown Races, one after another with no break.",
                         [.clementine, .bonnie, .camptown]))
        all += set([.thisOldMan, .goodKing, .christmasTree, .weWish],
                   medley("Holiday Medley", "Good King Wenceslas, O Christmas Tree and We Wish You a Merry Christmas, back to back.",
                         [.goodKing, .christmasTree, .weWish]))
        all += set([.godRest, .oCome, .firstNoel, .hark, .scarborough],
                   medley("Carol Medley", "O Come, All Ye Faithful, The First Noel and Hark! The Herald Angels Sing, back to back.",
                         [.oCome, .firstNoel, .hark]))
        all += set([.surprise, .lullaby, .goingHome, .morningMood],
                   medley("Symphony Medley", "Haydn, Dvořák and Grieg in one go: the Surprise Symphony, Going Home and Morning Mood.",
                         [.surprise, .goingHome, .morningMood]))
        all += set([.swanLake, .gymnopedie, .zarathustra, .rachmaninoff, .bridal],
                   medley("Ballet and Opera", "Swan Lake, the Bridal Chorus and Gymnopédie No. 1, back to back.",
                         [.swanLake, .bridal, .gymnopedie]))
        all += set([.spring, .symphony40, .facile, .anthem],
                   medley("Vivaldi and Mozart", "Spring, then the openings of Mozart's Symphony No. 40 and his Sonata in C.",
                         [.spring, .symphony40, .facile]))
        all += set([.canCan, .blueDanube, .marseillaise, .bolero, .entertainer],
                   medley("Big Tunes", "The Can-Can, La Marseillaise and The Entertainer, back to back.",
                         [.canCan, .marseillaise, .entertainer]))
        all += set([.funeralMarch, .rondo, .mars, .valkyries],
                   medley("Thunder", "Chopin's Funeral March, the Ride of the Valkyries and Mars, all on the low strings.",
                         [.funeralMarch, .valkyries, .mars]))
        all += set([.bumblebee, .caprice, .littleFugue, .invention4, .invention8],
                   medley("Fast Fingers", "Paganini, then Bach twice: the Caprice, the Little Fugue and Invention No. 8.",
                         [.caprice, .littleFugue, .invention8]))
        all += set([.preludeC, .celloSuite, .granVals, .moonlight],
                   medley("The Grand Finale", "The Cello Suite, the Gran Vals and the Moonlight Sonata's storm, without stopping.",
                         [.celloSuite, .granVals, .moonlight]))
        return all
    }()
}

extension Song {
    // MARK: Calls, chimes and folk songs

    static let bugle = Song(
        title: "Bugle Calls", symbol: "megaphone.fill", name: "Charge and Taps",
        skill: "Bugle calls use only the notes of one chord: G, C and E.",
        about: "A bugle has no valves, so every call is built from the notes of a single chord. First the quick call to charge, then Taps, the slow call played at the end of the day.",
        notes: "G3 C4 E4 G4 E4 G4 G3 G3 C4 G3 C4 E4 G3 C4 E4 G3 C4 E4 C4 E4 G4 E4 C4 G3 G3 G3 C4",
        beats: [0.5, 0.5, 0.5, 1, 0.5, 2,
                1, 0.5, 2.5, 1, 0.5, 2.5, 1, 0.5, 1, 1, 0.5, 1, 1, 0.5, 2.5, 1, 0.5, 2.5, 1, 0.5, 3])

    static let westminster = Song(
        title: "Westminster Chimes", symbol: "bell.fill", name: "Westminster Quarters",
        skill: "Four notes, rearranged four ways.",
        about: "The chime clock towers ring every quarter hour. It was written in 1793 for a church in Cambridge, England, and later made famous by Big Ben in London.",
        notes: "E4 C4 D4 G3 G3 D4 E4 C4 E4 D4 C4 G3 G3 D4 E4 C4",
        beats: [1, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 2])

    static let clementine = Song(
        title: "Clementine", symbol: "mountain.2.fill", name: "Oh My Darling, Clementine",
        skill: "A melody that climbs the notes of a C major chord.",
        about: "An American folk song from the 1880s. Each line starts on C and climbs through E and G before stepping back down.",
        notes: "C4 C4 C4 G3 E4 E4 E4 C4 C4 E4 G4 G4 F4 E4 D4 D4 E4 F4 F4 E4 D4 E4 C4 C4 E4 D4 G3 B3 D4 C4")

    static let bonnie = Song(
        title: "My Bonnie", symbol: "water.waves", name: "My Bonnie Lies over the Ocean",
        skill: "Leaping up a sixth and stepping back down.",
        about: "A Scottish folk song. It opens with a leap from G up to E, then drifts back down like a wave.",
        notes: "G3 E4 D4 C4 D4 C4 A3 G3 E3 G3 E4 D4 C4 C4 B3 C4 D4")

    static let camptown = Song(
        title: "Camptown Races", symbol: "flag.checkered", name: "Camptown Races",
        skill: "Quick notes, then long answers.",
        about: "Stephen Foster wrote this in 1850. Each quick line is answered by long 'doo-dah's on E and D.",
        notes: "G4 G4 E4 G4 A4 G4 E4 E4 D4 E4 D4 G4 G4 E4 G4 A4 G4 E4 D4 E4 D4 C4",
        beats: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1, 0.5, 1.5, 0.5, 1.5,
                0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1, 0.5, 0.5, 0.5, 1.5])

    static let thisOldMan = Song(
        title: "This Old Man", symbol: "hand.wave.fill", name: "This Old Man",
        skill: "Bouncing between G and E.",
        about: "A counting song for children, first printed in England around 1870. The tune bounces between G and E, then steps down the scale.",
        notes: "G4 E4 G4 G4 E4 G4 A4 G4 F4 E4 D4 E4 F4 E4 F4 G4 C4 C4 C4 C4 C4 D4 E4 F4 G4 G4 D4 D4 F4 E4 D4 C4")

    static let scarborough = Song(
        title: "Scarborough Fair", symbol: "leaf.fill", name: "Scarborough Fair",
        skill: "The Dorian mode: a minor scale with a raised sixth.",
        about: "An English ballad hundreds of years old. The B natural near the end of the line gives it its haunting, ancient sound.",
        notes: "D3 D3 A3 A3 E3 F3 E3 D3 A3 C4 D4 C4 A3 B3 G3 A3")

    // MARK: Carols

    static let goodKing = Song(
        title: "Good King Wenceslas", symbol: "snowflake", name: "Good King Wenceslas",
        skill: "A carol that walks by step around G.",
        about: "The tune comes from a songbook of spring carols printed in 1582. Words about a kind king were added in 1853.",
        notes: "G4 G4 G4 A4 G4 G4 D4 E4 D4 E4 F#4 G4 G4",
        beats: [1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 2, 2])

    static let christmasTree = Song(
        title: "O Christmas Tree", symbol: "tree.fill", name: "O Christmas Tree",
        skill: "Dotted rhythm: a long note, then a short one.",
        about: "A German folk song, 'O Tannenbaum'. Its long-short rhythm gives it a gentle sway.",
        notes: "D4 G4 G4 G4 A4 B4 B4 B4 B4 A4 B4 C5 F#4 A4 G4",
        beats: [1, 1, 0.5, 1.5, 1, 1, 0.5, 1.5, 0.5, 0.5, 1, 1, 1, 1, 2])

    static let weWish = Song(
        title: "We Wish You a Merry Christmas", symbol: "gift.fill", name: "We Wish You a Merry Christmas",
        skill: "Waltz time: one strong beat, two light ones.",
        about: "An English carol from the West Country. It moves in threes, and each line climbs a little higher than the last.",
        notes: "D4 G4 G4 A4 G4 F#4 E4 E4 E4 A4 A4 B4 A4 G4 F#4 D4 D4 B4 B4 C5 B4 A4 G4 E4 D4 D4 E4 A4 F#4 G4",
        beats: [1, 1, 0.5, 0.5, 0.5, 0.5, 1, 1, 1, 1, 0.5, 0.5, 0.5, 0.5, 1, 1, 1,
                1, 0.5, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 1, 1, 1, 2])

    static let godRest = Song(
        title: "God Rest Ye Merry Gentlemen", symbol: "moon.stars.fill", name: "God Rest Ye Merry Gentlemen",
        skill: "A minor tune on the low strings.",
        about: "An English carol from the 1700s, in E minor. Down on the low strings with overdrive, it sounds almost like a metal riff.",
        notes: "E3 E3 B3 B3 A3 G3 F#3 E3 D3 E3 F#3 G3 A3 B3",
        beats: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2])

    static let oCome = Song(
        title: "O Come, All Ye Faithful", symbol: "star.fill", name: "O Come, All Ye Faithful",
        skill: "Leaps of a fourth and a fifth in a hymn.",
        about: "A Latin hymn from the 1700s. It jumps between G and D before climbing to C.",
        notes: "G4 G4 D4 G4 A4 D4 B4 A4 B4 C5 B4 A4 G4",
        beats: [1, 2, 1, 1, 2, 2, 1, 1, 1, 1, 2, 1, 2])

    static let firstNoel = Song(
        title: "The First Noel", symbol: "sparkles", name: "The First Noel",
        skill: "A long climb up the scale.",
        about: "A carol from Cornwall, in the far west of England. The tune walks up the scale from C to C, then settles on G.",
        notes: "E4 D4 C4 D4 E4 F4 G4 A4 B4 C5 B4 A4 G4",
        beats: [0.5, 0.5, 1.5, 0.5, 0.5, 0.5, 2, 0.5, 0.5, 1, 1, 1, 2])

    static let hark = Song(
        title: "Hark! The Herald Angels Sing", symbol: "music.mic", name: "Hark! The Herald Angels Sing",
        skill: "A tune by Mendelssohn, from 1840.",
        about: "Felix Mendelssohn wrote this music to celebrate the printing press. It was set to the carol's words in 1855.",
        notes: "G3 C4 C4 B3 C4 E4 E4 D4 G4 G4 G4 F4 E4 D4 E4",
        beats: [1, 1, 1.5, 0.5, 1, 1, 1, 1, 1, 1, 1.5, 0.5, 1, 1, 2])

    // MARK: Concert hall favourites

    static let surprise = Song(
        title: "Surprise Symphony", symbol: "exclamationmark.circle.fill", name: "The Surprise Symphony",
        skill: "Notes in pairs, climbing a C chord.",
        about: "Joseph Haydn's Symphony No. 94, from 1791. The quiet tune climbs a C chord in pairs, and in the concert hall a sudden loud chord follows.",
        notes: "C4 C4 E4 E4 G4 G4 E4 F4 F4 D4 D4 B3 B3 G3",
        beats: [1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2])

    static let lullaby = Song(
        title: "Brahms' Lullaby", symbol: "bed.double.fill", name: "Brahms' Lullaby",
        skill: "Waltz rhythm with a lilt: two short notes, then a long one.",
        about: "Johannes Brahms wrote this lullaby in 1868 for a friend's new baby.",
        notes: "E4 E4 G4 E4 E4 G4 E4 G4 C5 B4 A4 A4 G4 D4 E4 F4 D4 D4 E4 F4 D4 F4 B4 A4 G4 B4 C5",
        beats: [0.5, 0.5, 2, 0.5, 0.5, 2, 0.5, 0.5, 1, 1.5, 0.5, 1, 1,
                0.5, 0.5, 1, 1, 0.5, 0.5, 2, 0.5, 0.5, 0.5, 0.5, 1, 1, 3])

    static let goingHome = Song(
        title: "Going Home", symbol: "house.fill", name: "Largo from the 'New World' Symphony",
        skill: "Long, slow notes held for their full length.",
        about: "From Antonín Dvořák's Symphony No. 9, 'From the New World', 1893. Let every long note ring all the way to the next.",
        notes: "E4 G4 G4 E4 D4 C4 D4 E4 G4 E4 D4 E4 G4 G4 E4 D4 C4 D4 E4 D4 C4 C4",
        beats: [1.5, 0.5, 2, 1.5, 0.5, 2, 1, 1, 1, 1, 4, 1.5, 0.5, 2, 1.5, 0.5, 2, 1, 1, 1, 1, 4])

    static let morningMood = Song(
        title: "Morning Mood", symbol: "sunrise.fill", name: "Morning Mood",
        skill: "A melody that rocks back and forth.",
        about: "From Edvard Grieg's music for the play Peer Gynt, 1875. The tune rocks between G and C like the sun slowly rising.",
        notes: "G4 E4 D4 C4 D4 E4 G4 E4 D4 C4 D4 E4 D4 E4 G4 E4 G4 A4 E4 A4 G4 E4 D4 C4",
        beats: [1, 0.5, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 0.5, 0.5, 1])

    static let swanLake = Song(
        title: "Swan Lake", symbol: "bird.fill", name: "Swan Lake",
        skill: "A long held note, then a quick climb back to it.",
        about: "The swan theme from Pyotr Tchaikovsky's ballet of 1877, in B minor. Hold the first F♯, then climb up to it again.",
        notes: "F#4 B3 C#4 D4 E4 F#4 D4 F#4 D4 F#4 B3 D4 B3 G3 D4 B3",
        beats: [4, 0.5, 0.5, 0.5, 0.5, 1.5, 0.5, 1.5, 0.5, 1.5, 0.5, 0.5, 0.5, 0.5, 0.5, 4])

    static let gymnopedie = Song(
        title: "Gymnopédie No. 1", symbol: "cloud.fill", name: "Gymnopédie No. 1",
        skill: "Playing slowly and evenly.",
        about: "Erik Satie wrote this calm piano piece in 1888. It never hurries: give every note the same weight.",
        notes: "F#4 A4 G4 F#4 C#4 B3 C#4 D4 A3",
        beats: [1, 1, 1, 1, 1, 1, 1, 1, 3])

    static let zarathustra = Song(
        title: "Also Sprach Zarathustra", symbol: "sun.max.fill", name: "Also Sprach Zarathustra",
        skill: "Root, fifth, octave, then the third.",
        about: "The sunrise that opens Richard Strauss's tone poem of 1896. C, G, C, then a major third that turns minor. The second time, minor turns major.",
        notes: "C3 G3 C4 E4 D#4 C3 G3 C4 D#4 E4",
        beats: [2, 2, 3, 1, 4, 2, 2, 3, 1, 4])

    static let rachmaninoff = Song(
        title: "Prelude in C♯ Minor", symbol: "hammer.fill", name: "Rachmaninoff's Prelude in C♯ Minor",
        skill: "Three heavy notes: A, G♯, C♯.",
        about: "Sergei Rachmaninoff wrote this prelude in 1892, at nineteen. It opens with three huge notes, then says them again an octave lower.",
        notes: "A4 G#4 C#4 A3 G#3 C#3",
        beats: [2, 2, 4, 2, 2, 4])

    static let bridal = Song(
        title: "Bridal Chorus", symbol: "heart.fill", name: "Here Comes the Bride",
        skill: "A march in dotted rhythm.",
        about: "The Bridal Chorus from Richard Wagner's opera Lohengrin, 1850. Wedding processions have used it ever since.",
        notes: "G3 C4 C4 C4 G3 D4 B3 C4",
        beats: [1, 0.5, 0.5, 2, 1, 0.5, 0.5, 2])

    static let spring = Song(
        title: "Spring", symbol: "camera.macro", name: "Spring, from The Four Seasons",
        skill: "Repeated notes and a jump up a fifth.",
        about: "From Antonio Vivaldi's 'The Four Seasons', published in 1725. The violins imitate birdsong with quick repeated notes.",
        notes: "E4 G#4 G#4 G#4 F#4 E4 B4 B4 A4 G#4 G#4 G#4 F#4 E4 B4",
        beats: [1, 1, 1, 1, 0.5, 0.5, 2, 0.5, 0.5, 1, 1, 1, 0.5, 0.5, 2])

    static let symphony40 = Song(
        title: "Symphony No. 40", symbol: "waveform.path", name: "Mozart's Symphony No. 40",
        skill: "A sighing figure: a half step down, again and again.",
        about: "The opening of Wolfgang Amadeus Mozart's Symphony No. 40, from 1788. E♭ falls to D over and over, then the tune leaps up.",
        notes: "D#4 D4 D4 D#4 D4 D4 D#4 D4 D4 A#4 A#4 A4 G4 G4 F4 D#4 D#4 D4 C4 C4",
        beats: [0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 0.5, 0.5, 1, 2])

    static let facile = Song(
        title: "Sonata in C", symbol: "pianokeys", name: "Mozart's Sonata in C",
        skill: "A broken chord, then a scale run.",
        about: "Mozart wrote this piano sonata in 1788 and called it 'for beginners'. It starts with a C chord, then runs up and down the scale.",
        notes: "C4 E4 G4 B3 C4 D4 C4 A3 B3 C4 D4 E4 F4 G4 A4 G4 F4 E4 D4 C4 B3 A3",
        beats: [2, 1, 1, 1, 0.5, 0.5, 2] + Array(repeating: 0.5, count: 14) + [2])

    static let anthem = Song(
        title: "The Star-Spangled Banner", symbol: "star.circle.fill", name: "The Star-Spangled Banner",
        skill: "Wide leaps across almost two octaves.",
        about: "The tune comes from an English song of the 1770s. In 1814 it was set to the words that became the American national anthem.",
        notes: "G3 E3 C3 E3 G3 C4 E4 D4 C4 E3 F#3 G3 G3 G3 E4 D4 C4 B3 A3 B3 C4 C4 G3 E3 C3",
        beats: [0.5, 0.5, 1, 1, 1, 2, 0.5, 0.5, 1, 1, 1, 2, 0.5, 0.5, 1.5, 0.5, 1, 2, 0.5, 0.5, 1, 1, 1, 1, 2])

    static let rondo = Song(
        title: "Rondo alla Turca", symbol: "metronome.fill", name: "Rondo alla Turca",
        skill: "Quick turns around a note.",
        about: "The 'Turkish March' from Mozart's piano sonata of 1783. Each turn circles a note and lands one step higher.",
        notes: "B3 A3 G#3 A3 C4 D4 C4 B3 C4 E4 F4 E4 D#4 E4 B4 A4 G#4 A4 B4 A4 G#4 A4 C5",
        beats: [0.5, 0.5, 0.5, 0.5, 2, 0.5, 0.5, 0.5, 0.5, 2] + Array(repeating: 0.5, count: 12) + [3])

    // MARK: Dances, marches and rags

    static let canCan = Song(
        title: "Can-Can", symbol: "figure.dance", name: "The Can-Can",
        skill: "Quick notes in a steady stream.",
        about: "The galop from Jacques Offenbach's operetta of 1858, the music of the can-can dance. Keep the quick notes even.",
        notes: "C4 D4 F4 E4 D4 G4 G4 G4 A4 E4 F4 D4 D4 D4 F4 E4 D4 C4 C5 B4 A4 G4 F4 E4 D4 C4",
        beats: [1, 0.5, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 0.5, 0.5,
                0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 2])

    static let blueDanube = Song(
        title: "The Blue Danube", symbol: "wind", name: "The Blue Danube",
        skill: "Big leaps across the strings.",
        about: "Johann Strauss II wrote this waltz in 1866. The tune climbs a D chord, then leaps up an octave.",
        notes: "D3 D3 F#3 A3 A3 A4 A4 F#4 F#4 D3 D3 F#3 A3 A3 B4 B4 G4 G4 C#3 C#3 E3 B3 B3 B4 B4 G4 G4",
        beats: [1, 1, 1, 1, 2, 1, 2, 1, 2, 1, 1, 1, 1, 2, 1, 2, 1, 2, 1, 1, 1, 1, 2, 1, 2, 1, 2])

    static let marseillaise = Song(
        title: "La Marseillaise", symbol: "flag.fill", name: "La Marseillaise",
        skill: "A march that climbs with energy.",
        about: "The French national anthem, written in a single night in 1792. It starts with three quick D's and climbs.",
        notes: "D4 D4 D4 G4 G4 A4 A4 D5 B4 G4 G4 B4 G4 E4 C5 A4 F#4 G4",
        beats: [0.5, 0.5, 1, 1, 1, 1, 1, 2, 1, 0.5, 0.5, 1, 1, 1, 2, 1, 1, 2])

    static let bolero = Song(
        title: "Boléro", symbol: "repeat", name: "Boléro",
        skill: "A melody that circles one note.",
        about: "Maurice Ravel's Boléro, from 1928. The melody circles C, then slips down to its end.",
        notes: "C4 B3 C4 D4 C4 B3 A3 C4 C4 A3 C4 B3 C4 A3 G3 E3 F3 G3",
        beats: [2, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 2, 0.5, 0.5, 2, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 2])

    static let entertainer = Song(
        title: "The Entertainer", symbol: "theatermasks.fill", name: "The Entertainer",
        skill: "Ragtime: rhythms that land between the beats.",
        about: "Scott Joplin's rag from 1902, played low and heavy. A chromatic climb leads into syncopated jumps.",
        notes: "D3 D#3 E3 C4 E3 C4 E3 C4 C4 D4 D#4 E4 C4 D4 E4 B3 D4 C4",
        beats: [0.5, 0.5, 0.5, 1, 0.5, 1, 0.5, 2.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1, 0.5, 1, 2])

    static let funeralMarch = Song(
        title: "Funeral March", symbol: "cloud.rain.fill", name: "Chopin's Funeral March",
        skill: "Steady, heavy notes on the low strings.",
        about: "From Frédéric Chopin's Piano Sonata No. 2, 1839. A slow march in B♭ minor, almost all on one note.",
        notes: "A#2 A#2 A#2 A#2 C#3 C3 C3 A#2 A#2 A2 A#2",
        beats: [1, 1, 0.5, 1.5, 1, 0.5, 1, 0.5, 1, 0.5, 2])

    static let mars = Song(
        title: "Mars", symbol: "shield.fill", name: "Mars, the Bringer of War",
        skill: "Odd time: five beats in a bar.",
        about: "From Gustav Holst's 'The Planets', 1916. Mars pounds one low note in a rhythm five beats long.",
        notes: "G2 G2 G2 G2 G2 G2 G2 G2 G2 G2 G2 G2 G2 G2 G2 G2",
        beats: [0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 1, 0.5, 0.5, 0.5, 1, 1, 0.5, 0.5, 1])

    static let valkyries = Song(
        title: "Ride of the Valkyries", symbol: "cloud.bolt.fill", name: "Ride of the Valkyries",
        skill: "A short-long rhythm climbing a chord.",
        about: "From Richard Wagner's opera The Valkyrie, 1856. Short-long, short-long, climbing up a B minor chord.",
        notes: "F#3 B3 F#3 B3 D4 B3 B3 D4 B3 D4 F#4 D4 D4 F#4 D4 F#4 A4 A3 A3 D4 A3 D4 F#4",
        beats: [0.5, 1, 0.5, 1, 1.5, 1.5, 0.5, 1, 0.5, 1, 1.5, 1.5, 0.5, 1, 0.5, 1, 1.5, 1.5, 0.5, 1, 0.5, 1, 3])

    // MARK: Fast fingers

    static let bumblebee = Song(
        title: "Flight of the Bumblebee", symbol: "ladybug.fill", name: "Flight of the Bumblebee",
        skill: "Chromatic runs: every fret in a row.",
        about: "Nikolai Rimsky-Korsakov's interlude from 1900 imitates a buzzing bee. It slides down the chromatic scale one fret at a time.",
        notes: "E4 D#4 D4 C#4 C4 F4 E4 D#4 E4 D#4 D4 C#4 C4 C#4 D4 D#4")

    static let caprice = Song(
        title: "Caprice No. 24", symbol: "bolt.fill", name: "Paganini's Caprice No. 24",
        skill: "A quick turn, then an octave drop.",
        about: "Niccolò Paganini's Caprice No. 24 for solo violin, published in 1819. Rock guitarists have borrowed it for decades.",
        notes: "A3 A3 C4 B3 A3 E4 E3 A3 A3 C4 B3 A3 E4 E3",
        beats: [1, 0.5, 0.5, 0.5, 0.5, 1, 1, 1, 0.5, 0.5, 0.5, 0.5, 1, 1])

    static let littleFugue = Song(
        title: "Little Fugue", symbol: "building.columns.fill", name: "Bach's Little Fugue in G Minor",
        skill: "A fugue subject: a tune that other voices copy.",
        about: "Johann Sebastian Bach's 'Little' Fugue for organ, written before 1707. G, D, B♭, then down the scale.",
        notes: "G3 D4 A#3 A3 G3 A#3 A3 G3 F#3 A3 D3",
        beats: [2, 2, 1.5, 0.5, 1, 1, 1, 1, 1, 1, 2])

    static let invention4 = Song(
        title: "Invention No. 4", symbol: "function", name: "Bach's Invention No. 4",
        skill: "A minor scale with a leap down to C♯.",
        about: "Bach wrote his Inventions in 1723 to teach keyboard players. No. 4 races up D minor, leaps down, and runs back.",
        notes: "D4 E4 F4 G4 A4 A#4 C#4 A#4 A4 G4 F4 E4 F4")

    static let invention8 = Song(
        title: "Invention No. 8", symbol: "8.circle.fill", name: "Bach's Invention No. 8",
        skill: "An arpeggio, then a scale.",
        about: "Bach's Invention No. 8, in F major. A leaping F chord, then a scale that tumbles down in pairs.",
        notes: "F3 A3 F3 C4 F3 F4 E4 D4 C4 D4 C4 A#3 A3 A#3 A3 G3 F3")

    static let preludeC = Song(
        title: "Prelude in C", symbol: "circle.grid.3x3.fill", name: "Bach's Prelude in C",
        skill: "Arpeggios: the notes of each chord, one at a time.",
        about: "The first prelude from Bach's 'Well-Tempered Clavier', 1722. Every bar is one chord spread into the same pattern.",
        notes: "C3 E3 G3 C4 E4 G3 C4 E4 C3 D3 A3 D4 F4 A3 D4 F4 B2 D3 G3 D4 F4 G3 D4 F4 C3 E3 G3 C4 E4 G3 C4 E4")

    static let celloSuite = Song(
        title: "Cello Suite No. 1", symbol: "music.note", name: "Bach's Cello Suite No. 1",
        skill: "A low bass note with a pattern rolling above it.",
        about: "From Bach's Cello Suite No. 1, written around 1720. Each bar keeps G in the bass and rolls a chord above it.",
        notes: "G2 D3 B3 A3 B3 D3 B3 D3 G2 E3 C4 B3 C4 E3 C4 E3 G2 F#3 C4 B3 C4 F#3 C4 F#3")

    static let granVals = Song(
        title: "Gran Vals", symbol: "phone.fill", name: "Gran Vals",
        skill: "Two quick notes, then two long ones.",
        about: "Francisco Tárrega's 'Gran Vals' for guitar, 1902. You may know this phrase from a famous phone ringtone.",
        notes: "E4 D4 F#3 G#3 C#4 B3 D3 E3 B3 A3 C#3 E3 A3",
        beats: [0.5, 0.5, 1, 1, 0.5, 0.5, 1, 1, 0.5, 0.5, 1, 1, 3])

    static let moonlight = Song(
        title: "Moonlight Sonata, Finale", symbol: "moon.fill", name: "The 'Moonlight' Sonata, third movement",
        skill: "Fast arpeggios climbing across the strings.",
        about: "The stormy last movement of Beethoven's 'Moonlight' Sonata, 1801. C♯ minor arpeggios climb from the low strings to the high ones.",
        notes: "C#3 E3 G#3 C#4 E4 G#4 C#3 E3 G#3 C#4 E4 G#4")
}
