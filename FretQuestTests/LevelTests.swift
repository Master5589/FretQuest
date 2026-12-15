import Testing
@testable import FretQuest

/// Building a course runs every stage's note names through `spot`, which stops
/// the app on a note that does not fit. These tests build each course, so a typo
/// in a new stage fails here instead of crashing the app at launch.
///
/// Courses are built against one shared `Tuning`, as they are in the app, where
/// everything runs on the main thread. So these tests run there too, one at a time.
@MainActor @Suite(.serialized)
struct LevelTests {
    @Test(arguments: Track.allCases)
    func courseBuilds(_ track: Track) {
        let levels = Tuning.using(track.instrument) { Level.all(for: track) }
        let perTier = Tier.allCases.map { tier in levels.filter { $0.tier == tier }.count }
        // Real stages only: no repeats padding the count out.
        #expect((100...140).contains(levels.count), "stages per tier: \(perTier)")
        #expect(perTier.allSatisfy { $0 > 0 }, "every venue needs stages: \(perTier)")
        #expect(Set(levels.map(\.id)).count == levels.count, "stage ids must be unique")
        #expect(levels.allSatisfy { $0.track == track }, "every id must map back to its own course")
        #expect(levels.map(\.number) == Array(1...levels.count))
        #expect(Set(levels.map(\.title)).count == levels.count, "stage titles repeat: a sign of padding")
    }

    @Test(arguments: Track.allCases)
    func everyNoteFitsItsStage(_ track: Track) {
        Tuning.using(track.instrument) {
            for level in Level.all(for: track) {
                let lowest = level.startFret
                let highest = level.startFret == 0 ? level.fretCount : level.startFret + level.fretCount - 1
                for step in level.steps {
                    let positions: [FretPos]
                    switch step {
                    case .note(let position): positions = [position]
                    case .chord(let chord): positions = chord.positions
                    }
                    for position in positions {
                        #expect(position.string >= 0 && position.string < track.instrument.strings.count,
                                "\(level.title): string \(position.string) does not exist")
                        #expect(position.fret == 0 || (lowest...highest).contains(position.fret),
                                "\(level.title): fret \(position.fret) is outside \(lowest)-\(highest)")
                    }
                }
                #expect(!level.steps.isEmpty, "\(level.title) has nothing to play")
                #expect(!level.cards.isEmpty, "\(level.title) has no lesson")
            }
        }
    }

    /// The finale must not drop back to beginner tempos, through the mic as well as on glass.
    @Test(arguments: Track.allCases)
    func encoreIsTheHardest(_ track: Track) {
        let levels = Tuning.using(track.instrument) { Level.all(for: track) }
        let strums = levels.filter { $0.tier == .encore && $0.strokes != nil }
        #expect(strums.allSatisfy { ($0.bpm ?? 0) >= 88 }, "finale strums should be fast on the touch strum bar")
        let fastOnMic = strums.filter { ($0.micTempoLimit ?? $0.bpm ?? 0) >= 88 }.count
        #expect(strums.isEmpty || fastOnMic * 3 >= strums.count * 2,
                "at least two thirds of finale strums should be fast through the mic too: \(fastOnMic) of \(strums.count)")
        #expect(!levels.filter { $0.tier == .encore }.isEmpty)
    }

    /// Stars are saved by stage id. Once a stage ships, its id must never change, or players'
    /// stars, mic badges and unlocks slide onto the wrong stages.
    @Test(arguments: Track.allCases)
    func shippedStagesKeepTheirIDs(_ track: Track) {
        let levels = Tuning.using(track.instrument) { Level.all(for: track) }
        let ids = Set(levels.map(\.id))
        for title in ShippedStages.titles[track] ?? [] {
            #expect(ids.contains(Level.id(track, title)), "\(track) stage \"\(title)\" was renamed or removed")
        }
        #expect(levels.allSatisfy { $0.id == Level.id(track, $0.title) }, "an id must come from the title, not the position")
    }

    /// No two stages anywhere may share an id, or one would inherit the other's stars.
    @Test func stageIDsAreUniqueAcrossCourses() {
        let all = Track.allCases.flatMap { track in Tuning.using(track.instrument) { Level.all(for: track) } }
        #expect(Set(all.map(\.id)).count == all.count)
        #expect(all.allSatisfy { $0.id > 0 } && Level.holiday(for: .ukulele).allSatisfy { $0.id < 0 })
    }

    @Test func customStageCodesRoundTrip() throws {
        let stage = CustomStage(title: "My riff", track: .electric, notes: "E2 G2 A2 5:3", bpm: 90)
        let decoded = try #require(CustomStage(code: stage.code))
        #expect(decoded.title == stage.title)
        #expect(decoded.notes == stage.notes)
        #expect(decoded.bpm == stage.bpm)
        #expect(decoded.track == stage.track)
    }

    @Test func customStageRejectsBadNotes() {
        #expect(CustomStage(code: "FQ1-not a real code") == nil)
        #expect(throws: CustomStage.Problem.unknown("Z9")) {
            try CustomStage(title: "Bad", track: .electric, notes: "E2 Z9").positions()
        }
        #expect(throws: CustomStage.Problem.outOfRange("9:1")) {
            try CustomStage(title: "Bad", track: .bass, notes: "9:1").positions()
        }
        #expect(throws: CustomStage.Problem.empty) {
            try CustomStage(title: "Empty", track: .ukulele, notes: "  ").positions()
        }
        #expect(CustomStage(title: "Uke", track: .ukulele, notes: "C4 E4 G4 A4").level != nil)
    }

    /// An open string mixed with high frets must still have a cell to tap.
    @Test func customStageShowsOpenStringsWithHighFrets() throws {
        let level = try #require(CustomStage(title: "Mix", track: .electric, notes: "6:0 1:9").level)
        #expect(level.startFret == 0)
        #expect(level.fretCount >= 9)
    }

    /// A saved stage keeps the same id from one launch to the next.
    @Test func customStageIDsAreStable() {
        let stage = CustomStage(title: "Same", track: .bass, notes: "E1 A1")
        #expect(stage.level?.id == stage.level?.id)
        #expect((-1_000_000 ... -1).contains(stage.level?.id ?? 0))
        #expect(stage.level?.id == -1 - Level.id(.bass, stage.id) % 1_000_000)
    }
}
