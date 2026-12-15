import SwiftUI

/// The kinds of effect a pedal can be.
enum Effect: String, CaseIterable, Identifiable {
    case compressor, wah, overdrive, distortion, fuzz, chorus, tremolo, delay, reverb

    var id: String { rawValue }
    var name: String { rawValue.capitalized }

    /// The abbreviation a multi-effects display would show.
    var code: String {
        switch self {
        case .compressor: return "COMP"
        case .wah: return "WAH"
        case .overdrive: return "OD"
        case .distortion: return "DIST"
        case .fuzz: return "FUZZ"
        case .chorus: return "CHO"
        case .tremolo: return "TREM"
        case .delay: return "DLY"
        case .reverb: return "REV"
        }
    }

    var color: Color {
        switch self {
        case .compressor: return Color(red: 0.25, green: 0.50, blue: 0.85)
        case .wah: return Color(white: 0.25)
        case .overdrive: return Color(red: 0.25, green: 0.65, blue: 0.35)
        case .distortion: return Color(red: 0.95, green: 0.50, blue: 0.10)
        case .fuzz: return Color(red: 0.75, green: 0.15, blue: 0.20)
        case .chorus: return Color(red: 0.25, green: 0.70, blue: 0.80)
        case .tremolo: return Color(red: 0.55, green: 0.40, blue: 0.20)
        case .delay: return Color(red: 0.45, green: 0.30, blue: 0.75)
        case .reverb: return Color(red: 0.20, green: 0.35, blue: 0.60)
        }
    }

    var knobs: [String] {
        switch self {
        case .compressor: return ["Sustain"]
        case .wah: return ["Pedal"]
        case .overdrive: return ["Drive", "Tone"]
        case .distortion: return ["Gain", "Tone"]
        case .fuzz: return ["Fuzz", "Tone"]
        case .chorus: return ["Rate", "Depth"]
        case .tremolo: return ["Rate", "Depth"]
        case .delay: return ["Time", "Repeats", "Mix"]
        case .reverb: return ["Size", "Mix"]
        }
    }

    var startingKnobs: [Float] {
        switch self {
        case .compressor: return [0.5]
        case .wah: return [0.5]
        case .overdrive: return [0.5, 0.6]
        case .distortion: return [0.6, 0.5]
        case .fuzz: return [0.7, 0.5]
        case .chorus: return [0.3, 0.5]
        case .tremolo: return [0.5, 0.6]
        case .delay: return [0.4, 0.4, 0.4]
        case .reverb: return [0.5, 0.35]
        }
    }

    var what: String {
        switch self {
        case .compressor: return "Evens out your volume. Quiet notes come up, loud ones come down, and notes ring for longer."
        case .wah: return "A filter you sweep with your foot. Rock the pedal and the guitar seems to say \"wah\"."
        case .overdrive: return "Warm, gentle grit, like an amp turned up loud. It cleans up when you play softly."
        case .distortion: return "A thick, heavy crunch that sustains. The sound of hard rock and metal."
        case .fuzz: return "Buzzy, woolly and wild. The sound of 1960s psychedelic rock."
        case .chorus: return "Adds a copy of your sound that drifts a little out of tune, like two guitars at once."
        case .tremolo: return "Turns the volume up and down in a steady pulse."
        case .delay: return "Repeats what you play a moment later, like an echo. Time sets the gap, Repeats the number of echoes."
        case .reverb: return "Makes the guitar sound as if it is in a big room or hall."
        }
    }
}

/// One pedal on a board: which effect it is, whether it is switched on, and where its knobs are.
struct Pedal: Identifiable, Equatable {
    let effect: Effect
    var isOn: Bool
    var knobs: [Float]
    var id: String { effect.rawValue }

    init(_ effect: Effect, on: Bool = true) {
        self.effect = effect
        isOn = on
        knobs = effect.startingKnobs
    }
}

/// A set of pedals wired in order, guitar first.
struct Pedalboard: Identifiable, Equatable {
    let name: String
    let about: String
    let isMultiEffects: Bool
    var pedals: [Pedal]
    var id: String { name }

    /// What the audio engine needs to know: every switch and knob.
    var settings: PedalSettings {
        var s = PedalSettings()
        for pedal in pedals where pedal.isOn {
            let k = pedal.knobs
            switch pedal.effect {
            case .compressor: s.compressor = true; s.sustain = k[0]
            case .wah: s.wah = true; s.wahPosition = k[0]
            case .overdrive: s.overdrive = true; s.overdriveGain = k[0]; s.overdriveTone = k[1]
            case .distortion: s.distortion = true; s.distortionGain = k[0]; s.distortionTone = k[1]
            case .fuzz: s.fuzz = true; s.fuzzAmount = k[0]; s.fuzzTone = k[1]
            case .chorus: s.chorus = true; s.chorusRate = k[0]; s.chorusDepth = k[1]
            case .tremolo: s.tremolo = true; s.tremoloRate = k[0]; s.tremoloDepth = k[1]
            case .delay: s.delay = true; s.delayTime = k[0]; s.delayRepeats = k[1]; s.delayMix = k[2]
            case .reverb: s.reverb = true; s.reverbSize = k[0]; s.reverbMix = k[1]
            }
        }
        return s
    }

    static let all = [
        Pedalboard(name: "Blues Club", about: "A small board for warm, expressive playing: a little grit, a gentle pulse and some room around the notes.",
                   isMultiEffects: false,
                   pedals: [Pedal(.compressor), Pedal(.overdrive), Pedal(.tremolo, on: false), Pedal(.reverb)]),
        Pedalboard(name: "Classic Rock", about: "The stadium sound: a wah for solos, thick distortion, chorus for width and an echo behind the lead.",
                   isMultiEffects: false,
                   pedals: [Pedal(.wah, on: false), Pedal(.distortion), Pedal(.chorus, on: false), Pedal(.delay)]),
        Pedalboard(name: "Fuzz Garage", about: "Raw and psychedelic: a wah into a fuzz, with tremolo and echo to make it swirl.",
                   isMultiEffects: false,
                   pedals: [Pedal(.wah, on: false), Pedal(.fuzz), Pedal(.tremolo, on: false), Pedal(.delay, on: false)]),
        Pedalboard(name: "Ambient", about: "Clean and spacious: even notes, a shimmer of chorus, long echoes and a big hall.",
                   isMultiEffects: false,
                   pedals: [Pedal(.compressor), Pedal(.chorus), Pedal(.delay), Pedal(.reverb)]),
        Pedalboard(name: "Multi-Effects Unit", about: "One floor unit with every effect inside it, already wired in the right order. Switch blocks on and off to build a sound, called a patch.",
                   isMultiEffects: true,
                   pedals: [Pedal(.compressor, on: false), Pedal(.wah, on: false), Pedal(.overdrive), Pedal(.distortion, on: false),
                            Pedal(.fuzz, on: false), Pedal(.chorus, on: false), Pedal(.tremolo, on: false), Pedal(.delay), Pedal(.reverb)]),
    ]
}

/// A place to try pedalboards and hear what every pedal does, with a guitar beside them.
/// On an iPhone the screen turns sideways, so a whole board fits in one row.
struct PedalLabView: View {
    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @Environment(\.closeCover) private var close
    @State private var boards = Pedalboard.all
    @State private var index = 0
    @State private var selected = Effect.overdrive   // the pedal being explained
    @State private var showInfo = false
    @State private var ampNote: String?

    private var board: Pedalboard { boards[index] }

    var body: some View {
        ZStack {
            GeometryReader { geometry in
                let width = geometry.size.width - 16
                let wide = width >= 560
                let side = min(320, max(210, width * 0.30))
                VStack(spacing: 8) {
                    topBar
                    if wide {
                        // Sideways: the board on the left, the guitar and the explanation on the right.
                        HStack(spacing: 10) {
                            rig(width: width - side - 10)
                                .frame(maxWidth: .infinity)
                            VStack(spacing: 8) {
                                ScrollView { explanation }
                                    .panel()
                                MiniGuitar(accent: game.theme.accent)
                            }
                            .frame(width: side)
                        }
                        .frame(maxHeight: 420)
                        .frame(maxHeight: .infinity)
                    } else {
                        // A narrow window, such as an iPad split view: everything in one column.
                        ScrollView {
                            VStack(spacing: 12) {
                                rig(width: width)
                                explanation.panel()
                                MiniGuitar(accent: game.theme.accent)
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 8)
            }
        }
        .foregroundStyle(.white)
        .sheet(isPresented: $showInfo) {
            LabInfo(board: board, accent: game.theme.accent)
        }
        .onAppear {
            audio.synth.silence()
            audio.synth.setTone(.clean)
            audio.synth.setPedals(board.settings)
        }
        .onChange(of: boards) {
            audio.synth.setPedals(board.settings)
            audio.setAmpPedals(board.settings)
        }
        .onChange(of: index) {
            audio.synth.setPedals(board.settings)
            audio.setAmpPedals(board.settings)
            selected = (board.pedals.first(where: \.isOn) ?? board.pedals[0]).effect
        }
        .onDisappear {
            audio.synth.silence()
            audio.synth.setPedals(nil)
            audio.stopMic()
        }
        // The headphones came out: the amp turned itself off before it could howl.
        .onChange(of: audio.ampOn) { _, on in
            if !on, !audio.soundCantReachInput { ampNote = "Practice amp off: headphones unplugged." }
        }
        .safeAreaInset(edge: .bottom) {
            if let ampNote {
                Text(ampNote)
                    .font(.game(.footnote, weight: .semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.7), in: Capsule())
                    .padding(.bottom, 6)
                    .onTapGesture { self.ampNote = nil }
            }
        }
    }

    /// Plays your own guitar through this board, into your headphones.
    private var ampButton: some View {
        Button {
            if audio.ampOn {
                audio.stopMic()
                ampNote = nil
            } else {
                ampNote = nil
                Task {
                    switch await audio.startAmp(board.settings) {
                    case .needsHeadphones?:
                        ampNote = "Plug in headphones, or plug your guitar in through an iRig or USB interface, first. Through the speaker and mic, it would hear itself and howl."
                    case .noMicrophone?:
                        ampNote = "The microphone isn't available. You can allow it in Settings."
                    case nil:
                        ampNote = "Practice amp on. Play your guitar: you'll hear it through these pedals."
                    }
                }
            }
        } label: {
            Label(audio.ampOn ? "Amp on" : "Practice amp", systemImage: audio.ampOn ? "headphones.circle.fill" : "headphones")
                .font(.game(.subheadline))
                .foregroundStyle(audio.ampOn ? .black : .white)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(minHeight: 40)
                .background(audio.ampOn ? game.theme.accent : .white.opacity(0.22), in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.4), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Plays your real guitar through the pedals, live, into your headphones.")
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            roundButton("xmark", "Close") { close() }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(boards.indices, id: \.self) { i in
                        Button {
                            index = i
                        } label: {
                            Text(boards[i].name)
                                .font(.game(.subheadline))
                                .foregroundStyle(i == index ? .black : .white)
                                .lineLimit(1)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 40)
                                .background(i == index ? game.theme.accent : .white.opacity(0.22), in: Capsule())
                                .overlay(Capsule().strokeBorder(.white.opacity(0.4), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(i == index ? .isSelected : [])
                    }
                }
            }
            ampButton
            roundButton("questionmark", "About this board") { showInfo = true }
        }
    }

    private func roundButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .frame(width: 40, height: 40)
                .background(.white.opacity(0.2), in: Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.4), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// The board or the multi-effects unit. If the window is too narrow for it, it is shrunk to fit.
    @ViewBuilder
    private func rig(width: CGFloat) -> some View {
        let natural = board.isMultiEffects ? MultiEffectsUnit.minWidth : StompboxBoard.minWidth(pedals: board.pedals.count)
        if width >= natural {
            gear.frame(maxWidth: 640)
        } else {
            gear.frame(width: natural)
                .scaleEffect(width / natural)
                .frame(width: width)
        }
    }

    @ViewBuilder
    private var gear: some View {
        if board.isMultiEffects {
            MultiEffectsUnit(board: $boards[index], selected: $selected)
        } else {
            StompboxBoard(board: $boards[index], selected: $selected)
        }
    }

    /// What the chosen pedal does, and the order the sound travels in.
    private var explanation: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 7) {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(selected.color)
                    .frame(width: 12, height: 18)
                    .overlay(RoundedRectangle(cornerRadius: 3, style: .continuous).strokeBorder(.white, lineWidth: 1))
                    .accessibilityHidden(true)
                Text(selected.name)
                    .font(.game(.headline))
            }
            Text(selected.what)
                .font(.game(.footnote, weight: .medium))
                .fixedSize(horizontal: false, vertical: true)
            Text((["Guitar"] + board.pedals.filter(\.isOn).map(\.effect.name) + ["Amp"]).joined(separator: " → "))
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private extension View {
    /// A small dark panel that keeps white text readable on every background.
    func panel() -> some View {
        padding(10)
            .background(.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.3), lineWidth: 1))
    }
}

/// What the board is, how to use it, and what each piece of it is for.
private struct LabInfo: View {
    let board: Pedalboard
    let accent: Color
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(board.about)
                        .font(.game(.body, weight: .medium))
                    Text("Drag a knob to turn it. Press a footswitch to turn an effect on or off. Tap an effect's name to read about it. The guitar plugs in on the right and the amp on the left, because a pedal's input is on its right side.")
                        .font(.game(.subheadline, weight: .medium))
                    if board.isMultiEffects {
                        ComponentList(title: "What is on a multi-effects unit", items: [
                            ("Effect blocks", "Each block is one effect, like a single pedal. They are already wired in a good order."),
                            ("Footswitches", "Turn a block on or off with your foot."),
                            ("Knobs", "Shape the block that is selected."),
                            ("Display", "Shows the patch: which blocks are on."),
                            ("Expression pedal", "A rocking pedal that changes one thing as you play, usually wah or volume."),
                            ("Sockets", "Input for the guitar, two outputs for stereo, headphones for quiet practice, and power."),
                        ], accent: accent)
                    } else {
                        ComponentList(title: "What is on a pedalboard", items: [
                            ("Pedals", "Each one does one job. Step on its footswitch to turn it on. A light shows when it is on."),
                            ("Knobs", "Set how strong the effect is."),
                            ("Patch cables", "Short cables that join one pedal to the next. The order changes the sound."),
                            ("Power supply", "One box that powers every pedal, so none of them needs a battery."),
                            ("The board", "A frame the pedals are stuck to, often in a hard case, so the whole rig is easy to carry."),
                        ], accent: accent)
                    }
                }
                .padding(18)
            }
            .navigationTitle(board.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// A numbered list of the parts of a piece of gear.
private struct ComponentList: View {
    let title: String
    let items: [(String, String)]
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.game(.headline))
            ForEach(items.indices, id: \.self) { i in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(i + 1)")
                        .font(.game(.caption))
                        .foregroundStyle(.black)
                        .frame(width: 24, height: 24)
                        .background(accent, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(items[i].0)
                            .font(.game(.subheadline))
                        Text(items[i].1)
                            .font(.game(.footnote, weight: .medium))
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Hardware

private extension Effect {
    /// The colour of the printing on the pedal: black on bright paint, white on dark.
    var ink: Color {
        switch self {
        case .overdrive, .distortion, .chorus: return .black
        default: return .white
        }
    }

    var knobStyle: Knob.Style {
        switch self {
        case .overdrive, .distortion, .chorus, .wah: return .black
        case .fuzz, .tremolo, .reverb: return .cream
        case .compressor, .delay: return .chrome
        }
    }

    /// Some pedals are switched by a wide plate you tread on, others by a round metal button.
    var hasFootPlate: Bool { self == .compressor || self == .chorus || self == .delay }
}

/// A painted metal box: lit from above, with a bevelled edge and a hard shadow underneath.
private struct Enclosure: View {
    let color: Color
    var radius: CGFloat = 10

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        ZStack {
            shape.fill(color)
            shape.fill(LinearGradient(colors: [.white.opacity(0.26), .clear, .black.opacity(0.30)], startPoint: .top, endPoint: .bottom))
            // The flat top face sits inside a bevelled edge.
            shape.inset(by: 3)
                .strokeBorder(LinearGradient(colors: [.white.opacity(0.65), .black.opacity(0.40)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            shape.strokeBorder(.black.opacity(0.9), lineWidth: 1.2)
        }
        .shadow(color: .black.opacity(0.8), radius: 1, x: 0, y: 4)
    }
}

/// A cross-head screw.
private struct Screw: View {
    var body: some View {
        ZStack {
            Circle().fill(LinearGradient(colors: [.white, Color(white: 0.45)], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().strokeBorder(.black.opacity(0.85), lineWidth: 0.8)
            Rectangle().fill(.black.opacity(0.75)).frame(width: 5, height: 1).rotationEffect(.degrees(35))
            Rectangle().fill(.black.opacity(0.75)).frame(width: 5, height: 1).rotationEffect(.degrees(125))
        }
        .frame(width: 8, height: 8)
        .accessibilityHidden(true)
    }
}

/// The light that shows a pedal is on, in a metal bezel.
private struct LED: View {
    let isOn: Bool

    var body: some View {
        Circle()
            .fill(RadialGradient(colors: isOn ? [Color(red: 1.0, green: 0.60, blue: 0.50), Color(red: 1.0, green: 0.10, blue: 0.06)] : [Color(red: 0.45, green: 0.10, blue: 0.10), Color(red: 0.16, green: 0.02, blue: 0.02)],
                                 center: UnitPoint(x: 0.4, y: 0.35), startRadius: 0, endRadius: 3.5))
            .padding(2)
            .background(Circle().fill(LinearGradient(colors: [.white, Color(white: 0.45)], startPoint: .top, endPoint: .bottom)))
            .overlay(Circle().strokeBorder(.black.opacity(0.85), lineWidth: 0.8))
            .frame(width: 11, height: 11)
            .shadow(color: isOn ? .red : .clear, radius: 4)
            .accessibilityHidden(true)
    }
}

private struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for corner in 0..<6 {
            let angle = CGFloat(corner) * .pi / 3
            let point = CGPoint(x: rect.midX + cos(angle) * rect.width / 2, y: rect.midY + sin(angle) * rect.height / 2)
            if corner == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

/// A chrome footswitch: a washer, a six-sided nut, and the button itself.
private struct Footswitch: View {
    var size: CGFloat = 42

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.05))
                .overlay(Circle().strokeBorder(Color(white: 0.5), lineWidth: 1))
                .frame(width: size + 8, height: size + 8)
            Hexagon()
                .fill(AngularGradient(colors: [Color(white: 0.98), Color(white: 0.50), Color(white: 0.92), Color(white: 0.42),
                                               Color(white: 0.98), Color(white: 0.52), Color(white: 0.98)], center: .center))
                .overlay(Hexagon().stroke(.black.opacity(0.9), lineWidth: 1))
                .frame(width: size, height: size)
            Circle()
                .fill(RadialGradient(colors: [.white, Color(white: 0.55)], center: UnitPoint(x: 0.35, y: 0.3),
                                     startRadius: 1, endRadius: size * 0.42))
                .overlay(Circle().strokeBorder(.black.opacity(0.85), lineWidth: 1))
                .frame(width: size * 0.62, height: size * 0.62)
                .shadow(color: .black.opacity(0.7), radius: 0.5, y: 2)
        }
        .frame(width: size + 8, height: size + 8)
    }
}

/// A wide plate you tread on, with a rubber pad and the thumbscrew that opens the battery door.
private struct FootPlate: View {
    var body: some View {
        Canvas { context, size in
            let plate = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 6)
            context.fill(plate, with: .linearGradient(Gradient(colors: [Color(white: 0.30), Color(white: 0.10)]),
                                                      startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            context.stroke(Path(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 1.5, dy: 1.5), cornerRadius: 5),
                           with: .color(.white.opacity(0.35)), lineWidth: 0.8)
            context.stroke(plate, with: .color(.black), lineWidth: 1.2)

            let pad = CGRect(x: 6, y: 17, width: size.width - 12, height: size.height - 23)
            context.fill(Path(roundedRect: pad, cornerRadius: 4), with: .color(Color(white: 0.03)))
            var y = pad.minY + 4
            while y < pad.maxY - 2 {
                context.fill(Path(CGRect(x: pad.minX + 3, y: y, width: pad.width - 6, height: 1)), with: .color(.white.opacity(0.28)))
                y += 4
            }
            context.stroke(Path(roundedRect: pad, cornerRadius: 4), with: .color(Color(white: 0.45)), lineWidth: 0.8)

            let screw = CGRect(x: size.width / 2 - 5.5, y: 3, width: 11, height: 11)
            context.fill(Path(ellipseIn: screw), with: .linearGradient(Gradient(colors: [.white, Color(white: 0.45)]),
                                                                       startPoint: screw.origin, endPoint: CGPoint(x: screw.maxX, y: screw.maxY)))
            context.stroke(Path(ellipseIn: screw), with: .color(.black), lineWidth: 0.8)
            context.fill(Path(CGRect(x: screw.minX + 2, y: screw.midY - 0.6, width: screw.width - 4, height: 1.2)), with: .color(.black.opacity(0.8)))
        }
    }
}

/// A footswitch sinks a little under your finger.
private struct StompStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .brightness(configuration.isPressed ? -0.12 : 0)
            .animation(.spring(duration: 0.12), value: configuration.isPressed)
    }
}

/// A rotary knob. Drag up or right to turn it up, down or left to turn it down.
private struct Knob: View {
    enum Style { case black, cream, chrome }

    @Binding var value: Float
    let label: String
    let spoken: String
    var size: CGFloat = 40
    var style = Style.black
    var ink = Color.white            // the colour of the printed scale and label
    var onTouch: () -> Void = {}
    @State private var dragStart: Float?

    private var tones: (body: [Color], cap: [Color], notch: Color, pointer: Color) {
        switch style {
        case .black:
            return ([Color(white: 0.36), Color(white: 0.03)], [Color(white: 0.27), Color(white: 0.10)], .white.opacity(0.35), .white)
        case .cream:
            return ([.white, Color(red: 0.78, green: 0.70, blue: 0.52)],
                    [Color(red: 1.0, green: 0.97, blue: 0.88), Color(red: 0.90, green: 0.84, blue: 0.68)], .black.opacity(0.4), .black)
        case .chrome:
            return ([.white, Color(white: 0.42)], [.white, Color(white: 0.70)], .black.opacity(0.45), .black)
        }
    }

    var body: some View {
        VStack(spacing: 1) {
            Canvas { context, canvas in
                let centre = CGPoint(x: canvas.width / 2, y: canvas.height / 2)
                func spot(_ degrees: Double, _ distance: CGFloat) -> CGPoint {
                    let angle = degrees * .pi / 180
                    return CGPoint(x: centre.x + cos(angle) * distance, y: centre.y + sin(angle) * distance)
                }
                func line(_ degrees: Double, from: CGFloat, to: CGFloat) -> Path {
                    var path = Path()
                    path.move(to: spot(degrees, from)); path.addLine(to: spot(degrees, to))
                    return path
                }

                // The printed scale, from "off" at the lower left round to "full" at the lower right.
                for tick in 0...10 {
                    let lit = Float(tick) / 10 <= value + 0.001
                    context.stroke(line(-225 + 27 * Double(tick), from: size / 2 - 3.5, to: size / 2 - 0.6),
                                   with: .color(ink.opacity(lit ? 1 : 0.35)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                }

                let radius = size / 2 - 6
                let knob = Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2))
                context.fill(knob.offsetBy(dx: 0, dy: 2), with: .color(.black.opacity(0.65)))
                context.fill(knob, with: .linearGradient(Gradient(colors: tones.body), startPoint: spot(-135, radius), endPoint: spot(45, radius)))
                // Grip notches round the rim.
                for notch in 0..<18 {
                    context.stroke(line(Double(notch) * 20, from: radius - 2.6, to: radius - 0.4), with: .color(tones.notch), lineWidth: 0.8)
                }
                context.stroke(knob, with: .color(.black.opacity(0.9)), lineWidth: 1)

                let cap = radius * 0.62
                let top = Path(ellipseIn: CGRect(x: centre.x - cap, y: centre.y - cap, width: cap * 2, height: cap * 2))
                context.fill(top, with: .linearGradient(Gradient(colors: tones.cap), startPoint: spot(-135, cap), endPoint: spot(45, cap)))
                context.stroke(top, with: .color(.black.opacity(0.55)), lineWidth: 0.6)

                context.stroke(line(-225 + 270 * Double(value), from: radius * 0.12, to: radius - 1),
                               with: .color(tones.pointer), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
            .frame(width: size, height: size)
            Text(label.uppercased())
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .foregroundStyle(ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    if dragStart == nil { onTouch() }
                    let start = dragStart ?? value
                    dragStart = start
                    value = min(1, max(0, start + Float(drag.translation.width - drag.translation.height) / 120))
                }
                .onEnded { _ in dragStart = nil })
        .accessibilityElement()
        .accessibilityLabel(spoken)
        .accessibilityValue("\(Int((value * 100).rounded())) percent")
        .accessibilityAdjustableAction { direction in
            value = min(1, max(0, value + (direction == .increment ? 0.1 : -0.1)))
        }
    }
}

/// The rocking footplate of a wah or expression pedal. Drag toward the top to press the toe down.
private struct Treadle: View {
    @Binding var position: Float   // heel (0) to toe (1)

    var body: some View {
        GeometryReader { geometry in
            let height = geometry.size.height
            ZStack {
                Canvas { context, size in
                    let plate = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8)
                    context.fill(plate, with: .linearGradient(Gradient(colors: [Color(white: 0.30), Color(white: 0.06)]),
                                                              startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
                    // Rubber grip ribs.
                    var y: CGFloat = 17   // leaving room for the TOE and HEEL labels
                    while y < size.height - 19 {
                        let rib = CGRect(x: 7, y: y, width: size.width - 14, height: 4)
                        context.fill(Path(roundedRect: rib, cornerRadius: 2), with: .color(.black))
                        context.fill(Path(CGRect(x: rib.minX + 1.5, y: rib.minY, width: rib.width - 3, height: 1)), with: .color(.white.opacity(0.4)))
                        y += 8
                    }
                    context.stroke(Path(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 1.5, dy: 1.5), cornerRadius: 7),
                                   with: .color(.white.opacity(0.4)), lineWidth: 0.8)
                    context.stroke(plate, with: .color(.black), lineWidth: 1.2)
                }
                VStack {
                    Text("TOE")
                    Spacer()
                    Text("HEEL")
                }
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .padding(.vertical, 3)
            }
            // Tip the plate: toe down pushes the top edge away from you.
            .rotation3DEffect(.degrees(Double(position - 0.5) * 44), axis: (x: 1, y: 0, z: 0), perspective: 0.7)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        position = Float(min(1, max(0, 1 - drag.location.y / height)))
                    })
        }
        .accessibilityElement()
        .accessibilityLabel("Wah pedal position")
        .accessibilityValue("\(Int((position * 100).rounded())) percent toward the toe")
        .accessibilityAdjustableAction { direction in
            position = min(1, max(0, position + (direction == .increment ? 0.1 : -0.1)))
        }
    }
}

/// The picture printed on a pedal: what the effect does to a sound wave.
private struct Waveform: View {
    let effect: Effect
    let ink: Color

    var body: some View {
        Canvas { context, size in
            func trace(_ wave: (Double) -> Double) -> Path {
                var path = Path()
                for step in 0...160 {
                    let t = Double(step) / 160
                    let point = CGPoint(x: t * size.width, y: size.height / 2 - wave(t) * (size.height / 2 - 1))
                    if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                return path
            }
            let effect = effect
            let wave: (Double) -> Double = { Self.level(effect, at: $0) }
            if effect == .chorus {   // a second copy, slightly out of step
                context.stroke(trace { sin($0 * 4.3 * .pi + 0.6) * 0.8 }, with: .color(ink.opacity(0.55)), lineWidth: 1.2)
            }
            context.stroke(trace(wave), with: .color(ink), style: StrokeStyle(lineWidth: 1.3, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }

    /// The height of the printed wave, from -1 to 1, at a point `t` from 0 to 1 along it.
    private static func level(_ effect: Effect, at t: Double) -> Double {
        let slow = sin(t * 4 * Double.pi), fast = sin(t * 40 * Double.pi)
        switch effect {
        case .compressor:   // uneven at first, then even
            let wobble: Double = cos(t * 5 * Double.pi) * max(0, 1 - t * 1.6)
            return sin(t * 10 * Double.pi) * (0.62 + 0.38 * wobble)
        case .overdrive:    // rounded peaks
            return tanh(slow * 2.2) * 0.92
        case .distortion:   // peaks sliced flat
            return max(-0.55, min(0.55, slow * 1.6)) / 0.55 * 0.9
        case .fuzz:         // almost square
            return slow >= 0 ? 0.85 : -0.85
        case .tremolo:      // the volume pulsing
            return sin(t * 16 * Double.pi) * (0.55 + 0.45 * slow)
        case .delay:        // the note, then quieter echoes of it
            var total = 0.0
            for echo in 0..<3 {
                let distance: Double = (t - 0.14 - 0.33 * Double(echo)) / 0.05
                total += fast * 0.9 * pow(0.55, Double(echo)) * exp(-distance * distance)
            }
            return total
        case .reverb:       // the note, then a long tail
            return fast * 0.9 * (t < 0.12 ? 1 : exp(-(t - 0.12) * 4.5))
        case .chorus, .wah:
            return slow * 0.8
        }
    }
}

// MARK: - A board of single pedals

/// Where each pedal and the power supply sit on the board, so cables can be drawn between them.
private struct FramesKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Pedals in a row inside a flight case, wired right to left with patch cables.
private struct StompboxBoard: View {
    @Binding var board: Pedalboard
    @Binding var selected: Effect

    private static let gap: CGFloat = 18, edge: CGFloat = 20

    /// The narrowest the board can be before the pedals get too small to use.
    static func minWidth(pedals: Int) -> CGFloat { CGFloat(pedals) * 94 + CGFloat(pedals - 1) * gap + edge * 2 }

    var body: some View {
        VStack(spacing: 22) {
            PowerSupply(outlets: board.pedals.count)
                .anchorPreference(key: FramesKey.self, value: .bounds) { ["power": $0] }
            HStack(spacing: Self.gap) {
                // Right to left: the first pedal sits on the right, nearest the guitar.
                ForEach(board.pedals.indices.reversed(), id: \.self) { i in
                    Stompbox(pedal: $board.pedals[i], isSelected: selected == board.pedals[i].effect) { selected = board.pedals[i].effect }
                        .frame(maxWidth: 132)
                        .anchorPreference(key: FramesKey.self, value: .bounds) { [board.pedals[i].id: $0] }
                }
            }
        }
        .padding(.horizontal, Self.edge)
        .padding(.vertical, 16)
        .backgroundPreferenceValue(FramesKey.self) { anchors in
            GeometryReader { proxy in
                let frames = anchors.mapValues { proxy[$0] }
                let order = board.pedals.map(\.id)
                ZStack {
                    BoardSurface()
                    Canvas { context, size in
                        Cables.draw(in: &context, size: size, pedals: order.compactMap { frames[$0] }, power: frames["power"])
                    }
                }
                .accessibilityHidden(true)
            }
        }
    }
}

/// The inside of a flight case: aluminium edging, steel corners and a deck of dark rails.
private struct BoardSurface: View {
    var body: some View {
        Canvas { context, size in
            let outer = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 14)
            context.fill(outer, with: .linearGradient(
                Gradient(colors: [Color(white: 0.92), Color(white: 0.50), Color(white: 0.84), Color(white: 0.42)]),
                startPoint: .zero, endPoint: CGPoint(x: size.width, y: size.height)))

            let inner = CGRect(origin: .zero, size: size).insetBy(dx: 7, dy: 7)
            let deck = Path(roundedRect: inner, cornerRadius: 8)
            context.fill(deck, with: .color(Color(white: 0.03)))
            context.drawLayer { layer in
                layer.clip(to: deck)
                var y = inner.minY + 5
                while y < inner.maxY {
                    let rail = CGRect(x: inner.minX, y: y, width: inner.width, height: 30)
                    layer.fill(Path(rail), with: .linearGradient(
                        Gradient(colors: [Color(white: 0.24), Color(white: 0.12), Color(white: 0.16)]),
                        startPoint: rail.origin, endPoint: CGPoint(x: rail.minX, y: rail.maxY)))
                    layer.fill(Path(CGRect(x: inner.minX, y: y, width: inner.width, height: 1)), with: .color(.white.opacity(0.30)))
                    layer.fill(Path(CGRect(x: inner.minX, y: y + 29, width: inner.width, height: 1)), with: .color(.black))
                    y += 37
                }
                // The case wall throws a shadow onto the deck.
                layer.stroke(deck, with: .color(.black.opacity(0.55)), lineWidth: 8)
            }
            context.stroke(deck, with: .color(.black), lineWidth: 1.2)

            // Steel corner plates, each held by a rivet.
            context.drawLayer { layer in
                layer.clip(to: outer)
                for corner in [CGPoint.zero, CGPoint(x: size.width, y: 0), CGPoint(x: 0, y: size.height), CGPoint(x: size.width, y: size.height)] {
                    let plate = Path(ellipseIn: CGRect(x: corner.x - 22, y: corner.y - 22, width: 44, height: 44))
                    layer.fill(plate, with: .radialGradient(Gradient(colors: [.white, Color(white: 0.58)]), center: corner, startRadius: 2, endRadius: 22))
                    layer.stroke(plate, with: .color(.black.opacity(0.8)), lineWidth: 1)
                    let rivet = CGPoint(x: corner.x + (corner.x == 0 ? 9 : -9), y: corner.y + (corner.y == 0 ? 9 : -9))
                    layer.fill(Path(ellipseIn: CGRect(x: rivet.x - 2.5, y: rivet.y - 2.5, width: 5, height: 5)), with: .color(Color(white: 0.25)))
                }
            }
            context.stroke(outer, with: .color(.black), lineWidth: 1.2)
        }
    }
}

/// The box that powers every pedal on the board.
private struct PowerSupply: View {
    let outlets: Int

    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(Color(red: 0.30, green: 1.0, blue: 0.45))
                .overlay(Circle().strokeBorder(.black, lineWidth: 0.8))
                .frame(width: 8, height: 8)
                .shadow(color: .green, radius: 3)
            Text("POWER SUPPLY")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
            Spacer(minLength: 0)
            ForEach(0..<outlets, id: \.self) { _ in
                Circle()
                    .fill(.black)
                    .overlay(Circle().strokeBorder(Color(white: 0.7), lineWidth: 1.5))
                    .frame(width: 9, height: 9)
            }
            Text("9V DC")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .frame(height: 24)
        .frame(maxWidth: .infinity)
        .background(Enclosure(color: Color(white: 0.16), radius: 6))
        .accessibilityElement()
        .accessibilityLabel("Power supply, 9 volts to every pedal")
    }
}

/// Draws the wiring of a board: power leads, patch cables, the guitar cable and the amp cable.
private enum Cables {
    static func draw(in context: inout GraphicsContext, size: CGSize, pedals: [CGRect], power: CGRect?) {
        guard let first = pedals.first, let last = pedals.last else { return }
        func socketY(_ frame: CGRect) -> CGFloat { frame.minY + frame.height * Stompbox.socket }

        // Power: a thin red lead from the supply to the socket on top of each pedal.
        if let power {
            for frame in pedals {
                var lead = Path()
                lead.move(to: CGPoint(x: frame.midX, y: power.maxY - 2))
                lead.addLine(to: CGPoint(x: frame.midX, y: frame.minY))
                context.stroke(lead, with: .color(.black), style: StrokeStyle(lineWidth: 4.4, lineCap: .round))
                context.stroke(lead, with: .color(Color(red: 0.78, green: 0.13, blue: 0.13)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                let barrel = Path(roundedRect: CGRect(x: frame.midX - 4.5, y: frame.minY - 9, width: 9, height: 10), cornerRadius: 2)
                context.fill(barrel, with: .color(Color(white: 0.20)))
                context.stroke(barrel, with: .color(.black), lineWidth: 0.8)
            }
        }

        // Patch cables: a short loop out of the left side of one pedal and into the right side of the next.
        for (pedal, next) in zip(pedals, pedals.dropFirst()) {
            let a = CGPoint(x: pedal.minX - 4.5, y: socketY(pedal))
            let b = CGPoint(x: next.maxX + 4.5, y: socketY(next))
            var path = Path()
            path.move(to: CGPoint(x: a.x, y: a.y + 5))
            path.addCurve(to: CGPoint(x: b.x, y: b.y + 5), control1: CGPoint(x: a.x + 5, y: a.y + 42), control2: CGPoint(x: b.x - 5, y: b.y + 42))
            cable(path, color: Color(white: 0.62), in: &context)
            plug(at: a, in: &context)
            plug(at: b, in: &context)
        }

        // The guitar cable arrives from the right; the amp cable leaves to the left.
        let braid = Color(red: 0.93, green: 0.68, blue: 0.22)
        let input = CGPoint(x: first.maxX + 4.5, y: socketY(first))
        var fromGuitar = Path()
        fromGuitar.move(to: CGPoint(x: size.width + 4, y: input.y + 60))
        fromGuitar.addCurve(to: CGPoint(x: input.x, y: input.y + 5), control1: CGPoint(x: input.x + 4, y: input.y + 60), control2: CGPoint(x: input.x, y: input.y + 30))
        cable(fromGuitar, color: braid, in: &context)
        plug(at: input, in: &context)

        let output = CGPoint(x: last.minX - 4.5, y: socketY(last))
        var toAmp = Path()
        toAmp.move(to: CGPoint(x: -4, y: output.y + 60))
        toAmp.addCurve(to: CGPoint(x: output.x, y: output.y + 5), control1: CGPoint(x: output.x - 4, y: output.y + 60), control2: CGPoint(x: output.x, y: output.y + 30))
        cable(toAmp, color: braid, in: &context)
        plug(at: output, in: &context)
    }

    private static func cable(_ path: Path, color: Color, in context: inout GraphicsContext) {
        context.stroke(path, with: .color(.black), style: StrokeStyle(lineWidth: 5.4, lineCap: .round, lineJoin: .round))
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        context.stroke(path, with: .color(.white.opacity(0.45)), lineWidth: 1)
    }

    /// A flat right-angle plug, seen from above.
    private static func plug(at point: CGPoint, in context: inout GraphicsContext) {
        let body = CGRect(x: point.x - 3.5, y: point.y - 7, width: 7, height: 15)
        let shape = Path(roundedRect: body, cornerRadius: 2)
        context.fill(shape, with: .linearGradient(Gradient(colors: [.white, Color(white: 0.50)]),
                                                  startPoint: body.origin, endPoint: CGPoint(x: body.maxX, y: body.minY)))
        context.stroke(shape, with: .color(.black), lineWidth: 0.9)
        context.fill(Path(CGRect(x: body.minX + 1, y: body.maxY - 4, width: body.width - 2, height: 1)), with: .color(.black.opacity(0.7)))
    }
}

/// One stompbox: knobs, a light, its name, a picture of what it does, and a footswitch.
private struct Stompbox: View {
    static let height: CGFloat = 208
    static let socket: CGFloat = 0.45   // how far down each side the sockets sit

    @Binding var pedal: Pedal
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        let effect = pedal.effect
        VStack(spacing: 3) {
            if effect == .wah {
                Treadle(position: $pedal.knobs[0])
                    .frame(height: 112)
                    .padding(.top, 2)
            } else {
                knobs
                    .frame(height: 80)
                HStack {
                    Text("◂ OUT")
                    Spacer()
                    Text("IN ◂")
                }
                .font(.system(size: 6.5, weight: .heavy, design: .rounded))
                .foregroundStyle(effect.ink)
                .frame(height: 8)
                .accessibilityHidden(true)
            }

            Button(action: select) {
                VStack(spacing: 2) {
                    HStack(spacing: 4) {
                        LED(isOn: pedal.isOn)
                        Text(effect.name.uppercased())
                            .font(.system(size: 12, weight: .black, design: .rounded).italic())
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                    if effect == .wah {
                        Text("ROCK TO SWEEP")
                            .font(.system(size: 6.5, weight: .heavy, design: .rounded))
                    } else {
                        Waveform(effect: effect, ink: effect.ink)
                            .frame(width: 58, height: 13)
                    }
                }
                .foregroundStyle(effect.ink)
                .frame(maxWidth: .infinity, minHeight: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("What \(effect.name) does")

            Spacer(minLength: 0)

            Button {
                pedal.isOn.toggle()
                select()
            } label: {
                if effect.hasFootPlate {
                    FootPlate()
                        .frame(height: 58)
                } else {
                    Footswitch(size: effect == .wah ? 30 : 42)
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(StompStyle())
            .accessibilityLabel("\(effect.name) footswitch")
            .accessibilityValue(pedal.isOn ? "On" : "Off")
        }
        .padding(7)
        .frame(maxWidth: .infinity)
        .frame(height: Self.height)
        .background(Enclosure(color: effect.color))
        // Screws in the bottom corners of pedals with a round switch.
        .overlay(alignment: .bottomLeading) { if !effect.hasFootPlate { Screw().padding(6) } }
        .overlay(alignment: .bottomTrailing) { if !effect.hasFootPlate { Screw().padding(6) } }
        // The input and output sockets on the sides.
        .overlay(alignment: .topLeading) { socket.offset(x: -3, y: Self.height * Self.socket - 7) }
        .overlay(alignment: .topTrailing) { socket.offset(x: 3, y: Self.height * Self.socket - 7) }
        // A white frame marks the pedal being explained.
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white, lineWidth: 2).padding(-5).opacity(isSelected ? 1 : 0))
    }

    /// One, two or three knobs. Three sit in a triangle, as on many real pedals.
    @ViewBuilder
    private var knobs: some View {
        let count = pedal.effect.knobs.count
        if count == 3 {
            VStack(spacing: -2) {
                HStack(spacing: 2) {
                    knob(0, size: 30)
                    knob(1, size: 30)
                }
                knob(2, size: 30)
            }
        } else {
            HStack(spacing: 2) {
                ForEach(0..<count, id: \.self) { k in
                    knob(k, size: count == 1 ? 54 : 38)
                }
            }
        }
    }

    private func knob(_ k: Int, size: CGFloat) -> some View {
        let effect = pedal.effect
        return Knob(value: $pedal.knobs[k], label: effect.knobs[k], spoken: "\(effect.name) \(effect.knobs[k])",
                    size: size, style: effect.knobStyle, ink: effect.ink, onTouch: select)
            .frame(maxWidth: .infinity)
    }

    private var socket: some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(LinearGradient(colors: [.white, Color(white: 0.45)], startPoint: .top, endPoint: .bottom))
            .overlay(RoundedRectangle(cornerRadius: 1.5).strokeBorder(.black, lineWidth: 0.8))
            .frame(width: 5, height: 14)
            .accessibilityHidden(true)
    }
}

// MARK: - The all-in-one unit

/// An all-in-one floor unit: a display and knobs along the top, a row of
/// footswitches along the bottom, and an expression pedal at the right.
private struct MultiEffectsUnit: View {
    static let minWidth: CGFloat = 470

    @Binding var board: Pedalboard
    @Binding var selected: Effect

    private static let glow = Color(red: 0.50, green: 1.0, blue: 0.62)

    private var wahIndex: Int? { board.pedals.firstIndex { $0.effect == .wah } }
    /// The block the three knobs are editing. The wah has no knobs: it is worked by the treadle.
    private var editIndex: Int? { board.pedals.firstIndex { $0.effect == selected && $0.effect != .wah } }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(spacing: 9) {
                sockets
                HStack(spacing: 8) {
                    display
                    editKnobs
                        .frame(width: 164)
                }
                .frame(height: 74)
                HStack(alignment: .top, spacing: 4) {
                    ForEach(board.pedals.indices.filter { board.pedals[$0].effect != .wah }, id: \.self) { i in
                        block(i)
                    }
                }
            }
            if let wahIndex {
                VStack(spacing: 5) {
                    Text("EXP PEDAL")
                        .font(.system(size: 7.5, weight: .heavy, design: .rounded))
                    Treadle(position: $board.pedals[wahIndex].knobs[0])
                        .frame(height: 150)
                    Button {
                        board.pedals[wahIndex].isOn.toggle()
                        selected = .wah
                    } label: {
                        HStack(spacing: 4) {
                            LED(isOn: board.pedals[wahIndex].isOn)
                            Text("WAH")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                        }
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .strokeBorder(.white.opacity(selected == .wah ? 1 : 0.3), lineWidth: selected == .wah ? 2 : 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Wah")
                    .accessibilityValue(board.pedals[wahIndex].isOn ? "On" : "Off")
                }
                .frame(width: 60)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Enclosure(color: Color(white: 0.19), radius: 14))
        .overlay(alignment: .topLeading) { Screw().padding(5) }
        .overlay(alignment: .topTrailing) { Screw().padding(5) }
        .overlay(alignment: .bottomLeading) { Screw().padding(5) }
        .overlay(alignment: .bottomTrailing) { Screw().padding(5) }
    }

    /// Sockets along the back edge.
    private var sockets: some View {
        HStack(spacing: 4) {
            ForEach(["INPUT", "OUT L", "OUT R", "PHONES", "9V DC"], id: \.self) { name in
                HStack(spacing: 4) {
                    ZStack {
                        Hexagon().fill(LinearGradient(colors: [.white, Color(white: 0.45)], startPoint: .top, endPoint: .bottom))
                        Hexagon().stroke(.black, lineWidth: 0.8)
                        Circle().fill(.black).padding(4.5)
                    }
                    .frame(width: 18, height: 18)
                    Text(name)
                        .font(.system(size: 8, weight: .heavy, design: .rounded))
                        .lineLimit(1)
                        .fixedSize()
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 20)
        .accessibilityElement()
        .accessibilityLabel("Sockets: input, left and right outputs, headphones, power")
    }

    /// The display shows the patch: which blocks are switched on.
    private var display: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text("PATCH 01")
                Spacer()
                Text("EDIT " + selected.code)
            }
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            Text(board.pedals.contains(where: \.isOn) ? board.pedals.filter(\.isOn).map(\.effect.code).joined(separator: ">") : "CLEAN")
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .lineLimit(2)
                .minimumScaleFactor(0.5)
        }
        .foregroundStyle(Self.glow)
        .padding(.horizontal, 9)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(red: 0.03, green: 0.14, blue: 0.08), Color(red: 0.0, green: 0.04, blue: 0.02)], startPoint: .top, endPoint: .bottom),
            in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(.black, lineWidth: 3))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color(white: 0.6), lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Display. Editing \(selected.name). Active: " + board.pedals.filter(\.isOn).map(\.effect.name).joined(separator: ", "))
    }

    /// Knobs that edit whichever block is selected.
    private var editKnobs: some View {
        HStack(alignment: .top, spacing: 2) {
            if let editIndex {
                ForEach(selected.knobs.indices, id: \.self) { k in
                    Knob(value: $board.pedals[editIndex].knobs[k], label: selected.knobs[k],
                         spoken: "\(selected.name) \(selected.knobs[k])", size: 46, style: .chrome)
                        .frame(maxWidth: .infinity)
                }
            } else {
                Text("Wah has no knobs. Switch it on and rock the pedal.")
                    .font(.game(.caption2, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 8)
            }
        }
        .frame(maxHeight: .infinity)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(.white.opacity(0.3), lineWidth: 1))
    }

    /// One effect block: tap its name to edit it, press its footswitch to turn it on or off.
    private func block(_ i: Int) -> some View {
        let pedal = board.pedals[i]
        let isSelected = selected == pedal.effect
        return VStack(spacing: 5) {
            Button {
                selected = pedal.effect
            } label: {
                VStack(spacing: 2) {
                    LED(isOn: pedal.isOn)
                    Text(pedal.effect.code)
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, minHeight: 38)
                .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(alignment: .top) {
                    Capsule().fill(pedal.effect.color).frame(height: 3).padding(.horizontal, 6).padding(.top, 3)
                }
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(.white.opacity(isSelected ? 1 : 0.3), lineWidth: isSelected ? 2 : 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit \(pedal.effect.name)")
            .accessibilityAddTraits(isSelected ? .isSelected : [])

            Button {
                board.pedals[i].isOn.toggle()
                selected = pedal.effect
            } label: {
                Footswitch(size: 34)
            }
            .buttonStyle(StompStyle())
            .accessibilityLabel("\(pedal.effect.name) footswitch")
            .accessibilityValue(pedal.isOn ? "On" : "Off")
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - The guitar

/// The body of an electric guitar, always beside the pedals.
/// Swipe across the strings to strum, or let it play a riff for you.
private struct MiniGuitar: View {
    let accent: Color
    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @State private var chord = Chord.e5
    @State private var lastString: Int?

    private let chords: [Chord] = [.e5, .a5, .g, .d]
    private let rowHeight: CGFloat = 15
    private let margin: CGFloat = 11     // body showing above and below the strings

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                ForEach(chords, id: \.self) { option in
                    Button {
                        chord = option
                        Tuning.using(.guitar) { audio.strum(option) }
                    } label: {
                        Text(option.name)
                            .font(.game(.subheadline))
                            .foregroundStyle(option == chord ? .black : .white)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(option == chord ? accent : .white.opacity(0.22), in: Capsule())
                            .overlay(Capsule().strokeBorder(.white.opacity(0.4), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chord \(option.name)")
                    .accessibilityAddTraits(option == chord ? .isSelected : [])
                }
                Button {
                    playRiff()
                } label: {
                    Label("Riff", systemImage: "play.fill")
                        .labelStyle(.iconOnly)
                        .font(.game(.subheadline))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(.white, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Play a riff")
            }

            // The strings. Low E is at the bottom, as on the stage fretboard.
            Canvas { context, size in
                drawBody(in: &context, size: size)
            }
            .frame(height: rowHeight * 6 + margin * 2)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(.black, lineWidth: 1.5))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let string = min(5, max(0, 5 - Int((value.location.y - margin) / rowHeight)))
                        guard string != lastString else { return }
                        let from = lastString ?? string
                        for crossed in stride(from: from, through: string, by: string >= from ? 1 : -1) where crossed != lastString {
                            pluck(crossed)
                        }
                        lastString = string
                    }
                    .onEnded { value in
                        lastString = nil
                        if abs(value.translation.height) < 8 { Tuning.using(.guitar) { audio.strum(chord) } }   // a tap strums the whole chord
                    })
            .accessibilityElement()
            .accessibilityLabel("Guitar strings")
            .accessibilityHint("Strums \(chord.name) through the pedals")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { Tuning.using(.guitar) { audio.strum(chord) } }

            Text("Swipe or tap the strings to strum \(chord.name).")
                .font(.game(.caption2, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    /// A close-up of the guitar from the end of the neck to the bridge:
    /// pickguard, three pickups and the strings running over them.
    private func drawBody(in context: inout GraphicsContext, size: CGSize) {
        let w = size.width, h = size.height
        let ys = (0..<6).map { margin + (CGFloat($0) + 0.5) * rowHeight }   // thin string first
        let ink = Color(red: 0.06, green: 0.04, blue: 0.04)
        let cream = Gradient(colors: [.white, Color(red: 0.97, green: 0.94, blue: 0.84), Color(red: 0.82, green: 0.77, blue: 0.63)])
        let chrome = Gradient(colors: [.white, Color(white: 0.60), Color(white: 0.93), Color(white: 0.45)])

        // The painted body, with a hard-edged reflection.
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
            Gradient(colors: [Color(red: 0.74, green: 0.90, blue: 0.98), Color(red: 0.58, green: 0.80, blue: 0.93), Color(red: 0.34, green: 0.58, blue: 0.76)]),
            startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        var gloss = Path()
        gloss.move(to: CGPoint(x: w * 0.82, y: 0))
        gloss.addLine(to: CGPoint(x: w * 0.88, y: 0))
        gloss.addLine(to: CGPoint(x: w * 0.81, y: h))
        gloss.addLine(to: CGPoint(x: w * 0.78, y: h))
        gloss.closeSubpath()
        context.fill(gloss, with: .color(.white.opacity(0.45)))

        // The pickguard: white plastic with a black middle layer showing at its bevelled edge.
        let edge = w * 0.80
        var plate = Path()
        plate.move(to: CGPoint(x: -10, y: -10))
        plate.addLine(to: CGPoint(x: edge - 26, y: -10))
        plate.addQuadCurve(to: CGPoint(x: edge, y: h * 0.42), control: CGPoint(x: edge + 4, y: h * 0.08))
        plate.addQuadCurve(to: CGPoint(x: edge - 40, y: h + 10), control: CGPoint(x: edge - 2, y: h * 0.92))
        plate.addLine(to: CGPoint(x: -10, y: h + 10))
        plate.closeSubpath()
        context.fill(plate.offsetBy(dx: 1.5, dy: 2), with: .color(.black.opacity(0.45)))
        context.fill(plate, with: .linearGradient(
            Gradient(colors: [.white, Color(red: 0.90, green: 0.90, blue: 0.87)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        context.drawLayer { layer in
            layer.clip(to: plate)
            layer.stroke(plate, with: .color(ink), lineWidth: 5.2)
            layer.stroke(plate, with: .color(.white), lineWidth: 3.2)
        }
        context.stroke(plate, with: .color(ink), lineWidth: 1)
        for spot in [CGPoint(x: w * 0.31, y: 6), CGPoint(x: w * 0.62, y: 6), CGPoint(x: w * 0.31, y: h - 6), CGPoint(x: w * 0.60, y: h - 6)] {
            let head = Path(ellipseIn: CGRect(x: spot.x - 2.6, y: spot.y - 2.6, width: 5.2, height: 5.2))
            context.fill(head, with: .linearGradient(Gradient(colors: [.white, Color(white: 0.45)]),
                                                     startPoint: CGPoint(x: spot.x - 2.6, y: spot.y - 2.6), endPoint: CGPoint(x: spot.x + 2.6, y: spot.y + 2.6)))
            context.stroke(head, with: .color(ink), lineWidth: 0.6)
        }

        // Three single-coil pickups. The one by the bridge is slanted, so the
        // thin strings are picked up nearer the bridge and sound brighter.
        let coverHeight = ys[5] - ys[0] + 20
        for (x, slant) in [(w * 0.38, CGFloat(0)), (w * 0.53, 0), (w * 0.685, 2.2)] {
            let cover = Path(roundedRect: CGRect(x: -9, y: -coverHeight / 2, width: 18, height: coverHeight), cornerRadius: 9)
                .applying(CGAffineTransform(translationX: x, y: h / 2).rotated(by: atan(slant / rowHeight)))
            context.fill(cover.offsetBy(dx: 1.5, dy: 2), with: .color(.black.opacity(0.5)))
            context.fill(cover, with: .linearGradient(cream, startPoint: CGPoint(x: x - 9, y: 0), endPoint: CGPoint(x: x + 9, y: 0)))
            context.stroke(cover, with: .color(ink), lineWidth: 1)
            for (row, y) in ys.enumerated() {
                let pole = CGPoint(x: x + (2.5 - CGFloat(row)) * slant, y: y)
                let dot = Path(ellipseIn: CGRect(x: pole.x - 3, y: pole.y - 3, width: 6, height: 6))
                context.fill(dot, with: .linearGradient(Gradient(colors: [.white, Color(white: 0.40)]),
                                                        startPoint: CGPoint(x: pole.x - 3, y: pole.y - 3), endPoint: CGPoint(x: pole.x + 3, y: pole.y + 3)))
                context.stroke(dot, with: .color(ink), lineWidth: 0.6)
            }
        }

        // The bridge: a chrome plate with one adjustable saddle for each string.
        let plateRect = CGRect(x: w * 0.835, y: ys[0] - 12, width: w * 0.135, height: ys[5] - ys[0] + 24)
        context.fill(Path(roundedRect: plateRect.offsetBy(dx: 1.5, dy: 2.5), cornerRadius: 3), with: .color(.black.opacity(0.5)))
        context.fill(Path(roundedRect: plateRect, cornerRadius: 3), with: .linearGradient(
            chrome, startPoint: plateRect.origin, endPoint: CGPoint(x: plateRect.maxX, y: plateRect.maxY)))
        context.stroke(Path(roundedRect: plateRect, cornerRadius: 3), with: .color(ink), lineWidth: 1)
        for y in ys {
            let saddle = CGRect(x: w * 0.855, y: y - 5.5, width: w * 0.062, height: 11)
            context.fill(Path(roundedRect: saddle, cornerRadius: 2), with: .linearGradient(
                Gradient(colors: [.white, Color(white: 0.55)]), startPoint: saddle.origin, endPoint: CGPoint(x: saddle.minX, y: saddle.maxY)))
            context.stroke(Path(roundedRect: saddle, cornerRadius: 2), with: .color(ink), lineWidth: 0.8)
            context.fill(Path(CGRect(x: saddle.maxX, y: y - 1, width: plateRect.maxX - saddle.maxX - 5, height: 2)), with: .color(Color(white: 0.25)))
            context.fill(Path(ellipseIn: CGRect(x: plateRect.maxX - 7, y: y - 2.5, width: 5, height: 5)), with: .color(Color(white: 0.20)))
        }

        // The end of the neck, in your chosen skin, with the strings running on to the saddles.
        NeckPainter(skin: game.skin).paint(
            in: &context, board: CGRect(x: -8, y: ys[0] - 9, width: w * 0.26 + 8, height: ys[5] - ys[0] + 18),
            fretXs: [w * 0.05, w * 0.125, w * 0.205], inlayXs: [w * 0.0875],
            stringYs: ys, nutX: nil, stringsEndX: w * 0.878)
    }

    /// Plucks one string of the chosen chord, or the open string if the chord leaves it out.
    private func pluck(_ string: Int) {
        let fret = chord.frets[string] >= 0 ? chord.frets[string] : 0
        // The pedal lab is always an electric guitar, whatever course you are on.
        Tuning.using(.guitar) { audio.synth.pluck(FretPos(string: string, fret: fret)) }
    }

    /// An E minor pentatonic phrase, so you can keep both hands free for the knobs.
    private func playRiff() {
        Tuning.using(.guitar) { audio.play(spots("E2 G2 A2 B2 D3 E3 G3 E3 D3 B2 A2 G2 E2"), gap: 0.28) }
    }
}
