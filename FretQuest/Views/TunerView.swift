import SwiftUI
import QuartzCore

/// A working tuner. It listens through the microphone, works out which string
/// you plucked, and shows how far it is from the right note.
struct TunerView: View {
    let accent: Color
    @Environment(AudioEngine.self) private var audio
    @Environment(GameState.self) private var game

    /// The strings being tuned. The tuner is the one place other tunings live:
    /// stages always use standard tuning, so their chord shapes stay true.
    private var open: [Int] { game.tuning.strings(for: game.instrument) }
    private var names: [String] { Tuning.names(for: open) }
    @State private var locked: Int?       // a string chosen by hand; nil means "whichever is nearest"
    @State private var heard: Float?      // the pitch being heard, as a fractional MIDI note
    @State private var heardAt = 0.0
    @State private var lastPitch: Float?  // the pitch in the slice before this one
    @State private var deafUntil = 0.0    // while the app plays a note itself, the tuner does not listen to it

    private static let inTune: Float = 6  // cents either side of the note that count as in tune
    private static let green = Color(red: 0.35, green: 0.95, blue: 0.50)
    private static let orange = Color(red: 1.0, green: 0.70, blue: 0.25)

    private var string: Int? {
        if let locked { return locked }
        guard let heard else { return nil }
        return open.indices.min { abs(Float(open[$0]) - heard) < abs(Float(open[$1]) - heard) }
    }

    /// How far the string is from its note, in hundredths of a half step.
    private var cents: Float? {
        guard let heard, let string else { return nil }
        return (heard - Float(open[string])) * 100
    }

    private var advice: (text: String, symbol: String, color: Color) {
        guard let cents else {
            switch audio.micStatus {
            case .listening: return ("Pluck one string", "waveform", .white)
            case .off: return ("Starting the microphone…", "mic", .white)
            case .denied: return ("The microphone is off. Allow it in Settings, or tap a string and tune by ear.", "mic.slash", .white)
            case .unavailable: return ("No microphone found. Tap a string and tune by ear.", "mic.slash", .white)
            }
        }
        if abs(cents) < Self.inTune { return ("In tune", "checkmark.circle.fill", Self.green) }
        return cents < 0 ? ("Too low. Tighten the peg.", "arrow.up.circle.fill", Self.orange)
                         : ("Too high. Loosen the peg.", "arrow.down.circle.fill", Self.orange)
    }

    var body: some View {
        // Sideways: the dial and what it hears on the left, the strings on the right.
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 8) {
                TunerMeter(cents: cents, inTune: Self.inTune)
                    .frame(height: 150)

                HStack(alignment: .center, spacing: 12) {
                    Text(string.map { Pitch.name(open[$0]) } ?? "–")
                        .font(.system(size: 58, weight: .heavy, design: .rounded))
                        .foregroundStyle(advice.color)
                        .frame(minWidth: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(string.map { "String \(open.count - $0) · \(names[$0])" } ?? "Listening")
                            .font(.game(.headline))
                        Text(cents.map(Self.amount) ?? " ")
                            .font(.game(.subheadline, weight: .semibold))
                            .monospacedDigit()
                    }
                    Spacer(minLength: 0)
                }

                Label(advice.text, systemImage: advice.symbol)
                    .font(.game(.headline))
                    .foregroundStyle(advice.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .card(padding: 14)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Tuner")
            .accessibilityValue((string.map { "\(names[$0]) string. " } ?? "") + (cents.map { Self.amount($0) + ". " } ?? "") + advice.text)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    ForEach(0..<open.count, id: \.self) { i in
                        Button {
                            locked = i
                            heard = nil
                            deafUntil = CACurrentMediaTime() + 2.5
                            // The open string itself: a capo does not change how a string is tuned.
                            audio.synth.pluck(midi: open[i], string: i)
                        } label: {
                            VStack(spacing: 1) {
                                Text(Pitch.name(open[i]))
                                    .font(.game(.title3))
                                Text("\(open.count - i)")
                                    .font(.game(.caption2, weight: .semibold))
                            }
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .background(string == i ? accent : .white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(.black.opacity(0.5), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("String \(open.count - i), \(names[i]). Plays the note and tunes this string.")
                        .accessibilityAddTraits(string == i ? .isSelected : [])
                    }
                    Button {
                        locked = nil
                    } label: {
                        Text("Auto")
                            .font(.game(.footnote))
                            .foregroundStyle(locked == nil ? .black : .white)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .background(locked == nil ? accent : .white.opacity(0.2), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Auto. Finds the string for you.")
                    .accessibilityAddTraits(locked == nil ? .isSelected : [])
                }
                if game.instrument.tunings.count > 1 {
                    @Bindable var game = game
                    Picker("Tuning", selection: $game.tuning) {
                        ForEach(game.instrument.tunings) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .tint(.white)
                    .font(.game(.footnote, weight: .semibold))
                    .onChange(of: game.tuning) { locked = nil }
                    if game.tuning != .standard {
                        Text("Stages are written for standard tuning. Tune back before you play them.")
                            .font(.game(.caption, weight: .semibold))
                            .foregroundStyle(.orange)
                    }
                }
                Text(locked == nil ? "Auto finds the string you pluck. Tap a string to hear its note."
                                   : "Tuning string \(open.count - (locked ?? 0)) only. Tap Auto to go back.")
                    .font(.game(.footnote, weight: .semibold))
            }
            .card(padding: 14)
        }
        .task { await audio.startMic() }
        .onDisappear { audio.stopMic() }
        .onChange(of: audio.lastFrame.time) { listen(audio.lastFrame) }
    }

    private func listen(_ frame: AnalysisFrame) {
        guard frame.time > deafUntil else { return }
        if let midi = steadyPitch(in: frame) {
            // Follow small movements smoothly, but jump straight to a new string.
            if let old = heard, abs(old - midi) < 0.6 { heard = old + (midi - old) * 0.4 } else { heard = midi }
            heardAt = frame.time
        } else if frame.time - heardAt > 1.2 {
            heard = nil
        }
    }

    /// A pitch worth showing: loud enough to be a plucked string, the same for
    /// two slices in a row (background noise jumps about), and near one of the strings.
    private func steadyPitch(in frame: AnalysisFrame) -> Float? {
        let previous = lastPitch
        lastPitch = frame.level > 0.006 ? frame.midi : nil
        guard let midi = lastPitch, let previous, abs(previous - midi) < 0.5 else { return nil }
        let nearest = locked.map { Float(open[$0]) } ?? open.map(Float.init).min { abs($0 - midi) < abs($1 - midi) }!
        return abs(midi - nearest) <= 4 ? midi : nil
    }

    private static func amount(_ cents: Float) -> String {
        let rounded = Int(cents.rounded())
        if rounded == 0 { return "Exactly on the note" }
        return "\(abs(rounded)) cents \(rounded < 0 ? "flat" : "sharp")"
    }
}

/// The dial: a needle that stands straight up when the string is in tune.
private struct TunerMeter: View {
    let cents: Float?
    let inTune: Float

    private static let sweep = 58.0   // degrees the needle swings either side for 50 cents

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let pivot = CGPoint(x: size.width / 2, y: size.height - 20)
            let radius = min(size.width / 2 - 30, size.height - 50)
            let good = cents.map { abs($0) < inTune } ?? false
            let angle = cents.map { Double(min(50, max(-50, $0))) / 50 * Self.sweep } ?? -Self.sweep

            ZStack {
                Canvas { context, _ in
                    face(&context, size: size, pivot: pivot, radius: radius, good: good)
                }
                // The needle.
                Path { path in
                    path.move(to: CGPoint(x: pivot.x - 3.5, y: pivot.y))
                    path.addLine(to: CGPoint(x: pivot.x, y: pivot.y - radius + 2))
                    path.addLine(to: CGPoint(x: pivot.x + 3.5, y: pivot.y))
                    path.closeSubpath()
                }
                .fill(cents == nil ? Color(white: 0.45) : good ? Color(red: 0.35, green: 0.95, blue: 0.50) : Color(red: 1.0, green: 0.45, blue: 0.30))
                .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.5, y: pivot.y / size.height))
                .animation(.easeOut(duration: 0.14), value: angle)

                Circle()
                    .fill(RadialGradient(colors: [.white, Color(white: 0.45)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: 10))
                    .overlay(Circle().strokeBorder(.black.opacity(0.7), lineWidth: 1))
                    .frame(width: 18, height: 18)
                    .position(pivot)
            }
        }
    }

    private func face(_ context: inout GraphicsContext, size: CGSize, pivot: CGPoint, radius: CGFloat, good: Bool) {
        let panel = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 16)
        context.fill(panel, with: .linearGradient(Gradient(colors: [Color(white: 0.13), Color(white: 0.04)]),
                                                  startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
        context.stroke(panel, with: .color(Color(white: 0.55)), lineWidth: 1.5)

        func point(_ cents: Double, _ r: CGFloat) -> CGPoint {
            let angle = (-90 + cents / 50 * Self.sweep) * .pi / 180
            return CGPoint(x: pivot.x + cos(angle) * r, y: pivot.y + sin(angle) * r)
        }

        // The green band in the middle is "in tune".
        var band = Path()
        band.addArc(center: pivot, radius: radius + 7, startAngle: .degrees(-90 - Double(inTune) / 50 * Self.sweep),
                    endAngle: .degrees(-90 + Double(inTune) / 50 * Self.sweep), clockwise: false)
        context.stroke(band, with: .color(Color(red: 0.35, green: 0.95, blue: 0.50).opacity(good ? 1 : 0.55)), lineWidth: 7)

        // A mark every 5 cents, longer every 10.
        for step in -10...10 {
            let value = Double(step) * 5
            let long = step.isMultiple(of: 2)
            var mark = Path()
            mark.move(to: point(value, radius - (step == 0 ? 20 : long ? 13 : 7)))
            mark.addLine(to: point(value, radius))
            context.stroke(mark, with: .color(step == 0 ? Color(red: 0.35, green: 0.95, blue: 0.50) : .white.opacity(long ? 1 : 0.6)),
                           style: StrokeStyle(lineWidth: step == 0 ? 3 : long ? 2 : 1.2, lineCap: .round))
        }
        for value in [-40.0, -20, 20, 40] {
            context.draw(Text("\(Int(abs(value)))").font(.system(size: 10, weight: .bold, design: .rounded)).foregroundColor(.white.opacity(0.75)),
                         at: point(value, radius - 24))
        }
        context.draw(Text("♭ LOW").font(.system(size: 12, weight: .heavy, design: .rounded)).foregroundColor(.white),
                     at: CGPoint(x: 38, y: size.height - 18))
        context.draw(Text("HIGH ♯").font(.system(size: 12, weight: .heavy, design: .rounded)).foregroundColor(.white),
                     at: CGPoint(x: size.width - 38, y: size.height - 18))
    }
}
