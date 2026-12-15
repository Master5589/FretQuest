import Foundation
import Observation

/// Everything that is saved between launches: stars, coins, backgrounds and how you play.
///
/// Progress (stars, purchases, streak and your own stages) is also kept in iCloud
/// key-value storage when the player is signed in to iCloud, so a new phone picks
/// up where the old one left off. Nothing else leaves the device, and the game
/// works the same with iCloud off.
@Observable
final class GameState {
    /// Best stars on each stage, however it was played.
    var stars: [Int: Int] { didSet { save(stars, "stars"); push() } }
    /// Best stars on each stage played on a real instrument through the microphone.
    var micStars: [Int: Int] { didSet { save(micStars, "micStars"); push() } }
    var track: Track { didSet { UserDefaults.standard.set(track.rawValue, forKey: "track"); applyTuning() } }
    var themeID: String { didSet { UserDefaults.standard.set(themeID, forKey: "theme") } }
    var inputMode: InputMode { didSet { UserDefaults.standard.set(inputMode.rawValue, forKey: "inputMode") } }
    var hasOnboarded: Bool { didSet { UserDefaults.standard.set(hasOnboarded, forKey: "hasOnboarded") } }
    var ownedThemes: Set<String> {
        didSet { UserDefaults.standard.set(Array(ownedThemes), forKey: "ownedThemes"); push() }
    }

    var skinID: String { didSet { UserDefaults.standard.set(skinID, forKey: "skin") } }
    var ownedSkins: Set<String> {
        didSet { UserDefaults.standard.set(Array(ownedSkins), forKey: "ownedSkins"); push() }
    }

    /// Days in a row with at least one stage played, as of `lastPracticeDay`.
    var streak: Int { didSet { UserDefaults.standard.set(streak, forKey: "streak"); push() } }
    /// Days you can miss without losing the streak. One is earned for every seven days in a row,
    /// up to `maxFreezes`. They are never sold.
    var streakFreezes: Int { didSet { UserDefaults.standard.set(streakFreezes, forKey: "streakFreezes"); push() } }
    static let maxFreezes = 2
    /// Streak lengths that get a celebration on the results screen.
    static let milestones: Set<Int> = [3, 7, 14, 30, 50, 100]
    var lastPracticeDay: Date? { didSet { UserDefaults.standard.set(lastPracticeDay, forKey: "lastPracticeDay"); push() } }
    var remindersOn: Bool { didSet { UserDefaults.standard.set(remindersOn, forKey: "remindersOn") } }
    /// When the daily reminder goes off, in minutes after midnight.
    var reminderMinute: Int { didSet { UserDefaults.standard.set(reminderMinute, forKey: "reminderMinute") } }

    // How you hold and tune your instrument. These stay on this device.
    var leftHanded: Bool { didSet { UserDefaults.standard.set(leftHanded, forKey: "leftHanded") } }
    /// The tuning chosen in the tuner for each instrument, by instrument name. Stages always use
    /// standard tuning: in another tuning their chord shapes would no longer make the chords they are named after.
    var tunings: [String: String] { didSet { UserDefaults.standard.set(tunings, forKey: "tunings") } }
    var capo: Int { didSet { UserDefaults.standard.set(capo, forKey: "capo"); applyTuning() } }
    /// A light vibration on every beat of a timed stage.
    var hapticBeat: Bool { didSet { UserDefaults.standard.set(hapticBeat, forKey: "hapticBeat") } }
    /// Drums under timed mic stages, when headphones keep them away from the mic.
    var backingDrums: Bool { didSet { UserDefaults.standard.set(backingDrums, forKey: "backingDrums") } }
    /// Says each next step aloud, when headphones keep the voice away from the mic.
    var spokenCoach: Bool { didSet { UserDefaults.standard.set(spokenCoach, forKey: "spokenCoach") } }

    /// How early or late your notes landed, one entry per day. See `TimingDay`.
    var timing: [String: TimingDay] { didSet { saveCodable(timing, "timing") } }
    /// Stages you wrote yourself or were sent as a code.
    var customStages: [CustomStage] { didSet { saveCodable(customStages, "customStages"); push() } }
    /// Days you played at least one note, as "2026-12-14". Each pays `coinsPerDay`, so a player
    /// who sticks to one instrument can still fill the shop over time. A set merges safely across devices.
    private var practiceDays: Set<String> {
        didSet { UserDefaults.standard.set(Array(practiceDays), forKey: "practiceDays"); push() }
    }
    /// Stages whose full tempo you reached cleanly in the speed trainer. Each pays `coinsPerTrainerGoal` once.
    private(set) var trainerGoals: Set<Int> {
        didSet { UserDefaults.standard.set(Array(trainerGoals), forKey: "trainerGoals"); push() }
    }
    /// What you paid for each background and skin, so changing a price later never refunds or charges anyone.
    private var pricesPaid: [String: Int] {
        didSet { UserDefaults.standard.set(pricesPaid, forKey: "pricesPaid"); push() }
    }
    /// The day each stage was first cleared, for the weekly recap. Stays on this device.
    private var firstClears: [Int: String] {
        didSet {
            UserDefaults.standard.set(Dictionary(uniqueKeysWithValues: firstClears.map { (String($0.key), $0.value) }), forKey: "firstClears")
        }
    }
    /// Tempo gained in the speed trainer each day, in BPM, for the weekly recap. Stays on this device.
    private var trainerGains: [String: Int] {
        didSet { UserDefaults.standard.set(trainerGains, forKey: "trainerGains") }
    }
    /// The venue each course starts at after a placement check, by track (a `Tier` raw value).
    /// Everything before it is open; from there, stages open one at a time as usual.
    private(set) var placedTier: [String: Int] {
        didSet { UserDefaults.standard.set(placedTier, forKey: "placedTier"); push() }
    }
    /// Stages deleted on any device, so iCloud does not bring them back from another one.
    private var deletedStages: Set<String> {
        didSet { UserDefaults.standard.set(Array(deletedStages), forKey: "deletedStages"); push() }
    }

    /// Coins are earned with each new star. Clearing a stage pays `coinsPerStar` for every
    /// star you did not already have on it, so replaying only pays when you beat your best.
    static let coinsPerStar = 5
    static let coinsPerDay = 15
    static let coinsPerTrainerGoal = 20

    /// Set when onboarding ends: the map opens straight into the first stage. Not saved.
    @ObservationIgnored var openFirstStage = false
    /// Set when a player who can already play asks for the placement check. Not saved.
    @ObservationIgnored var openPlacement = false
    /// Set when the tour ends, so the map can say what comes next. Not saved.
    var tourJustFinished = false

    @ObservationIgnored private let cloud = NSUbiquitousKeyValueStore.default
    @ObservationIgnored private var isMerging = false

    init() {
        let defaults = UserDefaults.standard
        stars = Self.loadStars(defaults.dictionary(forKey: "stars"))
        micStars = Self.loadStars(defaults.dictionary(forKey: "micStars"))
        track = Track(rawValue: defaults.string(forKey: "track") ?? "") ?? .electric
        themeID = defaults.string(forKey: "theme") ?? Theme.all[0].id
        ownedThemes = Set(defaults.stringArray(forKey: "ownedThemes") ?? []).union([Theme.all[0].id])
        skinID = defaults.string(forKey: "skin") ?? GuitarSkin.all[0].id
        ownedSkins = Set(defaults.stringArray(forKey: "ownedSkins") ?? []).union([GuitarSkin.all[0].id])
        inputMode = InputMode(rawValue: defaults.string(forKey: "inputMode") ?? "") ?? .touch
        hasOnboarded = defaults.bool(forKey: "hasOnboarded")
        streak = defaults.integer(forKey: "streak")
        streakFreezes = defaults.integer(forKey: "streakFreezes")
        lastPracticeDay = defaults.object(forKey: "lastPracticeDay") as? Date
        remindersOn = defaults.bool(forKey: "remindersOn")
        reminderMinute = defaults.object(forKey: "reminderMinute") as? Int ?? 18 * 60
        leftHanded = defaults.bool(forKey: "leftHanded")
        tunings = defaults.dictionary(forKey: "tunings") as? [String: String] ?? [:]
        capo = defaults.integer(forKey: "capo")
        hapticBeat = defaults.object(forKey: "hapticBeat") as? Bool ?? true
        backingDrums = defaults.object(forKey: "backingDrums") as? Bool ?? true
        spokenCoach = defaults.bool(forKey: "spokenCoach")
        timing = Self.loadCodable(defaults.data(forKey: "timing")) ?? [:]
        customStages = Self.loadCodable(defaults.data(forKey: "customStages")) ?? []
        deletedStages = Set(defaults.stringArray(forKey: "deletedStages") ?? [])
        practiceDays = Set(defaults.stringArray(forKey: "practiceDays") ?? [])
        placedTier = defaults.dictionary(forKey: "placedTier") as? [String: Int] ?? [:]
        let clears = defaults.dictionary(forKey: "firstClears") as? [String: String] ?? [:]
        firstClears = Dictionary(uniqueKeysWithValues: clears.compactMap { key, day in Int(key).map { ($0, day) } })
        trainerGains = defaults.dictionary(forKey: "trainerGains") as? [String: Int] ?? [:]
        trainerGoals = Set((defaults.array(forKey: "trainerGoals") as? [Int]) ?? [])
        pricesPaid = defaults.dictionary(forKey: "pricesPaid") as? [String: Int] ?? [:]
        // Anything bought on the old price list that is no longer in the shop drops out.
        if !Theme.all.contains(where: { $0.id == themeID }) { themeID = Theme.all[0].id }
        if !GuitarSkin.all.contains(where: { $0.id == skinID }) { skinID = GuitarSkin.all[0].id }
        applyTuning()

        #if !SUBMISSION
        // The Swift Student Challenge copy is judged offline, so it never syncs.
        NotificationCenter.default.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                                               object: cloud, queue: .main) { [weak self] _ in self?.pull() }
        cloud.synchronize()
        // Merge once the app is up, so the first merge's changes save like any other.
        DispatchQueue.main.async { [weak self] in self?.pull() }
        #endif
    }

    var theme: Theme { Theme.all.first { $0.id == themeID } ?? Theme.all[0] }
    var skin: GuitarSkin { GuitarSkin.all.first { $0.id == skinID } ?? GuitarSkin.all[0] }

    // MARK: Stars and coins

    /// Records a cleared stage. Returns the coins earned: `coinsPerStar` for each star
    /// beyond your previous best. Stages you made yourself are not recorded.
    @discardableResult
    func record(level: Level, stars earned: Int, mode: InputMode) -> Int {
        guard !level.isCustom else { return 0 }
        let best = stars[level.id] ?? 0
        if best == 0, earned > 0 { firstClears[level.id] = TimingDay.key(for: .now) }
        stars[level.id] = max(best, earned)
        if mode == .mic { micStars[level.id] = max(micStars[level.id] ?? 0, earned) }
        return max(0, earned - best) * Self.coinsPerStar
    }

    /// Coins are worked out from what you have earned and what you have bought, so
    /// two devices that sync through iCloud always agree on the balance.
    var coins: Int { max(0, earnedCoins - spentCoins) }
    var earnedCoins: Int {
        // Only stars on stages that exist count: stars left over from test builds,
        // or from a stage that was removed, never pay out.
        let current = Self.stageIDs
        let starCoins = stars.filter { current.contains($0.key) }.values.reduce(0, +) * Self.coinsPerStar
        return starCoins + practiceDays.count * Self.coinsPerDay + trainerGoals.count * Self.coinsPerTrainerGoal
    }
    private var spentCoins: Int {
        let owned = Theme.all.filter { ownedThemes.contains($0.id) }.map { ($0.id, $0.price) }
            + GuitarSkin.all.filter { ownedSkins.contains($0.id) }.map { ($0.id, $0.price) }
        return owned.map { pricesPaid[$0.0] ?? $0.1 }.reduce(0, +)
    }

    /// Every stage id in every course, worked out once.
    static let stageIDs: Set<Int> = Set(Track.allCases.flatMap { Level.all(for: $0).map(\.id) })

    /// A clean pass in the speed trainer moved the tempo up.
    func addTrainerGain(_ bpm: Int) {
        trainerGains[TimingDay.key(for: .now), default: 0] += bpm
    }

    /// The last seven days: new stages cleared, tempo gained in the speed trainer,
    /// and the tightest day's timing (average distance from the beat, mic runs only).
    var weekRecap: (stages: Int, bpm: Int, tightest: Int?) {
        let days = Set(timingWeek.map { TimingDay.key(for: $0.day) })
        let stages = firstClears.values.filter(days.contains).count
        let bpm = trainerGains.filter { days.contains($0.key) }.values.reduce(0, +)
        let tightest = timingWeek.compactMap { $0.record?.spreadMilliseconds }.min()
        return (stages, bpm, tightest)
    }

    /// The speed trainer reached a stage's full tempo cleanly. Returns the coins it paid: only the first time.
    func reachTrainerGoal(_ level: Level) -> Int {
        guard !level.isCustom, !trainerGoals.contains(level.id) else { return 0 }
        trainerGoals.insert(level.id)
        return Self.coinsPerTrainerGoal
    }

    func owns(_ theme: Theme) -> Bool { ownedThemes.contains(theme.id) }
    func owns(_ skin: GuitarSkin) -> Bool { ownedSkins.contains(skin.id) }

    /// Spends coins on a guitar skin and switches to it. Returns false if you cannot afford it.
    func buy(_ skin: GuitarSkin) -> Bool {
        guard !owns(skin), coins >= skin.price else { return false }
        pricesPaid[skin.id] = skin.price
        ownedSkins.insert(skin.id)
        skinID = skin.id
        return true
    }

    /// Spends coins on a background and switches to it. Returns false if you cannot afford it.
    func buy(_ theme: Theme) -> Bool {
        guard !owns(theme), coins >= theme.price else { return false }
        pricesPaid[theme.id] = theme.price
        ownedThemes.insert(theme.id)
        themeID = theme.id
        return true
    }

    /// The stages for the instrument you picked.
    var levels: [Level] { Level.all(for: track) }

    /// The first stage of this course that has no stars yet.
    var nextLevel: Level? { levels.first { (stars[$0.id] ?? 0) == 0 && $0.tier.rawValue >= startTier.rawValue } }

    /// Stages open in order: each one once the stage before it has at least one star,
    /// played either way. Your own stages are always open.
    func isUnlocked(_ level: Level) -> Bool {
        if level.tier.rawValue < startTier.rawValue { return true }
        if level.tier == startTier, level.id == levels.first(where: { $0.tier == startTier })?.id { return true }
        guard let previous = level.previous else { return true }
        return (stars[previous.id] ?? 0) > 0
    }

    /// Where this course starts: the first venue, or wherever the placement check put you.
    var startTier: Tier { Tier(rawValue: placedTier[track.rawValue] ?? 0) ?? .easy }

    /// After a placement check: start this course at `tier`. Never moves you back.
    func place(at tier: Tier) {
        placedTier[track.rawValue] = max(placedTier[track.rawValue] ?? 0, tier.rawValue)
    }

    /// True once a stage has been cleared on a real instrument, not just the touch fretboard.
    func clearedForReal(_ level: Level) -> Bool { (micStars[level.id] ?? 0) > 0 }

    // MARK: XP and ranks (counted separately for each course)

    static let ranks: [(xp: Int, title: String)] = [
        (0, "Bedroom Beginner"), (3000, "Open Mic Regular"), (9000, "Local Favourite"),
        (18000, "Headliner"), (27000, "Legend"),
    ]

    var xp: Int { levels.reduce(0) { $0 + (stars[$1.id] ?? 0) } * 100 }

    /// Three stars on every stage of this course.
    var maxXP: Int { levels.count * 3 * 100 }

    /// The master title takes every stage cleared on a real instrument. The touch
    /// fretboard is good practice, but it cannot prove you can play.
    var isMaster: Bool { !levels.isEmpty && levels.allSatisfy(clearedForReal) }

    var rank: String {
        if isMaster { return track.masterTitle }
        return Self.ranks.last { xp >= $0.xp }?.title ?? Self.ranks[0].title
    }
    var nextRank: (xp: Int, title: String)? { Self.ranks.first { xp < $0.xp } }

    // MARK: Daily streak

    /// Whole days since you last played, or nil if you never have.
    private var daysSincePractice: Int? {
        lastPracticeDay.flatMap {
            Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: $0),
                                            to: Calendar.current.startOfDay(for: .now)).day
        }
    }

    /// The streak as it stands now. It survives until the end of the day after you
    /// last played, plus one more day for each streak freeze you have.
    var currentStreak: Int {
        guard let days = daysSincePractice else { return 0 }
        return days - 1 <= streakFreezes ? streak : 0
    }

    /// Freezes that would be used up if you played today, to cover the days you missed.
    var freezesNeededToday: Int { max(0, (daysSincePractice ?? 0) - 1) }

    var practicedToday: Bool { lastPracticeDay.map(Calendar.current.isDateInToday) ?? false }

    /// What playing today did to the streak.
    struct StreakUpdate: Equatable {
        let streak: Int
        let freezesUsed: Int
        let earnedFreeze: Bool
        var isMilestone: Bool { GameState.milestones.contains(streak) }
    }

    /// Counts today towards the streak, spending freezes on any missed days.
    /// Returns what changed the first time it is called on a day, and nil after that.
    @discardableResult
    func markPracticed() -> StreakUpdate? {
        guard !practicedToday else { return nil }
        let alive = currentStreak > 0
        let used = alive ? freezesNeededToday : 0
        streakFreezes -= used
        streak = alive ? streak + 1 : 1
        lastPracticeDay = Calendar.current.startOfDay(for: .now)
        practiceDays.insert(TimingDay.key(for: .now))
        let earned = streak.isMultiple(of: 7) && streakFreezes < Self.maxFreezes
        if earned { streakFreezes += 1 }
        return StreakUpdate(streak: streak, freezesUsed: used, earnedFreeze: earned)
    }

    // MARK: Timing

    /// Adds a timed stage's note offsets (in seconds, negative = early) to today's record.
    func recordTiming(_ offsets: [Double]) {
        guard !offsets.isEmpty else { return }
        let key = TimingDay.key(for: .now)
        var day = timing[key] ?? TimingDay()
        for offset in offsets { day.add(offset) }
        timing[key] = day
        // Two weeks is plenty for a weekly trend.
        let cutoff = TimingDay.key(for: Calendar.current.date(byAdding: .day, value: -14, to: .now) ?? .now)
        timing = timing.filter { $0.key >= cutoff }
    }

    /// The last seven days, oldest first, with nil for days you did not play a timed stage.
    var timingWeek: [(day: Date, record: TimingDay?)] {
        let today = Calendar.current.startOfDay(for: .now)
        return (0..<7).reversed().compactMap { back in
            Calendar.current.date(byAdding: .day, value: -back, to: today).map { ($0, timing[TimingDay.key(for: $0)]) }
        }
    }

    // MARK: Tuning, capo and hands

    var instrument: Instrument { track.instrument }

    var tuning: AltTuning {
        get { tunings[instrument.name].flatMap(AltTuning.init) ?? .standard }
        set { tunings[instrument.name] = newValue.rawValue }
    }

    /// Bass players rarely use a capo, so it only applies to guitar and ukulele.
    var usesCapo: Bool { instrument != .bass }

    private func applyTuning() {
        Tuning.set(instrument, .standard, capo: usesCapo ? capo : 0)
    }

    /// Removes one of your stages here and, through iCloud, on your other devices.
    func deleteStage(_ stage: CustomStage) {
        deletedStages.insert(stage.id)
        customStages.removeAll { $0.id == stage.id }
    }

    // MARK: Saving

    private func save(_ stars: [Int: Int], _ key: String) {
        UserDefaults.standard.set(Dictionary(uniqueKeysWithValues: stars.map { (String($0.key), $0.value) }), forKey: key)
    }

    private static func loadStars(_ saved: [String: Any]?) -> [Int: Int] {
        Dictionary(uniqueKeysWithValues: (saved as? [String: Int] ?? [:]).compactMap { key, value in Int(key).map { ($0, value) } })
    }

    private func saveCodable<T: Encodable>(_ value: T, _ key: String) {
        UserDefaults.standard.set(try? JSONEncoder().encode(value), forKey: key)
    }

    private static func loadCodable<T: Decodable>(_ data: Data?) -> T? {
        data.flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }

    // MARK: iCloud

    /// Sends progress to iCloud. Safe to call often: the store batches its uploads.
    private func push() {
        #if SUBMISSION
        return
        #endif
        guard !isMerging else { return }
        cloud.set(Dictionary(uniqueKeysWithValues: stars.map { (String($0.key), $0.value) }), forKey: "stars")
        cloud.set(Dictionary(uniqueKeysWithValues: micStars.map { (String($0.key), $0.value) }), forKey: "micStars")
        cloud.set(Array(ownedThemes), forKey: "ownedThemes")
        cloud.set(Array(ownedSkins), forKey: "ownedSkins")
        cloud.set(Int64(streak), forKey: "streak")
        cloud.set(Int64(streakFreezes), forKey: "streakFreezes")
        cloud.set(lastPracticeDay?.timeIntervalSince1970 ?? 0, forKey: "lastPracticeDay")
        cloud.set(try? JSONEncoder().encode(customStages), forKey: "customStages")
        cloud.set(Array(deletedStages), forKey: "deletedStages")
        cloud.set(Array(practiceDays), forKey: "practiceDays")
        cloud.set(trainerGoals.map { Int64($0) }, forKey: "trainerGoals")
        cloud.set(pricesPaid, forKey: "pricesPaid")
        cloud.set(placedTier, forKey: "placedTier")
    }

    /// Merges what another device saved. Nothing is ever lost: the best stars win,
    /// purchases and stages add up, and the streak from the most recent practice day wins.
    private func pull() {
        isMerging = true
        let remoteStars = Self.loadStars(cloud.dictionary(forKey: "stars"))
        let mergedStars = stars.merging(remoteStars, uniquingKeysWith: max)
        if mergedStars != stars { stars = mergedStars }
        let mergedMic = micStars.merging(Self.loadStars(cloud.dictionary(forKey: "micStars")), uniquingKeysWith: max)
        if mergedMic != micStars { micStars = mergedMic }
        let themes = ownedThemes.union(cloud.array(forKey: "ownedThemes") as? [String] ?? [])
        if themes != ownedThemes { ownedThemes = themes }
        let skins = ownedSkins.union(cloud.array(forKey: "ownedSkins") as? [String] ?? [])
        if skins != ownedSkins { ownedSkins = skins }

        let remoteDay = cloud.double(forKey: "lastPracticeDay")
        if remoteDay > 0 {
            let remote = Date(timeIntervalSince1970: remoteDay)
            let remoteStreak = Int(cloud.longLong(forKey: "streak"))
            if lastPracticeDay.map({ remote > $0 }) ?? true {
                lastPracticeDay = remote
                streak = remoteStreak
                streakFreezes = min(Self.maxFreezes, Int(cloud.longLong(forKey: "streakFreezes")))
            } else if remote == lastPracticeDay, remoteStreak > streak {
                streak = remoteStreak
            }
        }

        let days = practiceDays.union(cloud.array(forKey: "practiceDays") as? [String] ?? [])
        if days != practiceDays { practiceDays = days }
        let goals = trainerGoals.union((cloud.array(forKey: "trainerGoals") as? [Int64] ?? []).map { Int($0) })
        if goals != trainerGoals { trainerGoals = goals }
        // The higher price wins, so a merge can never hand out coins.
        let paid = pricesPaid.merging(cloud.dictionary(forKey: "pricesPaid") as? [String: Int] ?? [:], uniquingKeysWith: max)
        if paid != pricesPaid { pricesPaid = paid }
        let placed = placedTier.merging(cloud.dictionary(forKey: "placedTier") as? [String: Int] ?? [:], uniquingKeysWith: max)
        if placed != placedTier { placedTier = placed }
        let deleted = deletedStages.union(cloud.array(forKey: "deletedStages") as? [String] ?? [])
        if deleted != deletedStages { deletedStages = deleted }
        let remoteStages: [CustomStage] = Self.loadCodable(cloud.data(forKey: "customStages")) ?? []
        let known = Set(customStages.map(\.id))
        let merged = (customStages + remoteStages.filter { !known.contains($0.id) }).filter { !deleted.contains($0.id) }
        if merged != customStages { customStages = merged }
        isMerging = false
        push()
    }
}

/// How early or late the notes of timed stages landed on one day.
struct TimingDay: Codable, Equatable {
    var total = 0.0      // sum of offsets, in seconds; negative means early
    var spread = 0.0     // sum of how far each note was from the beat, either way
    var count = 0

    mutating func add(_ offset: Double) {
        total += offset
        spread += abs(offset)
        count += 1
    }

    /// The average lean in milliseconds: negative rushes, positive drags.
    var leanMilliseconds: Int { count == 0 ? 0 : Int((total / Double(count) * 1000).rounded()) }
    /// The average distance from the beat in milliseconds.
    var spreadMilliseconds: Int { count == 0 ? 0 : Int((spread / Double(count) * 1000).rounded()) }

    static func key(for date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// "You rush by 40 ms", "You drag by 25 ms" or "Right on the beat".
    static func describe(lean: Int) -> String {
        if abs(lean) < 12 { return "Right on the beat" }
        return lean < 0 ? "You rush by \(-lean) ms" : "You drag by \(lean) ms"
    }
}
