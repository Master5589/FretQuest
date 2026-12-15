import AVFoundation
import QuartzCore
import Observation

enum MicStatus {
    case off, listening, denied, unavailable
}

/// Why the practice amp could not start.
enum AmpProblem {
    case needsHeadphones, noMicrophone
}

/// Owns all sound: the synth guitar going out, and the microphone coming in.
/// Everything runs on the device. Nothing is recorded to disk or sent anywhere.
@Observable
final class AudioEngine {
    let synth = StringSynth(sampleRate: 44_100)

    private(set) var micStatus = MicStatus.off
    /// True when the sound could not start (another app holding the audio, say). Stages say so.
    private(set) var soundFailed = false
    private(set) var lastFrame = AnalysisFrame()

    /// Called on the main thread for every slice of microphone audio.
    @ObservationIgnored var onFrame: ((AnalysisFrame) -> Void)?

    @ObservationIgnored private let output = AVAudioEngine()
    @ObservationIgnored private let input = AVAudioEngine()
    @ObservationIgnored private let source: AVAudioSourceNode
    @ObservationIgnored private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
    @ObservationIgnored private var isWired = false
    /// True from `startMic` until `stopMic`, even while an interruption has the mic stopped.
    @ObservationIgnored private var wantsMic = false

    /// The X-ray screen turns this on to see YIN's working. Off in normal play.
    @ObservationIgnored var showsWorking = false {
        didSet { detector?.showsWorking = showsWorking }
    }
    @ObservationIgnored private var detector: PitchDetector?

    /// Notes the analysis should check closely, set from the main thread, read on the audio thread.
    @ObservationIgnored private let watchLock = AudioLock()
    @ObservationIgnored private var watched: Set<Int> = []

    /// The practice amp: your own instrument, through the pedals, into your headphones.
    private(set) var ampOn = false
    @ObservationIgnored private let amp = LiveAmp(sampleRate: 44_100)
    @ObservationIgnored private var ampNodes: (sink: AVAudioSinkNode, source: AVAudioSourceNode)?

    init() {
        let synth = self.synth
        source = AVAudioSourceNode(format: format) { _, _, frameCount, bufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(bufferList)
            if let samples = buffers[0].mData?.assumingMemoryBound(to: Float.self) {
                synth.render(samples, frames: Int(frameCount))
            }
            return noErr
        }

        // The system stops and resets both engines when headphones are plugged in,
        // the session category changes, or the input route changes.
        let center = NotificationCenter.default
        for engine in [output, input] {
            center.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
                self?.start()
            }
        }
        // Pulling out the headphones would turn the practice amp into a feedback howl.
        center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self, ampOn, !soundCantReachInput else { return }
            stopAmp()
        }
        // A phone call or alarm stops both engines; pick up again when it is over.
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            guard let self,
                  let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            switch type {
            case .began:
                if micStatus == .listening { micStatus = .off }
            case .ended:
                let options = (note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt)
                    .map { AVAudioSession.InterruptionOptions(rawValue: $0) } ?? []
                // Without shouldResume, wait until the app comes back to the front.
                if options.contains(.shouldResume) { start() }
            @unknown default:
                break
            }
        }
    }

    /// Starts the speaker side if it is stopped, and the mic again if a stage still wants it.
    func start() {
        if !output.isRunning {
            do {
                try activateSession()
                // Build the audio graph only once the session is ready for it.
                if !isWired {
                    output.attach(source)
                    output.connect(source, to: output.mainMixerNode, format: format)
                    isWired = true
                }
                try output.start()
                soundFailed = false
            } catch {
                // Shown on screen, so a dead audio engine never fails silently.
                soundFailed = true
            }
        }
        if wantsMic, !input.isRunning { listen() }
    }

    /// Playback only, mixed with the player's own music, until the mic is needed.
    /// With the mic on, A2DP keeps Bluetooth headphones on high-quality output
    /// (the mic itself is then the phone's).
    private func activateSession() throws {
        let session = AVAudioSession.sharedInstance()
        if wantsMic {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothA2DP])
            // iOS mutes haptics while an app records unless it opts in. Without this, the
            // "feel the beat" tap would go silent in exactly the mic stages it exists for.
            try session.setAllowHapticsAndSystemSoundsDuringRecording(true)
        } else {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        }
        try session.setActive(true)
    }

    // MARK: Microphone

    /// Asks for permission if needed, then starts listening. Check `micStatus` afterwards.
    @MainActor
    func startMic() async {
        guard micStatus != .listening else { return }
        guard await AVAudioApplication.requestRecordPermission() else {
            micStatus = .denied
            return
        }

        wantsMic = true
        do {
            try activateSession()
        } catch {
            wantsMic = false
            micStatus = .unavailable
            return
        }
        listen()
    }

    /// (Re)installs the tap with the current input format and starts the input engine.
    private func listen() {
        let node = input.inputNode
        let format = node.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            micStatus = .unavailable
            return
        }

        // Down to a little below the lowest open string of whatever is being played: a bass reaches 41 Hz.
        let detector = PitchDetector(sampleRate: Float(format.sampleRate), lowestMidi: (Tuning.open.min() ?? 40) - 2)
        detector.showsWorking = showsWorking
        self.detector = detector
        node.removeTap(onBus: 0)
        node.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, when in
            guard let samples = buffer.floatChannelData?[0] else { return }
            // Stamp every slice with when it was captured, not when it reached
            // the app, so playing on the beat can be judged fairly.
            let captured = when.isHostTimeValid ? AVAudioTime.seconds(forHostTime: when.hostTime) : CACurrentMediaTime()
            detector.process(samples, count: Int(buffer.frameLength), startTime: captured) { analysed in
                // The expensive per-note checks happen here, on the audio thread, not the main one.
                var frame = analysed
                if let self { frame.prepare(self.watchedNotes()) }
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
        if ampOn { stopAmp() }
        if micStatus == .listening || input.isRunning {
            input.inputNode.removeTap(onBus: 0)
            input.stop()
            lastFrame = AnalysisFrame()
        }
        micStatus = .off
        guard wantsMic else { return }
        wantsMic = false
        // Back to playback only, so the player's music can carry on.
        try? activateSession()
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

    /// True when sound goes to headphones or earbuds, so the microphone cannot hear it.
    /// True when what the app plays cannot reach what it listens to: sound goes to headphones,
    /// or the instrument comes in by cable through an iRig or a USB audio interface, which
    /// cannot hear the speaker at all. Then clicks, drums and the practice amp are safe.
    var soundCantReachInput: Bool {
        let route = AVAudioSession.sharedInstance().currentRoute
        let privateOut: [AVAudioSession.Port] = [.headphones, .bluetoothA2DP, .bluetoothLE, .bluetoothHFP]
        let cableIn: [AVAudioSession.Port] = [.usbAudio, .lineIn]
        return route.outputs.contains { privateOut.contains($0.portType) }
            || route.inputs.contains { cableIn.contains($0.portType) }
    }

    private func watchedNotes() -> Set<Int> {
        watchLock.lock(); defer { watchLock.unlock() }
        return watched
    }

    /// Tells the analysis which notes to check closely. Call when the note to play changes.
    func watch(_ notes: Set<Int>) {
        watchLock.lock(); watched = notes; watchLock.unlock()
    }

    // MARK: Practice amp

    /// Plays your own instrument back through the pedals, live, into your headphones.
    /// Refuses without headphones: through the speaker the mic would hear itself and howl.
    @MainActor
    func startAmp(_ pedals: PedalSettings) async -> AmpProblem? {
        guard soundCantReachInput else { return .needsHeadphones }
        await startMic()
        guard micStatus == .listening else { return .noMicrophone }
        amp.setPedals(pedals)
        guard ampNodes == nil else { ampOn = true; return nil }

        let node = input.inputNode
        let inFormat = node.outputFormat(forBus: 0)
        let mono = AVAudioFormat(standardFormatWithSampleRate: inFormat.sampleRate, channels: 1)!
        let amp = self.amp
        amp.reset(sampleRate: Float(inFormat.sampleRate))
        let sink = AVAudioSinkNode { _, frameCount, list in
            let buffers = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: list))
            if let samples = buffers[0].mData?.assumingMemoryBound(to: Float.self) {
                amp.write(samples, frames: Int(frameCount))
            }
            return noErr
        }
        let source = AVAudioSourceNode(format: mono) { _, _, frameCount, list in
            let buffers = UnsafeMutableAudioBufferListPointer(list)
            if let samples = buffers[0].mData?.assumingMemoryBound(to: Float.self) {
                amp.read(samples, frames: Int(frameCount))
            }
            return noErr
        }
        input.stop()
        // A short buffer keeps the delay between string and ear small.
        try? AVAudioSession.sharedInstance().setPreferredIOBufferDuration(0.005)
        input.attach(sink)
        input.attach(source)
        input.connect(node, to: sink, format: inFormat)
        input.connect(source, to: input.mainMixerNode, format: mono)
        ampNodes = (sink, source)
        do {
            input.prepare()
            try input.start()
            ampOn = true
            return nil
        } catch {
            stopAmp()
            return .noMicrophone
        }
    }

    func setAmpPedals(_ pedals: PedalSettings) { amp.setPedals(pedals) }

    func stopAmp() {
        ampOn = false
        guard let nodes = ampNodes else { return }
        let wasRunning = input.isRunning
        input.stop()
        input.detach(nodes.sink)
        input.detach(nodes.source)
        ampNodes = nil
        try? AVAudioSession.sharedInstance().setPreferredIOBufferDuration(0.023)
        if wasRunning, wantsMic { try? input.start() }
    }

    /// How long a sound takes to leave the speaker after it is scheduled.
    var outputDelay: Double {
        let session = AVAudioSession.sharedInstance()
        return session.outputLatency + session.ioBufferDuration
    }

    /// A count-in of clicks, then a plain rock beat: kick on 1 and 3, snare on 2 and 4, hi-hat on every eighth.
    func startDrums(secondsPerBeat: Double, countIn: Double, beats: Double) {
        for beat in 0..<Int(countIn) {
            synth.click(after: Double(beat) * secondsPerBeat, accent: true)
        }
        for beat in 0..<Int(beats.rounded(.up)) {
            let at = (countIn + Double(beat)) * secondsPerBeat
            synth.drum(beat.isMultiple(of: 2) ? .kick : .snare, after: at)
            synth.drum(.hat, after: at)
            synth.drum(.hat, after: at + secondsPerBeat / 2)
        }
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
