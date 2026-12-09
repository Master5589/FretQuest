import SwiftUI

extension Font {
    /// Rounded and chunky, but still a text style, so it scales with Dynamic Type.
    static func game(_ style: Font.TextStyle, weight: Font.Weight = .heavy) -> Font {
        .system(style, design: .rounded).weight(weight)
    }
}

/// A chunky button that physically presses down.
struct ArcadeButtonStyle: ButtonStyle {
    var color: Color
    var textColor: Color = .black

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.game(.headline))
            .foregroundStyle(textColor)
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
            .frame(minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(color)
                    // Lit from above, like moulded plastic.
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LinearGradient(colors: [.white.opacity(0.30), .clear, .black.opacity(0.14)], startPoint: .top, endPoint: .bottom)))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2))
                    .shadow(color: .black.opacity(0.45), radius: 0, x: 0, y: configuration.isPressed ? 1 : 5))
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    /// A dark translucent panel that keeps white text readable on every background.
    func card(padding: CGFloat = 18) -> some View {
        self.padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(colors: [.black.opacity(0.36), .black.opacity(0.52)], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black.opacity(0.28), radius: 9, y: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [.white.opacity(0.34), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom),
                                  lineWidth: 1.2))
    }
}

struct StarsRow: View {
    let earned: Int
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { i in
                Image(systemName: i < earned ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(i < earned
                                     ? AnyShapeStyle(LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.45), Color(red: 1.0, green: 0.66, blue: 0.10)],
                                                                    startPoint: .top, endPoint: .bottom))
                                     : AnyShapeStyle(.white.opacity(0.4)))
                    .shadow(color: i < earned ? .orange.opacity(0.6) : .clear, radius: 3)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(earned) of 3 stars")
    }
}

/// A coin amount: a small gold coin with a music note, then the number.
struct CoinLabel: View {
    let amount: Int
    var prefix = ""

    var body: some View {
        HStack(spacing: 5) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.60), Color(red: 1.0, green: 0.78, blue: 0.18), Color(red: 0.85, green: 0.58, blue: 0.08)],
                                         center: UnitPoint(x: 0.35, y: 0.28), startRadius: 0, endRadius: 14))
                Circle()
                    .strokeBorder(Color(red: 0.66, green: 0.44, blue: 0.04), lineWidth: 1.5)
                Circle()
                    .strokeBorder(Color(red: 1.0, green: 0.93, blue: 0.60).opacity(0.9), lineWidth: 0.8)
                    .padding(2.5)
                Image(systemName: "music.note")
                    .font(.system(size: 10, weight: .black))
                    .foregroundStyle(Color(red: 0.45, green: 0.30, blue: 0.0))
            }
            .frame(width: 20, height: 20)
            Text("\(prefix)\(amount)")
                .font(.game(.subheadline))
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(prefix)\(amount) coins")
    }
}

/// The mascot's body: a guitar pick.
struct PickShape: Shape {
    func path(in r: CGRect) -> Path {
        var path = Path()
        let shoulder = r.minY + r.height * 0.28
        path.move(to: CGPoint(x: r.midX, y: r.maxY))
        path.addCurve(to: CGPoint(x: r.minX, y: shoulder),
                      control1: CGPoint(x: r.midX - r.width * 0.12, y: r.maxY),
                      control2: CGPoint(x: r.minX, y: r.minY + r.height * 0.62))
        path.addCurve(to: CGPoint(x: r.maxX, y: shoulder),
                      control1: CGPoint(x: r.minX, y: r.minY - r.height * 0.1),
                      control2: CGPoint(x: r.maxX, y: r.minY - r.height * 0.1))
        path.addCurve(to: CGPoint(x: r.midX, y: r.maxY),
                      control1: CGPoint(x: r.maxX, y: r.minY + r.height * 0.62),
                      control2: CGPoint(x: r.midX + r.width * 0.12, y: r.maxY))
        path.closeSubpath()
        return path
    }
}

/// "Pick", the guitar-pick mascot: a grinning pick wearing studio headphones.
/// Drawn on a 100 by 112 grid and scaled to fit.
struct Mascot: View {
    var color: Color
    var size: CGFloat = 80
    var cheering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bounce = false

    private static let ink = Color(red: 0.11, green: 0.08, blue: 0.16)

    var body: some View {
        Canvas { context, canvas in
            context.scaleBy(x: canvas.width / 100, y: canvas.width / 100)
            draw(&context)
        }
        .frame(width: size, height: size * 1.12)
        .offset(y: bounce ? -size * 0.04 : 0)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: cheering ? 0.4 : 1.1).repeatForever(autoreverses: true)) {
                bounce = true
            }
        }
        .accessibilityHidden(true)
    }

    private func oval(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
    }

    private func draw(_ c: inout GraphicsContext) {
        let ink = Self.ink
        let body = PickShape().path(in: CGRect(x: 18, y: 16, width: 64, height: 84))
        let cups = [Path(roundedRect: CGRect(x: 7, y: 37, width: 13, height: 26), cornerRadius: 5),
                    Path(roundedRect: CGRect(x: 80, y: 37, width: 13, height: 26), cornerRadius: 5)]
        let pads = [Path(roundedRect: CGRect(x: 17, y: 39, width: 5, height: 22), cornerRadius: 2.5),
                    Path(roundedRect: CGRect(x: 78, y: 39, width: 5, height: 22), cornerRadius: 2.5)]
        var band = Path()
        band.move(to: CGPoint(x: 13.5, y: 38))
        band.addCurve(to: CGPoint(x: 86.5, y: 38), control1: CGPoint(x: 13.5, y: -4), control2: CGPoint(x: 86.5, y: -4))
        var cushion = Path()   // the padded strip on top of the band
        cushion.move(to: CGPoint(x: 32, y: 10.5))
        cushion.addQuadCurve(to: CGPoint(x: 68, y: 10.5), control: CGPoint(x: 50, y: 4.5))

        // A shadow on the ground.
        c.fill(oval(50, 106, 44, 5), with: .color(.black.opacity(0.3)))

        // A thin white edge, so the character stands out on any background.
        for part in [body] + cups { c.stroke(part, with: .color(.white), lineWidth: 4) }
        c.stroke(band, with: .color(.white), style: StrokeStyle(lineWidth: 9, lineCap: .round))
        c.stroke(cushion, with: .color(.white), style: StrokeStyle(lineWidth: 11, lineCap: .round))

        // Headphone band: a steel strip with a padded top.
        c.stroke(band, with: .color(ink), style: StrokeStyle(lineWidth: 5.5, lineCap: .round))
        c.stroke(band, with: .color(Color(white: 0.55)), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        c.stroke(cushion, with: .color(ink), style: StrokeStyle(lineWidth: 8, lineCap: .round))
        c.stroke(cushion, with: .color(Color(white: 0.22)), style: StrokeStyle(lineWidth: 5, lineCap: .round))

        // The pick: a solid sheet, lighter at the top, with a darker bevel round the edge.
        c.fill(body, with: .color(color))
        c.fill(body, with: .linearGradient(Gradient(colors: [.white.opacity(0.28), .clear, .black.opacity(0.22)]),
                                           startPoint: CGPoint(x: 50, y: 16), endPoint: CGPoint(x: 50, y: 100)))
        c.drawLayer { layer in
            layer.clip(to: body)
            layer.stroke(body, with: .color(.black.opacity(0.2)), lineWidth: 6)
            // One hard reflection along the upper left.
            var shine = Path()
            shine.move(to: CGPoint(x: 26, y: 40))
            shine.addQuadCurve(to: CGPoint(x: 42, y: 22), control: CGPoint(x: 28, y: 25))
            layer.stroke(shine, with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
        }
        c.stroke(body, with: .color(ink), lineWidth: 2)

        // Ear cups, with soft pads against the head.
        for pad in pads {
            c.fill(pad, with: .color(Color(white: 0.12)))
            c.stroke(pad, with: .color(ink), lineWidth: 1.2)
        }
        for cup in cups {
            c.fill(cup, with: .linearGradient(Gradient(colors: [Color(white: 0.42), Color(white: 0.12)]),
                                              startPoint: CGPoint(x: 0, y: 37), endPoint: CGPoint(x: 0, y: 63)))
            c.stroke(cup, with: .color(ink), lineWidth: 1.6)
        }
        for x in [CGFloat(13.5), 86.5] {
            c.fill(oval(x, 50, 6.5, 6.5), with: .color(color))
            c.stroke(oval(x, 50, 6.5, 6.5), with: .color(ink), lineWidth: 1.2)
        }

        // Brows: level and sure, or lifted when cheering.
        let lift: CGFloat = cheering ? -3.5 : 0
        for side in [CGFloat(-1), 1] {
            var brow = Path()
            brow.move(to: CGPoint(x: 50 + side * 7, y: 40 + lift))
            brow.addQuadCurve(to: CGPoint(x: 50 + side * 17.5, y: 40 + lift), control: CGPoint(x: 50 + side * 12.25, y: 38.6 + lift))
            c.stroke(brow, with: .color(ink), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
        }

        // Eyes: plain ovals with one small glint.
        for x in [CGFloat(38.5), 61.5] {
            c.fill(oval(x, 50, 7, 10), with: .color(ink))
            c.fill(oval(x - 1.3, 47.5, 2.4, 2.4), with: .color(.white.opacity(0.9)))
        }

        // Mouth: a closed smile, a little wider when cheering.
        let reach: CGFloat = cheering ? 13 : 11
        var mouth = Path()
        mouth.move(to: CGPoint(x: 50 - reach, y: 60.5))
        mouth.addCurve(to: CGPoint(x: 50 + reach, y: 60.5),
                       control1: CGPoint(x: 50 - reach * 0.6, y: cheering ? 69 : 67.5),
                       control2: CGPoint(x: 50 + reach * 0.6, y: cheering ? 69 : 67.5))
        c.stroke(mouth, with: .color(ink), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        // Little lines at the corners of the smile.
        for side in [CGFloat(-1), 1] {
            var dimple = Path()
            dimple.move(to: CGPoint(x: 50 + side * (reach + 1.8), y: 58.3))
            dimple.addLine(to: CGPoint(x: 50 + side * (reach + 0.6), y: 62))
            c.stroke(dimple, with: .color(ink), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        }
    }
}

struct Confetti: View {
    @State private var start = Date()
    private let colors: [Color] = [.yellow, .pink, .cyan, .green, .orange, .white]

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSince(start)
                for i in 0..<70 {
                    let seed = Double(i)
                    let delay = seed.truncatingRemainder(dividingBy: 10) * 0.08
                    let fall = max(0, time - delay)
                    let y = -20 + fall * (140 + seed.truncatingRemainder(dividingBy: 7) * 40)
                    guard y < size.height + 20 else { continue }
                    let x = (sin(seed * 78.233) * 0.5 + 0.5) * size.width + sin(time * 2 + seed) * 14
                    var piece = context
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(time * 3 + seed))
                    piece.fill(Path(CGRect(x: -4, y: -6, width: 8, height: 12)), with: .color(colors[i % colors.count]))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A quick left-right wobble, used when a wrong note is played.
struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 8 * sin(animatableData * .pi * 4), y: 0))
    }
}
