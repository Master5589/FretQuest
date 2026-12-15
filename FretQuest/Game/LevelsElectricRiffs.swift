import Foundation

// Original riffs for the electric course, written for FretQuest in the styles of
// rock, punk, metal and blues. They are woven into the tiers that match their
// difficulty, and the hardest ones close the course with a few shred showpieces.
extension Level {
    private static func riff(_ title: String, _ symbol: String, _ skill: String, _ about: String,
                             _ notes: String, beats: [Double]? = nil) -> Level? {
        melody(title, symbol, skill, title, about, notes, beats: beats, overdrive: true)
    }

    private static func eighths(_ count: Int) -> [Double] { Array(repeating: 0.5, count: count) }

    static var electricRiffsEasy: [Level] {
        [
            riff("Garage Stomp", "house.fill", "A riff on the open low E with two fretted notes.",
                 "Your first rock riff. Open E does most of the work; G is the third fret, and A is the open A string. Let it growl.",
                 "E2 E2 G2 E2 A2 G2 E2 E2"),
            riff("Two-Note Punk", "bolt.fill", "Repeating notes hard and even, the punk way.",
                 "Punk is about attack: every note the same, every note loud. Open A, then C on the third fret, then open D.",
                 "A2 A2 A2 A2 C3 C3 D3 D3"),
            riff("Gallop on E", "hare.fill", "Coming back to the open string between fretted notes.",
                 "Three open Es, then a new note each time. Keep your picking hand moving like a horse's hooves.",
                 "E2 E2 E2 G2 E2 E2 E2 A2 E2 E2 E2 B2"),
            riff("First Blues Lick", "music.quarternote.3", "The blue note: the one between D and E.",
                 "A, C, D, then D sharp, the 'blue note' that gives the blues its bite, and back down.",
                 "A2 C3 D3 D#3 D3 C3 A2"),
            riff("Low-String Thunder", "cloud.bolt.fill", "Half-step moves on the thickest string.",
                 "E to F is one fret, and it sounds menacing. Heavy music lives on that tiny step.",
                 "E2 F2 E2 G2 E2 F2 E2 E2"),
        ].compactMap { $0 }
    }

    static var electricRiffsIntermediate: [Level] {
        [
            riff("Highway Riff", "road.lanes", "A riff that keeps coming home to the open A.",
                 "Pentatonic notes with the open A string between them, the way driving rock riffs are built.",
                 "A2 A2 C3 A2 D3 A2 E3 D3 C3 A2", beats: [0.5, 0.5, 1, 0.5, 1, 0.5, 1, 1, 1, 1]),
            riff("Punk Downstrokes", "arrow.down.to.line", "Eighth notes, all downstrokes, changing root every bar.",
                 "E, A, B, then back through A and G. Pick every note downward: it is harder, and it is the sound.",
                 "E2 E2 E2 E2 A2 A2 A2 A2 B2 B2 B2 B2 A2 A2 G2 G2", beats: eighths(16)),
            riff("Shuffle in A", "figure.dance", "The boogie line: root, third, fifth, sixth, seventh.",
                 "The line under a thousand blues and early rock songs, climbing and falling over an A chord.",
                 "A2 C#3 E3 F#3 G3 F#3 E3 C#3"),
            riff("Minor Swagger", "sunglasses.fill", "Leaving space: short notes, then a long one.",
                 "A riff in E minor with room to breathe. Let the long notes ring before you go again.",
                 "E3 G3 E3 A3 E3 G3 E3 D3 E3", beats: [0.5, 0.5, 0.5, 1.5, 0.5, 0.5, 0.5, 1.5, 2]),
            riff("Open-E Pedal", "pedal.accelerator.fill", "Bouncing off one note while a melody moves above it.",
                 "Open E between every note: B, C, D, C, B. Metal guitarists call the repeated note a pedal.",
                 "E2 B2 E2 C3 E2 D3 E2 C3 E2 B2", beats: eighths(10)),
            riff("Hammer and Pull", "hammer.fill", "A lead-guitar riff around one note.",
                 "Everything returns to A. On a real guitar, try hammering on to the higher notes and pulling off back to A.",
                 "A3 C4 A3 D4 A3 C4 A3 G3", beats: eighths(8)),
        ].compactMap { $0 }
    }

    static var electricRiffsHard: [Level] {
        [
            riff("Iron Gallop", "shield.fill", "A metal riff with a flat fifth.",
                 "E, G, A and B flat: the flat fifth was once called the devil's interval. Keep it tight and fast.",
                 "E2 E2 G2 E2 A2 E2 A#2 A2 G2 E2", beats: eighths(10)),
            riff("Phrygian Menace", "flame.fill", "The dark Phrygian sound: a half step above the root.",
                 "E to F, again and again, then a fall from B. This is the sound of a lot of heavy metal.",
                 "E2 F2 E2 G2 F2 E2 B2 A#2 A2 G2 F2 E2", beats: eighths(12)),
            riff("Speed Picker", "speedometer", "Sixteen notes of pentatonic lead, without a break.",
                 "Up and down the A minor pentatonic scale. Alternate your picking: down, up, down, up.",
                 "A3 C4 D4 E4 D4 C4 A3 G3 A3 C4 D4 E4 G4 E4 D4 C4", beats: eighths(16)),
            riff("Chromatic Creep", "ant.fill", "Every fret, one after another.",
                 "From E up to C one fret at a time, then back down. Use one finger per fret.",
                 "E2 F2 F#2 G2 G#2 A2 A#2 B2 C3 B2 A#2 A2", beats: eighths(12)),
            riff("Desert Run", "sun.dust.fill", "The Phrygian dominant scale, the sound of desert rock.",
                 "B, C, D sharp, E: one small step and one big one. Exotic and fierce.",
                 "B3 C4 D#4 E4 F#4 G4 A#4 B4 A#4 G4 F#4 E4 D#4 C4 B3", beats: eighths(15)),
            riff("Octave Stomp", "arrow.up.and.down.square.fill", "Jumping between a note and its octave.",
                 "Low note, high note, two strings apart. Mute the string in between with your fretting finger.",
                 "E2 E3 E2 E3 G2 G3 A2 A3", beats: eighths(8)),
        ].compactMap { $0 }
    }

    /// The headline set: classical shred pieces as bonus stages, then the hardest riffs, ending on an original final boss.
    static var electricHeadline: [Level] {
        let riffs: [Level?] = [
            riff("Headliner", "star.circle.fill", "A full lead line at stadium tempo.",
                 "The blues scale up and back in A, at the fastest tempo yet. This is your solo spot.",
                 "A3 C4 D4 D#4 E4 G4 E4 D4 C4 A3 G3 A3"),
            riff("Stadium Anthem", "music.mic.circle.fill", "A big, singable riff in E minor.",
                 "The kind of line a whole crowd sings back. Play it big and even.",
                 "E3 G3 A3 B3 D4 B3 A3 G3 E3 D3 E3 E3"),
            riff("Thrash Run", "bolt.horizontal.fill", "The harmonic minor scale, low and fast.",
                 "E harmonic minor from the open low E, up an octave and back. Fifteen notes, no breaks.",
                 "E2 F#2 G2 A2 B2 C3 D#3 E3 D#3 C3 B2 A2 G2 F#2 E2"),
            riff("Victory Lap", "flag.checkered", "A bright major-pentatonic line to finish.",
                 "G major pentatonic, the sound of southern rock, climbing to the top and home again.",
                 "G3 A3 B3 D4 E4 G4 E4 D4 B3 A3 G3 G3"),
        ]
        // Classical shred pieces come first, as bonus stages; the course ends on an original riff.
        let showpieces: [Level?] = [Song.bumblebee, .invention8, .littleFugue, .valkyries].map { song in
            melody("Bonus: \(song.title)", song.symbol, song.skill, song.name, song.about, song.notes, beats: song.beats, overdrive: true)
        }
        let finalBoss = riff("Final Boss: The Encore", "crown.fill", "Everything at once: riff, run and gallop, with no break.",
                             "The last stage. Up the E minor pentatonic to the top of the box, back down through the riff, then home on the low strings. Play it like the crowd is calling you back.",
                             "E2 G2 A2 B2 D3 E3 G3 A3 B3 A3 G3 E3 D3 B2 A2 G2 E2 E3 D3 B2 A2 B2 G2 E2")
        return (showpieces + riffs + [finalBoss]).compactMap { $0 }
    }
}
