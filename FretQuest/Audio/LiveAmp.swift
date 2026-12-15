import Foundation

/// The practice amp's insides: microphone audio goes in on one audio thread,
/// through the pedals, and out to the headphones on another. A short ring
/// buffer between them keeps the delay to a few milliseconds.
final class LiveAmp {
    private var chain: PedalChain
    private var pedals = PedalSettings()
    private let lock = AudioLock()
    private var ring = [Float](repeating: 0, count: 8192)
    private var writeAt = 0
    private var readAt = 0
    private var stored = 0
    /// More than this many samples waiting means the output fell behind: skip ahead so the delay stays short.
    private let most = 1024

    init(sampleRate: Float) { chain = PedalChain(sampleRate: sampleRate) }

    func reset(sampleRate: Float) {
        lock.lock(); defer { lock.unlock() }
        chain = PedalChain(sampleRate: sampleRate)
        writeAt = 0; readAt = 0; stored = 0
    }

    func setPedals(_ settings: PedalSettings) {
        lock.lock(); pedals = settings; lock.unlock()
    }

    /// Microphone side.
    func write(_ samples: UnsafePointer<Float>, frames: Int) {
        lock.lock(); defer { lock.unlock() }
        for i in 0..<frames {
            ring[writeAt] = samples[i]
            writeAt = (writeAt + 1) % ring.count
        }
        stored += frames
        if stored > most {
            readAt = (readAt + stored - most / 2) % ring.count
            stored = most / 2
        }
    }

    /// Headphone side. Plays silence until there is something to play.
    func read(_ out: UnsafeMutablePointer<Float>, frames: Int) {
        lock.lock(); defer { lock.unlock() }
        let ready = min(frames, stored)
        for i in 0..<ready {
            out[i] = ring[readAt]
            readAt = (readAt + 1) % ring.count
        }
        for i in ready..<frames { out[i] = 0 }
        stored -= ready
        chain.process(out, frames: frames, pedals)
    }
}
