import Foundation

// Stages 101-200 of the acoustic course: twenty strumming patterns, five stages each.
extension Level {
    /// One strumming pattern. See `rhythm` for how the pattern is written.
    private struct Groove {
        let name: String
        let symbol: String
        let pattern: String
        let skill: String
        let about: String
    }

    private static let grooves: [Groove] = [
        Groove(name: "One Strum a Bar", symbol: "1.circle.fill", pattern: "D-------",
               skill: "Holding a chord for a whole bar: one strum, four beats.",
               about: "Strum down once on beat 1 and let the chord ring while you count 2, 3, 4. ↓ means a down strum: on a guitar, from the thick string to the thin one. On the touch strum bar, swipe down."),
        Groove(name: "Two Strums a Bar", symbol: "2.circle.fill", pattern: "D---D---",
               skill: "Strumming on beats 1 and 3.",
               about: "Down on 1 and let it ring through 2, then down again on 3 and let it ring through 4. Slow ballads move at this pace."),
        Groove(name: "Four Downstrokes", symbol: "4.circle.fill", pattern: "D-D-D-D-",
               skill: "A down strum on every beat.",
               about: "Count 1, 2, 3, 4 and strum down on each number. Keep your wrist loose: the motion is a gentle flick, not your whole arm."),
        Groove(name: "The First Upstroke", symbol: "arrow.up.circle.fill", pattern: "D-D-D-DU",
               skill: "Adding an up strum on the 'and' after beat 4.",
               about: "Count 1 & 2 & 3 & 4 &. The downs land on the numbers and the ↑ lands on the last '&'. On the way up, brush only the thinner strings. On the touch strum bar, swipe up."),
        Groove(name: "Down, Down-Up", symbol: "arrow.up.arrow.down", pattern: "D-DUD-DU",
               skill: "Splitting beats 2 and 4 into a down and an up.",
               about: "1, 2 &, 3, 4 &. Your hand moves down on every number and up on every '&', even when it misses the strings. That constant swing keeps you in time."),
        Groove(name: "Straight Eighths", symbol: "waveform", pattern: "DUDUDUDU",
               skill: "Down and up on every half beat.",
               about: "Down on every number, up on every '&': eight strums a bar. Keep them light and even, like a pendulum."),
        Groove(name: "Two Downs, Then Roll", symbol: "tornado", pattern: "D-D-DUDU",
               skill: "Two plain downs, then a run of downs and ups.",
               about: "1, 2, 3 & 4 &. The first half of the bar is calm, and the second half rolls forward into the next bar."),
        Groove(name: "The Folk Strum", symbol: "leaf.fill", pattern: "D-DU-UDU",
               skill: "The most-used pattern in folk and pop: down, down-up, up-down-up.",
               about: "1, 2 &, (3) & 4 &. Your hand still swings down on 3 but misses the strings. That missed strum gives the pattern its bounce."),
        Groove(name: "Hold and Roll", symbol: "pause.circle.fill", pattern: "D---DUDU",
               skill: "A long strum, then a quick run of downs and ups.",
               about: "Strum on 1 and let it ring through beat 2, then down-up on 3 and 4. The pause makes the roll at the end stand out."),
        Groove(name: "Driving Downstrokes", symbol: "flame.fill", pattern: "DDDDDDDD",
               skill: "Eight down strums a bar: the sound of punk and power pop.",
               about: "Down on every number and every '&'. Keep each strum short and the same strength. Up strums would be easier, but the downs are what make it hit hard."),
        Groove(name: "Three-Three-Two", symbol: "3.circle.fill", pattern: "D--D--D-",
               skill: "Grouping a bar's eight half beats as 3 + 3 + 2.",
               about: "Strum on 1, on the '&' of 2, and on 4. Counted in half beats it is 1 2 3, 1 2 3, 1 2. Pop and Latin music lean on this uneven pulse."),
        Groove(name: "Three-Three-Two with Ups", symbol: "arrow.triangle.2.circlepath", pattern: "D-UD-UD-",
               skill: "Filling the 3 + 3 + 2 pattern with up strums.",
               about: "Down, up, down, up, down. The downs still land on 1, the '&' of 2, and 4, and an up strum fills each gap between them."),
        Groove(name: "The Charleston", symbol: "figure.dance", pattern: "D--D----",
               skill: "A strum on beat 1 and on the 'and' of 2, from 1920s dance music.",
               about: "Strum on 1, then again just before beat 3, and let it ring through 3 and 4. It feels like a skip."),
        Groove(name: "Offbeat Ska", symbol: "music.note.list", pattern: "-U-U-U-U",
               skill: "Strumming only between the beats.",
               about: "Count 1 & 2 & 3 & 4 & and strum up on every '&' only, leaving the beats themselves empty. Short, crisp strums make it sound like ska."),
        Groove(name: "Reggae Chop", symbol: "drop.fill", pattern: "--D---D-",
               skill: "Short chords on beats 2 and 4 only.",
               about: "Leave beats 1 and 3 empty and strum down on 2 and 4. Stop each chord quickly so it sounds like a chop."),
        Groove(name: "The Clave Beat", symbol: "bell.fill", pattern: "D--D--D---D-D---",
               skill: "A two-bar rhythm: three strums, then two.",
               about: "Bar one: 1, the '&' of 2, and 4. Bar two: 2 and 3. The rhythm comes from Afro-Cuban music and turns up all over rock and roll."),
        Groove(name: "Waltz Strum", symbol: "music.quarternote.3", pattern: "D-D-D-",
               skill: "Strumming in threes: three beats a bar.",
               about: "Count 1, 2, 3, 1, 2, 3 and strum down on each beat, leaning a little harder on 1. Waltzes and many folk songs are in three."),
        Groove(name: "Waltz with Ups", symbol: "arrow.up.arrow.down.circle", pattern: "D-DUDU",
               skill: "Adding up strums to a waltz.",
               about: "1, 2 &, 3 &. Down on every beat, and up on the '&'s of 2 and 3."),
        Groove(name: "Skipping Beat Three", symbol: "forward.fill", pattern: "D-D--UDU",
               skill: "Leaving beat 3 empty and coming back in on its 'and'.",
               about: "1, 2, (3) & 4 &. Your hand swings down on 3 without touching the strings, then catches the up strum after it."),
        Groove(name: "Two-Bar Combination", symbol: "rectangle.split.2x1.fill", pattern: "D-DU-UDUD-D-DUDU",
               skill: "Switching between two patterns, one bar each.",
               about: "Bar one is the folk strum: 1, 2 &, (3) & 4 &. Bar two is 1, 2, 3 & 4 &. Changing patterns keeps a part interesting through a whole song."),
    ]

    // Chord changes to practise on. Each groove takes the next set in each list.
    private static let pairs: [[Chord]] = [
        [.em, .am], [.g, .c], [.d, .a], [.c, .g], [.am, .e], [.a, .d], [.e, .a], [.g, .d], [.dm, .am], [.c, .f],
    ]
    private static let fours: [[Chord]] = [
        [.g, .c, .d, .g], [.c, .am, .f, .g], [.d, .a, .g, .d], [.am, .f, .c, .g], [.g, .em, .c, .d],
        [.e, .a, .b7, .e], [.a, .d, .e, .a], [.em, .c, .g, .d], [.c, .g, .am, .f], [.am, .dm, .e, .am],
    ]
    private static let songs: [[Chord]] = [
        [.g, .g, .c, .c, .d, .d, .g, .g], [.c, .am, .f, .g, .c, .am, .f, .g], [.d, .g, .a, .d, .d, .g, .a, .d],
        [.am, .g, .f, .e, .am, .g, .f, .e], [.g, .d, .em, .c, .g, .d, .c, .g], [.e, .a, .e, .b7, .e, .a, .b7, .e],
        [.c, .f, .c, .g, .c, .f, .g, .c], [.em, .c, .g, .d, .em, .c, .d, .em], [.a, .d, .a, .e, .a, .d, .e, .a],
        [.dm, .am, .c, .g, .dm, .am, .e, .am],
    ]

    static let acousticStrumming: [Level] = grooves.enumerated().flatMap { i, groove in
        // A two-bar pattern covers two bars per chord, so it gets half as many chords.
        let fit = { (chords: [Chord]) in groove.pattern.count > 8 ? chords.enumerated().filter { $0.offset.isMultiple(of: 2) }.map(\.element) : chords }
        let names = { (chords: [Chord]) in chords.map(\.name).joined(separator: ", ") }
        let pair = pairs[i % pairs.count], four = fit(fours[i % fours.count])
        let other = fit(fours[(i + 5) % fours.count]), song = fit(songs[i % songs.count])
        let strum = { (title: String, skill: String, about: String, chords: [Chord]) in
            rhythm(title, groove.symbol, skill, about, pattern: groove.pattern, chords)
        }
        return [
            strum(groove.name, groove.skill, groove.about, fit(Array(repeating: pair[0], count: 4))),
            strum("\(groove.name): \(pair[0].name) and \(pair[1].name)",
                  "Keeping the pattern going through a chord change.",
                  "\(pair[0].name), then \(pair[1].name). Keep your strumming hand swinging through the change: the rhythm never stops, even if the first strum of the new chord is a little rough.",
                  fit([pair[0], pair[0], pair[1], pair[1]])),
            strum("\(groove.name): \(names(four))", "A new chord every bar.",
                  "\(names(four)). Look ahead to the next chord while you finish the bar you are in.", four),
            strum("\(groove.name): \(names(other))", "The same pattern on a new set of chords.",
                  "\(names(other)). New chords, same strumming hand.", other),
            strum("\(groove.name): The Whole Song", "Holding the pattern steady for a whole song.",
                  "Eight bars: \(names(song)). Play it through like a real song, steady to the end.", song),
        ]
    }
}
