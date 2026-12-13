import SwiftUI

/// A slice of the neck. The lowest string is at the bottom, like tab.
/// Every fret position is a button, so it works with touch and with VoiceOver.
/// Left-handed players see it mirrored, with the nut on the right.
struct FretboardView: View {
    static let rowHeight: CGFloat = 44
    /// On an iPad there is room for bigger rows.
    static let wideRowHeight: CGFloat = 56
    /// The tallest a row grows when the fretboard fills its space.
    static let maxRow: CGFloat = 58
    static let labelHeight: CGFloat = 20
    static let openWidth: CGFloat = 46

    /// The row height when the fretboard fills a given height: as big as fits, within reason.
    static func fillingRow(_ height: CGFloat) -> CGFloat {
        min(maxRow, max(28, (height - labelHeight) / CGFloat(Tuning.count)))
    }

    struct Dot {
        var label: String
        var style: Style
    }

    enum Style {
        case target   // play this next
        case upcoming // the note after that, so you can look ahead
        case placed   // finger already down
        case info     // part of a lesson diagram
    }

    let startFret: Int          // 0 shows the open strings and the nut
    let fretCount: Int
    var dots: [FretPos: Dot] = [:]
    var muted: Set<Int> = []    // strings to mark with ✕
    var accent: Color = .yellow
    var onTap: ((FretPos) -> Void)?

    @Environment(GameState.self) private var game
    @Environment(\.fretboardFills) private var fills
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var standardRow: CGFloat { sizeClass == .regular ? Self.wideRowHeight : Self.rowHeight }

    private var showsOpen: Bool { startFret == 0 }
    private var frets: [Int] {
        showsOpen ? Array(0...fretCount) : Array(startFret..<(startFret + fretCount))
    }

    var body: some View {
        GeometryReader { geometry in
            let row = fills ? Self.fillingRow(geometry.size.height) : standardRow
            let openWidth = showsOpen ? Self.openWidth : 0
            let fretWidth = (geometry.size.width - openWidth) / CGFloat(fretCount)
            let strings = Tuning.count
            let width = geometry.size.width
            let unmirrored: (Int) -> CGFloat = { fret in
                if showsOpen {
                    return fret == 0 ? openWidth / 2 : openWidth + (CGFloat(fret) - 0.5) * fretWidth
                }
                return (CGFloat(fret - startFret) + 0.5) * fretWidth
            }
            let mirror = game.leftHanded
            let x: (Int) -> CGFloat = { mirror ? width - unmirrored($0) : unmirrored($0) }
            let y: (Int) -> CGFloat = { string in (CGFloat(strings - 1 - string) + 0.5) * row }

            ZStack(alignment: .topLeading) {
                // Drawn right-handed, then flipped for left-handed players.
                neck(row: row, openWidth: openWidth, fretWidth: fretWidth, x: unmirrored, y: y)
                    .scaleEffect(x: mirror ? -1 : 1)

                ForEach(0..<strings, id: \.self) { string in
                    ForEach(frets, id: \.self) { fret in
                        cell(FretPos(string: string, fret: fret), width: fret == 0 ? openWidth : fretWidth, row: row)
                            .position(x: x(fret), y: y(string))
                    }
                }

                ForEach(frets.filter { $0 > 0 }, id: \.self) { fret in
                    Text("\(fret)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                        .position(x: x(fret), y: row * CGFloat(strings) + Self.labelHeight / 2)
                        .accessibilityHidden(true)
                }
            }
        }
        .frame(height: fills ? nil : standardRow * CGFloat(Tuning.count) + Self.labelHeight)
        .frame(minHeight: fills ? 28 * CGFloat(Tuning.count) + Self.labelHeight : nil,
               maxHeight: fills ? Self.maxRow * CGFloat(Tuning.count) + Self.labelHeight : nil)
    }

    private func neck(row: CGFloat, openWidth: CGFloat, fretWidth: CGFloat,
                      x: @escaping (Int) -> CGFloat, y: @escaping (Int) -> CGFloat) -> some View {
        let skin = game.skin
        return Canvas { context, size in
            let board = CGRect(x: openWidth, y: 0, width: size.width - openWidth, height: row * CGFloat(Tuning.count))
            NeckPainter(skin: skin).paint(
                in: &context, board: board,
                fretXs: ((showsOpen ? 1 : 0)...fretCount).map { openWidth + CGFloat($0) * fretWidth },
                inlayXs: frets.filter { [3, 5, 7, 9, 12, 15, 17].contains($0) }.map(x),
                stringYs: (0..<Tuning.count).reversed().map(y),
                nutX: showsOpen ? openWidth : nil)
        }
        .accessibilityHidden(true)
    }

    private func cell(_ position: FretPos, width: CGFloat, row: CGFloat) -> some View {
        let dot = dots[position]
        return Button {
            onTap?(position)
        } label: {
            ZStack {
                Color.clear
                if let dot {
                    DotView(dot: dot, accent: accent, size: min(34, row - 6))
                } else if position.fret == 0, muted.contains(position.string) {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .frame(width: width, height: row)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(onTap == nil)
        .accessibilityLabel(label(position, dot))
    }

    private func label(_ position: FretPos, _ dot: Dot?) -> String {
        var text = position.spokenLocation
        if position.fret == 0, muted.contains(position.string) { text += ", not played" }
        guard let dot else { return text }
        text += ", \(Pitch.spoken(position.midi))"
        switch dot.style {
        case .target: text += ", play this"
        case .upcoming: text += ", coming next"
        case .placed: text += ", finger down"
        case .info: break
        }
        return text
    }
}

private struct DotView: View {
    let dot: FretboardView.Dot
    let accent: Color
    var size: CGFloat = 34
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            if dot.style == .target {
                Circle()
                    .stroke(accent, lineWidth: 3)
                    .frame(width: size + 2, height: size + 2)
                    .scaleEffect(pulse ? 1.25 : 1)
                    .opacity(pulse ? 0 : 0.9)
            }
            if dot.style == .upcoming {
                Circle()
                    .fill(.black.opacity(0.45))
                    .frame(width: size, height: size)
                Circle()
                    .strokeBorder(.white, style: StrokeStyle(lineWidth: 2.5, dash: [4, 3]))
                    .frame(width: size, height: size)
            } else {
                Circle()
                    .fill(fill)
                    // Glossy, like a bead sitting on the string.
                    .overlay(Circle().fill(LinearGradient(colors: [.white.opacity(0.55), .clear, .black.opacity(0.16)], startPoint: .top, endPoint: .bottom)))
                    .overlay(Circle().strokeBorder(.black.opacity(0.35), lineWidth: 1))
                    .frame(width: size, height: size)
                    .shadow(color: .black.opacity(0.55), radius: 3, y: 3)
            }
            if dot.style == .placed {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(.black)
            } else {
                Text(dot.label)
                    .font(.system(size: size < 30 ? 12 : 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(dot.style == .upcoming ? .white : .black)
            }
        }
        .onAppear {
            guard dot.style == .target, !reduceMotion else { return }
            withAnimation(.easeOut(duration: 0.9).repeatForever(autoreverses: false)) { pulse = true }
        }
    }

    private var fill: Color {
        switch dot.style {
        case .target: return accent
        case .placed: return Color(red: 0.45, green: 0.92, blue: 0.50)
        case .info, .upcoming: return .white
        }
    }
}

/// The strip beside the fretboard that you swipe (or tap) to strum a chord.
struct StrumStrip: View {
    let strings: [Int]          // strings that ring in this chord
    let ready: Bool             // fingers are down
    let accent: Color
    var stroke: Stroke? = nil   // the way this strum must go, when the stage says
    /// `down` is true when the finger moved down the screen, from the thin strings toward the thick ones.
    let onPluck: (_ string: Int, _ delay: Double, _ down: Bool) -> Void

    @State private var lastString: Int?
    @Environment(\.fretboardFills) private var fills
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        if fills {
            // Beside a fretboard that fills its height: match its rows, and leave room for its fret numbers.
            GeometryReader { geometry in
                strip(row: FretboardView.fillingRow(geometry.size.height))
            }
            .frame(width: 58)
            .frame(maxHeight: FretboardView.maxRow * CGFloat(Tuning.count) + FretboardView.labelHeight)
        } else {
            strip(row: sizeClass == .regular ? FretboardView.wideRowHeight : FretboardView.rowHeight)
        }
    }

    private func strip(row: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(ready ? accent : .white.opacity(0.15))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: [.white.opacity(0.28), .clear, .black.opacity(0.14)], startPoint: .leading, endPoint: .trailing)))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 1))
            VStack(spacing: 6) {
                Image(systemName: stroke == .down ? "arrow.down" : stroke == .up ? "arrow.up" : "arrow.up.and.down")
                Text(stroke == .down ? "DOWN" : stroke == .up ? "UP" : "STRUM")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .rotationEffect(.degrees(-90))
                    .fixedSize()
                    .frame(width: 20, height: 60)
            }
            .foregroundStyle(ready ? .black : .white.opacity(0.6))
        }
        .frame(width: 58, height: row * CGFloat(Tuning.count))
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let top = Tuning.count - 1
                    let string = min(top, max(0, top - Int(value.location.y / row)))
                    guard string != lastString else { return }
                    // Pluck every string the finger crossed since the last update.
                    let from = lastString ?? string
                    for crossed in stride(from: from, through: string, by: string >= from ? 1 : -1) where crossed != lastString {
                        onPluck(crossed, 0, string <= from)   // the thin strings are at the top
                    }
                    lastString = string
                }
                .onEnded { value in
                    lastString = nil
                    if abs(value.translation.height) < 10 { strumAll(down: true) }   // a tap strums everything, downward
                })
        .accessibilityElement()
        .accessibilityLabel(stroke == .up ? "Strum up" : stroke == .down ? "Strum down" : "Strum")
        .accessibilityHint(ready ? "Plays the chord" : "Place your fingers first")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { strumAll(down: stroke != .up) }
        .accessibilityAction(named: "Strum down") { strumAll(down: true) }
        .accessibilityAction(named: "Strum up") { strumAll(down: false) }
    }

    /// A tap or VoiceOver strum: every string, thick to thin for a down strum.
    private func strumAll(down: Bool) {
        for (i, string) in (down ? strings : strings.reversed()).enumerated() {
            onPluck(string, Double(i) * 0.03, down)
        }
    }
}
