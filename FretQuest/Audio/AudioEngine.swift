import AVFoundation
import QuartzCore
import Observation

enum MicStatus {
    case off, listening, denied, unavailable
}

/// Owns all sound: the synth guitar going out, and the microphone coming in.
/// Everything runs on the device. Nothing is recorded to disk or sent anywhere.
@Observable
final class AudioEngine {
    let synth = StringSynth(sampleRate: 44_100)

    private(set) var micStatus = MicStatus.off
    private(set) var lastFrame = AnalysisFrame()

    /// Called on the main thread for every slice of microphone audio.
    @ObservationIgnored var onFrame: ((AnalysisFrame) -> Void)?

    @ObservationIgnored private let output = AVAudioEngine()
    @ObservationIgnored private let input = AVAudioEngine()
    @ObservationIgnored private let source: AVAudioSourceNode
    @ObservationIgnored private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
    @ObservationIgnored private var isWired = false

    init() {
        let synth = self.synth
        source = AVAudioSourceNode(format: format) { _, _, frameCount, bufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(bufferList)
            if let samples = buffers[0].mData?.assumingMemoryBound(to: Float.self) {
                synth.render(samples, frames: Int(frameCount))
            }
            return noErr
        }

        // The system resets the engine when headphones are plugged in or the mic starts.
        NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: output, queue: .main
        ) { [weak self] _ in
            self?.start()
        }
    }

    func start() {
        guard !output.isRunning else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            // Build the audio graph only once the session is ready for it.
            if !isWired {
                output.attach(source)
                output.connect(source, to: output.mainMixerNode, format: format)
                isWired = true
            }
            try output.start()
        } catch {
            print("Audio could not start: \(error)")
        }
    }

    // MARK: Microphone

    /// Asks for permission if needed, then starts listening. Check `micStatus` afterwards.
    func startMic() async {
        guard micStatus != .listening else { return }
        guard await AVAudioApplication.requestRecordPermission() else {
            micStatus = .denied
            return
        }

        let node = input.inputNode
        let format = node.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            micStatus = .unavailable
            return
        }

        let detector = PitchDetector(sampleRate: Float(format.sampleRate))
        node.removeTap(onBus: 0)
        node.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, when in
            guard let samples = buffer.floatChannelData?[0] else { return }
            // Stamp every slice with when it was captured, not when it reached
            // the app, so playing on the beat can be judged fairly.
            let captured = when.isHostTimeValid ? AVAudioTime.seconds(forHostTime: when.hostTime) : CACurrentMediaTime()
            detector.process(samples, count: Int(buffer.frameLength), startTime: captured) { frame in
                DispatchQueue.main.async {
                    self?.lastFrame = frame
                    self?.onFrame?(frame)
                }
            }
        }

        do {
            input.prepare()
            try input.start()
            micStatus = .listening
        } catch {
            node.removeTap(onBus: 0)
            micStatus = .unavailable
        }
    }

    func stopMic() {
        guard micStatus == .listening else {
            micStatus = .off
            return
        }
        input.inputNode.removeTap(onBus: 0)
        input.stop()
        micStatus = .off
        lastFrame = AnalysisFrame()
    }

    // MARK: Playing

    func strum(_ chord: Chord, after delay: Double = 0, up: Bool = false) {
        for (i, position) in (up ? chord.positions.reversed() : chord.positions).enumerated() {
            synth.pluck(position, after: delay + Double(i) * 0.025, velocity: 0.9)
        }
    }

    func play(_ step: Step, after delay: Double = 0) {
        switch step {
        case .note(let position): synth.pluck(position, after: delay)
        case .chord(let chord): strum(chord, after: delay)
        }
    }

    func play(_ positions: [FretPos], gap: Double = 0.4) {
        for (i, position) in positions.enumerated() {
            synth.pluck(position, after: Double(i) * gap)
        }
    }

    /// How long a sound takes to leave the speaker after it is scheduled.
    var outputDelay: Double {
        let session = AVAudioSession.sharedInstance()
        return session.outputLatency + session.ioBufferDuration
    }

    /// Clicks once per beat: an accented count-in, then one click for every beat of the stage.
    func startMetronome(secondsPerBeat: Double, countIn: Double, beats: Double) {
        for beat in 0..<Int(countIn + beats.rounded(.up)) {
            synth.click(after: Double(beat) * secondsPerBeat, accent: Double(beat) < countIn)
        }
    }

    /// A rising E major arpeggio for clearing a stage.
    func fanfare() {
        let notes = [FretPos(string: 2, fret: 2), FretPos(string: 3, fret: 1),
                     FretPos(string: 4, fret: 0), FretPos(string: 5, fret: 0), FretPos(string: 5, fret: 4)]
        for (i, note) in notes.enumerated() {
            synth.pluck(note, after: 0.15 + Double(i) * 0.09)
        }
    }
}
