import Foundation

/// Spots a new pluck or strum, even while older notes are still ringing.
/// The game uses it to tell a fresh attempt from an old sound, and the X-ray
/// screen shows which of its four tests fired.
struct AttackDetector {
    enum Test: String, CaseIterable {
        case louder = "Louder"                  // the sound got louder
        case brighter = "Brighter"              // it got brighter (and a little louder)
        case targetLouder = "Target louder"     // the part matching the target note got louder
        case patternBroke = "Pattern broke"     // a ringing string's steady repetition broke for a moment
    }

    // The quietest, dullest, faintest and steadiest the sound has been since the last reset.
    private var quietest = Float.infinity
    private var dullest = Float.infinity
    private var faintest = Float.infinity
    private var steadiest = Float.infinity

    mutating func reset() {
        quietest = .infinity; dullest = .infinity; faintest = .infinity; steadiest = .infinity
    }

    /// Which tests fire on this slice. `mismatch` is how unlike the target note the sound is
    /// (1 when there is no single target, as for a chord); `probe` is the mismatch watched for
    /// a broken pattern (for a chord, its lowest note).
    mutating func check(_ frame: AnalysisFrame, mismatch: Float, probe: Float) -> Set<Test> {
        var fired: Set<Test> = []
        // 1. The sound gets louder.
        if frame.level > quietest * 1.15 { fired.insert(.louder) }
        // 2. It gets brighter while also getting a little louder (an overdriven amp hides most
        //    of the change in loudness). The loudness part matters: a fading note slowly
        //    brightens as room noise takes over, and that drift alone is not a pluck.
        if frame.brightness > dullest * 1.25 && frame.level > quietest * 1.06 { fired.insert(.brighter) }
        // 3. The part of the sound that matches the target note gets louder.
        let targetPower = frame.level * frame.level * max(0, 1 - mismatch)
        if targetPower > max(faintest * 1.5, 1e-7) { fired.insert(.targetLouder) }
        // 4. The steady repeating pattern of a ringing string is broken for a moment.
        if probe > steadiest + 0.25 { fired.insert(.patternBroke) }

        quietest = min(quietest, frame.level)
        dullest = min(dullest, frame.brightness)
        faintest = min(faintest, targetPower)
        steadiest = min(steadiest, probe)
        return fired
    }
}
