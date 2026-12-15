import os

/// A lock that is safe to take on the real-time audio thread. Unlike NSLock, if the main
/// thread holds it when the audio thread asks, the main thread is boosted to finish quickly
/// (priority donation), so the audio thread is not left waiting behind lower-priority work.
final class AudioLock: @unchecked Sendable {
    private let pointer: os_unfair_lock_t

    init() {
        pointer = .allocate(capacity: 1)
        pointer.initialize(to: os_unfair_lock())
    }

    deinit {
        pointer.deinitialize(count: 1)
        pointer.deallocate()
    }

    func lock() { os_unfair_lock_lock(pointer) }
    func unlock() { os_unfair_lock_unlock(pointer) }
}
