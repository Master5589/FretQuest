import Foundation
import Observation

/// Everything that is saved between launches: stars, coins, backgrounds and how you play.
@Observable
final class GameState {
    var stars: [Int: Int] {
        didSet {
            let saved = Dictionary(uniqueKeysWithValues: stars.map { (String($0.key), $0.value) })
            UserDefaults.standard.set(saved, forKey: "stars")
        }
    }
    var track: Track { didSet { UserDefaults.standard.set(track.rawValue, forKey: "track") } }
    var themeID: String { didSet { UserDefaults.standard.set(themeID, forKey: "theme") } }
    var inputMode: InputMode { didSet { UserDefaults.standard.set(inputMode.rawValue, forKey: "inputMode") } }
    var hasOnboarded: Bool { didSet { UserDefaults.standard.set(hasOnboarded, forKey: "hasOnboarded") } }
    /// Coins are earned by clearing stages and spent on backgrounds. They are not real money.
    var coins: Int { didSet { UserDefaults.standard.set(coins, forKey: "coins") } }
    var ownedThemes: Set<String> {
        didSet { UserDefaults.standard.set(Array(ownedThemes), forKey: "ownedThemes") }
    }

    var skinID: String { didSet { UserDefaults.standard.set(skinID, forKey: "skin") } }
    var ownedSkins: Set<String> {
        didSet { UserDefaults.standard.set(Array(ownedSkins), forKey: "ownedSkins") }
    }

    static let coinsPerStar = 5

    init() {
        let defaults = UserDefaults.standard
        let saved = defaults.dictionary(forKey: "stars") as? [String: Int] ?? [:]
        stars = Dictionary(uniqueKeysWithValues: saved.compactMap { key, value in Int(key).map { ($0, value) } })
        track = Track(rawValue: defaults.string(forKey: "track") ?? "") ?? .electric
        let theme = defaults.string(forKey: "theme") ?? Theme.all[0].id
        themeID = theme
        coins = defaults.integer(forKey: "coins")
        // The first background is free, and whichever one is already in use stays yours.
        ownedThemes = Set(defaults.stringArray(forKey: "ownedThemes") ?? []).union([Theme.all[0].id, theme])
        let skin = defaults.string(forKey: "skin") ?? GuitarSkin.all[0].id
        skinID = skin
        ownedSkins = Set(defaults.stringArray(forKey: "ownedSkins") ?? []).union([GuitarSkin.all[0].id, skin])
        inputMode = InputMode(rawValue: defaults.string(forKey: "inputMode") ?? "") ?? .touch
        hasOnboarded = defaults.bool(forKey: "hasOnboarded")
    }

    var theme: Theme { Theme.all.first { $0.id == themeID } ?? Theme.all[0] }

    /// Records a cleared stage and pays ten coins for each star you did not
    /// already have on it, so replaying only pays when you beat your best.
    /// Returns the coins earned.
    @discardableResult
    func record(level: Level, stars earned: Int) -> Int {
        let best = stars[level.id] ?? 0
        stars[level.id] = max(best, earned)
        let reward = max(0, earned - best) * Self.coinsPerStar
        coins += reward
        return reward
    }

    var skin: GuitarSkin { GuitarSkin.all.first { $0.id == skinID } ?? GuitarSkin.all[0] }

    func owns(_ theme: Theme) -> Bool { ownedThemes.contains(theme.id) }
    func owns(_ skin: GuitarSkin) -> Bool { ownedSkins.contains(skin.id) }

    /// Spends coins on a guitar skin and switches to it. Returns false if you cannot afford it.
    func buy(_ skin: GuitarSkin) -> Bool {
        guard !owns(skin), coins >= skin.price else { return false }
        coins -= skin.price
        ownedSkins.insert(skin.id)
        skinID = skin.id
        return true
    }

    /// Spends coins on a background and switches to it. Returns false if you cannot afford it.
    func buy(_ theme: Theme) -> Bool {
        guard !owns(theme), coins >= theme.price else { return false }
        coins -= theme.price
        ownedThemes.insert(theme.id)
        themeID = theme.id
        return true
    }

    /// The stages for the guitar you picked.
    var levels: [Level] { Level.all(for: track) }

    /// The first stage of this guitar's course that has no stars yet.
    var nextLevel: Level? { levels.first { (stars[$0.id] ?? 0) == 0 } }

    // MARK: XP and ranks (counted separately for each guitar)

    static let ranks: [(xp: Int, title: String)] = [
        (0, "Bedroom Beginner"), (3000, "Open Mic Regular"), (9000, "Local Favourite"),
        (18000, "Headliner"), (27000, "Guitar Legend"),
    ]

    var xp: Int { levels.reduce(0) { $0 + (stars[$1.id] ?? 0) } * 100 }

    /// Three stars on every stage of this guitar's course.
    var maxXP: Int { levels.count * 3 * 100 }

    /// Clearing every stage earns the master title for that guitar.
    var isMaster: Bool { !levels.isEmpty && levels.allSatisfy { (stars[$0.id] ?? 0) > 0 } }

    var rank: String {
        if isMaster { return "\(track.title) Guitar Master" }
        return Self.ranks.last { xp >= $0.xp }?.title ?? Self.ranks[0].title
    }
    var nextRank: (xp: Int, title: String)? { Self.ranks.first { xp < $0.xp } }
}
