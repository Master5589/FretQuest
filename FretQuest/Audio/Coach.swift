import AVFoundation
import UIKit

/// Says what to play next, so a player can keep both hands on the instrument and,
/// with VoiceOver, play a whole stage without seeing the screen.
@MainActor
enum Coach {
    private static let voice = AVSpeechSynthesizer()

    /// What the next step is, in words: "Next: low E string, fret 3", or "Next: G chord".
    static func describe(_ step: Step?) -> String {
        switch step {
        case .note(let position): return "Next: \(position.spokenLocation)"
        case .chord(let chord): return "Next: \(chord.name) chord"
        case nil: return "That's the last one."
        }
    }

    /// A step was played right. VoiceOver users hear it; with the spoken coach on and
    /// headphones in, everyone does. Spoken aloud through a speaker, the mic would hear it.
    static func heard(next step: Step?, speaks: Bool) {
        say("Got it. " + describe(step), speaks: speaks)
    }

    static func say(_ text: String, speaks: Bool) {
        if UIAccessibility.isVoiceOverRunning {
            UIAccessibility.post(notification: .announcement, argument: text)
        } else if speaks {
            voice.stopSpeaking(at: .immediate)
            let utterance = AVSpeechUtterance(string: text)
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.1
            voice.speak(utterance)
        }
    }
}
