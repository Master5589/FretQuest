import SwiftUI

/// One labelled part of a guitar. `x`, `y` is the part itself on the drawing;
/// `pinX`, `pinY` is where its numbered pin sits, off to one side. All run from
/// 0 to 1 across the drawing's box (pins sit just outside it).
struct GuitarPart: Identifiable {
    let id: Int
    let name: String
    let what: String
    let x: CGFloat
    let y: CGFloat
    let pinX: CGFloat
    let pinY: CGFloat

    private static let left: CGFloat = -0.15, right: CGFloat = 1.15

    static let electric = [
        GuitarPart(id: 1, name: "Headstock", what: "The top of the guitar. It holds the tuning pegs.", x: 0.56, y: 0.06, pinX: right, pinY: 0.045),
        GuitarPart(id: 2, name: "Tuning pegs", what: "Turn a peg to tune a string. Tighter is higher, looser is lower.", x: 0.33, y: 0.1, pinX: left, pinY: 0.1),
        GuitarPart(id: 3, name: "Nut", what: "A small grooved bar that keeps the strings in place at the top of the neck.", x: 0.5, y: 0.176, pinX: right, pinY: 0.176),
        GuitarPart(id: 4, name: "Neck and fretboard", what: "The long part you hold. You press the strings onto its flat front, the fretboard.", x: 0.48, y: 0.29, pinX: left, pinY: 0.28),
        GuitarPart(id: 5, name: "Frets", what: "Metal strips across the neck. Press a string just behind one to play a note. Each fret is one note higher.", x: 0.55, y: 0.36, pinX: right, pinY: 0.36),
        GuitarPart(id: 6, name: "Inlays", what: "Dots that help you find your place, at frets 3, 5, 7, 9 and 12.", x: 0.5, y: 0.429, pinX: left, pinY: 0.43),
        GuitarPart(id: 7, name: "Body", what: "Solid wood. It holds the pickups and the bridge.", x: 0.2, y: 0.9, pinX: left, pinY: 0.92),
        GuitarPart(id: 8, name: "Pickups", what: "Magnets that turn the moving strings into an electric signal for the amp.", x: 0.4, y: 0.724, pinX: left, pinY: 0.69),
        GuitarPart(id: 9, name: "Pickup selector", what: "A switch that chooses which pickup you hear. The neck pickup is warm, the bridge pickup is bright.", x: 0.715, y: 0.714, pinX: right, pinY: 0.665),
        GuitarPart(id: 10, name: "Volume and tone knobs", what: "Volume makes you louder or quieter. Tone makes the sound brighter or darker.", x: 0.775, y: 0.846, pinX: right, pinY: 0.79),
        GuitarPart(id: 11, name: "Bridge and saddles", what: "Holds the strings on the body. Each string sits on its own small saddle.", x: 0.41, y: 0.838, pinX: left, pinY: 0.805),
        GuitarPart(id: 12, name: "Tremolo arm", what: "Also called a whammy bar. Push it to dip the pitch of every string.", x: 0.655, y: 0.955, pinX: right, pinY: 0.972),
        GuitarPart(id: 13, name: "Output jack", what: "Plug your cable in here to reach the amp.", x: 0.82, y: 0.912, pinX: right, pinY: 0.885),
        GuitarPart(id: 14, name: "Strap buttons", what: "A strap hooks onto these two pegs so you can play standing up.", x: 0.165, y: 0.48, pinX: left, pinY: 0.555),
    ]

    static let acoustic = [
        GuitarPart(id: 1, name: "Headstock", what: "The top of the guitar. It holds the tuning pegs.", x: 0.5, y: 0.07, pinX: right, pinY: 0.05),
        GuitarPart(id: 2, name: "Tuning pegs", what: "Turn a peg to tune a string. Tighter is higher, looser is lower.", x: 0.335, y: 0.093, pinX: left, pinY: 0.093),
        GuitarPart(id: 3, name: "Nut", what: "A small grooved bar that keeps the strings in place at the top of the neck.", x: 0.5, y: 0.176, pinX: right, pinY: 0.176),
        GuitarPart(id: 4, name: "Neck and fretboard", what: "The long part you hold. You press the strings onto its flat front, the fretboard.", x: 0.48, y: 0.29, pinX: left, pinY: 0.28),
        GuitarPart(id: 5, name: "Frets", what: "Metal strips across the neck. Press a string just behind one to play a note. Each fret is one note higher.", x: 0.55, y: 0.36, pinX: right, pinY: 0.36),
        GuitarPart(id: 6, name: "Inlays", what: "Dots that help you find your place, at frets 3, 5, 7, 9 and 12.", x: 0.5, y: 0.41, pinX: left, pinY: 0.43),
        GuitarPart(id: 7, name: "Body and soundboard", what: "A hollow wooden box. Its thin top shakes with the strings and makes the sound loud.", x: 0.22, y: 0.88, pinX: left, pinY: 0.91),
        GuitarPart(id: 8, name: "Sound hole", what: "Lets the sound out of the body.", x: 0.47, y: 0.635, pinX: left, pinY: 0.6),
        GuitarPart(id: 9, name: "Pickguard", what: "Protects the top from pick scratches.", x: 0.7, y: 0.67, pinX: right, pinY: 0.63),
        GuitarPart(id: 10, name: "Bridge", what: "Holds the strings on the body and passes their movement into the top.", x: 0.35, y: 0.787, pinX: left, pinY: 0.76),
        GuitarPart(id: 11, name: "Saddle", what: "A thin white strip that the strings rest on.", x: 0.58, y: 0.779, pinX: right, pinY: 0.74),
        GuitarPart(id: 12, name: "Bridge pins", what: "Six pegs that hold the ends of the strings in the bridge.", x: 0.57, y: 0.797, pinX: right, pinY: 0.845),
        GuitarPart(id: 13, name: "Strap button", what: "A strap hooks on here so you can play standing up.", x: 0.5, y: 0.988, pinX: right, pinY: 0.972),
    ]
}

/// Parts of the guitar, a tuner, and how to look after it.
struct GuitarGuideView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case parts = "Parts"
        case tune = "Tuner"
        case care = "Clean"
        case xray = "How it hears"
        var id: String { rawValue }
    }

    @Environment(GameState.self) private var game
    @Environment(AudioEngine.self) private var audio
    @Environment(\.dismiss) private var dismiss
    @State private var track = Track.electric
    @State private var tab = Tab.parts
    @State private var selected = 1

    private var parts: [GuitarPart] { solidBody ? GuitarPart.electric : GuitarPart.acoustic }
    /// The bass is drawn as a solid-body and the ukulele as a flat-top, so they share those parts.
    private var solidBody: Bool { track == .electric || track == .bass }

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme)
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .bold))
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.18), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                    Text("Guitar Guide")
                        .font(.game(.title3))
                        .lineLimit(1)
                        .fixedSize()
                    Spacer(minLength: 8)
                    Picker("Guitar", selection: $track) {
                        ForEach(Track.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 240)
                    Picker("Section", selection: $tab) {
                        ForEach(Tab.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 260)
                }

                switch tab {
                case .parts:
                    partsTab
                case .tune:
                    ScrollView { TunerView(accent: game.theme.accent) }
                        .scrollIndicators(.hidden)
                case .care:
                    ScrollView { careTab }
                        .scrollIndicators(.hidden)
                case .xray:
                    ScrollView { XRayView() }
                        .scrollIndicators(.hidden)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
            .frame(maxWidth: 1100)
        }
        .foregroundStyle(.white)
        .onAppear {
            track = game.track
            audio.synth.setPedals(nil)
            audio.synth.setTone(game.track == .electric ? .clean : Level.tone(for: game.track))
        }
        .onChange(of: track) { _, new in
            selected = 1
            audio.synth.setTone(new == .electric ? .clean : Level.tone(for: new))
        }
    }

    // MARK: Parts

    /// The guitar lies on its side; only the part you tapped is described, beside it.
    private var partsTab: some View {
        HStack(alignment: .top, spacing: 12) {
            GuitarDiagram(track: track, parts: parts, selected: $selected, accent: game.theme.accent)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .card(padding: 6)

            VStack(alignment: .leading, spacing: 10) {
                if let part = parts.first(where: { $0.id == selected }) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(part.id). \(part.name)")
                            .font(.game(.title3))
                            .foregroundStyle(game.theme.accent)
                        Text(part.what)
                            .font(.game(.body, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .card(padding: 14)
                    .accessibilityElement(children: .combine)
                }
                Text("Tap a number to see what that part does.")
                    .font(.game(.footnote, weight: .semibold))
                Spacer(minLength: 0)
            }
            .frame(width: 230)
        }
        .padding(.bottom, 8)
    }

    // MARK: Cleaning

    private var careTab: some View {
        let shared = [
            ("Wash your hands", "Clean hands keep strings fresh for longer."),
            ("Wipe the strings", "After you play, run a dry cloth along each string."),
            ("Dust the body", "Use a soft, dry cloth. No household sprays."),
        ]
        let electric = [
            ("Keep it dry", "Never let liquid near the pickups, knobs or switch."),
            ("Clean the fretboard", "When you change strings, wipe the wood between the frets."),
            ("Change old strings", "Dull, rough or rusty strings need replacing, about every three months."),
            ("Store it safely", "Use a case or a stand, away from heat, sun and damp."),
        ]
        let acoustic = [
            ("Clean the fretboard", "When you change strings, wipe the wood between the frets."),
            ("Empty the sound hole", "Gently tip out any dust and lost picks."),
            ("Change old strings", "Dull, rough or rusty strings need replacing, about every three months."),
            ("Store it safely", "Keep it in its case, away from heat, sun and very dry or damp air."),
        ]
        let items = shared + (solidBody ? electric : acoustic)

        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 10, alignment: .top), GridItem(.flexible(), spacing: 10, alignment: .top)], spacing: 10) {
            ForEach(items.indices, id: \.self) { i in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(i + 1)")
                        .font(.game(.subheadline))
                        .foregroundStyle(.black)
                        .frame(width: 30, height: 30)
                        .background(game.theme.accent, in: Circle())
                    VStack(alignment: .leading, spacing: 4) {
                        Text(items[i].0)
                            .font(.game(.headline))
                        Text(items[i].1)
                            .font(.game(.subheadline, weight: .medium))
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .card(padding: 14)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Step \(i + 1). \(items[i].0). \(items[i].1)")
            }
        }
    }
}

/// A detailed drawing of the guitar lying on its side, headstock on the right and knobs below,
/// with a numbered pin above or below it for every part and a thin line from
/// each pin to the thing it names.
private struct GuitarDiagram: View {
    let track: Track
    let parts: [GuitarPart]
    @Binding var selected: Int
    let accent: Color

    /// Pins sit this far outside the drawing, as a share of its depth (see `GuitarPart`).
    private static let pinRoom: CGFloat = 0.15

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let length = max(10, min(size.width - 30, (size.height - 44) / (GuitarArt.aspect * (1 + 2 * Self.pinRoom))))
            let depth = length * GuitarArt.aspect
            let box = CGRect(x: (size.width - length) / 2, y: (size.height - depth) / 2, width: length, height: depth)
            // A part's position is given across (x) and along (y) the upright guitar.
            let point: (CGFloat, CGFloat) -> CGPoint = { x, y in
                CGPoint(x: box.maxX - y * box.width, y: box.minY + x * box.height)
            }

            ZStack {
                Canvas { context, _ in
                    // Draw the upright guitar, turned a quarter turn so it lies along the box.
                    var art = context
                    art.concatenate(CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: box.maxX, ty: box.minY))
                    GuitarArt.draw(track, in: &art, rect: CGRect(x: 0, y: 0, width: depth, height: length))

                    for part in parts {
                        let isSelected = part.id == selected
                        var leader = Path()
                        leader.move(to: point(part.pinX, part.pinY))
                        leader.addLine(to: point(part.x, part.y))
                        context.stroke(leader, with: .color(.black.opacity(0.5)), lineWidth: isSelected ? 4 : 2.5)
                        context.stroke(leader, with: .color(isSelected ? accent : .white), lineWidth: isSelected ? 2.5 : 1.2)
                        let target = point(part.x, part.y)
                        let dot = CGRect(x: target.x - 3.5, y: target.y - 3.5, width: 7, height: 7)
                        context.fill(Path(ellipseIn: dot.insetBy(dx: -1, dy: -1)), with: .color(.black.opacity(0.6)))
                        context.fill(Path(ellipseIn: dot), with: .color(isSelected ? accent : .white))
                    }
                }
                .accessibilityHidden(true)

                ForEach(parts) { part in
                    Button {
                        selected = part.id
                    } label: {
                        Text("\(part.id)")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(.black)
                            .frame(width: 27, height: 27)
                            .background(selected == part.id ? accent : .white, in: Circle())
                            .overlay(Circle().strokeBorder(.black.opacity(0.5), lineWidth: 1))
                            .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
                            .frame(width: 40, height: 44)   // a comfortable tap target
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(point(part.pinX, part.pinY))
                    .accessibilityLabel("\(part.id), \(part.name)")
                }
            }
        }
    }
}
