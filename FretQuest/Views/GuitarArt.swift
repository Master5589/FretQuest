import SwiftUI

/// Illustrations of an electric and an acoustic guitar, drawn entirely in code
/// with real-world proportions: a 25.5 inch scale double-cutaway solid-body
/// and a dreadnought. Both are generic designs, not copies of any one maker's.
/// The bass is the solid-body with four heavy strings, and the ukulele is the
/// flat-top with four nylon ones.
struct GuitarArtView: View {
    let track: Track

    var body: some View {
        Canvas { context, size in
            GuitarArt.draw(track, in: &context, rect: CGRect(origin: .zero, size: size))
        }
        .aspectRatio(GuitarArt.aspect, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

enum GuitarArt {
    /// Width divided by height of the box the guitar is drawn in.
    static let aspect: CGFloat = 0.40

    /// Maps the drawing's own 0-1 coordinates onto a rectangle on screen.
    struct Space {
        let rect: CGRect
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height) }
        func w(_ v: CGFloat) -> CGFloat { v * rect.width }
        func h(_ v: CGFloat) -> CGFloat { v * rect.height }
        /// A rectangle centred on (x, y); width in units of the box width, height in units of its height.
        func r(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
            CGRect(x: rect.minX + (x - width / 2) * rect.width, y: rect.minY + (y - height / 2) * rect.height,
                   width: width * rect.width, height: height * rect.height)
        }
        /// A circle centred on (x, y) with its radius in units of the box width.
        func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
            let centre = p(x, y), r = w(radius)
            return Path(ellipseIn: CGRect(x: centre.x - r, y: centre.y - r, width: r * 2, height: r * 2))
        }
    }

    static func draw(_ track: Track, in context: inout GraphicsContext, rect: CGRect) {
        // Fit the largest box of the right shape inside the space given.
        let height = min(rect.height, rect.width / aspect)
        let width = height * aspect
        let box = CGRect(x: rect.midX - width / 2, y: rect.midY - height / 2, width: width, height: height)
        count = track.instrument.strings.count
        nylon = track == .ukulele
        switch track {
        case .electric, .bass: electric(&context, Space(rect: box))
        case .acoustic, .ukulele: acoustic(&context, Space(rect: box))
        }
    }

    // MARK: Shared pieces

    /// How many strings the instrument being drawn has, and whether they are nylon. Set by `draw`.
    private static var count = 6
    private static var nylon = false
    /// Where string `i` sits across the neck, in string gaps from the centre line.
    private static func across(_ i: Int) -> CGFloat { CGFloat(i) - CGFloat(count - 1) / 2 }
    /// Strings closer than six are spread a little wider, so four strings fill the same neck.
    private static var spread: CGFloat { count == 6 ? 1 : 1.35 }

    private static let chrome = Gradient(colors: [Color(white: 0.99), Color(white: 0.60), Color(white: 0.93), Color(white: 0.45)])
    private static let ink = Color(red: 0.06, green: 0.04, blue: 0.04)       // the outline round every part
    private static let cream = Color(red: 0.97, green: 0.94, blue: 0.84)
    private static let creamShade = Color(red: 0.82, green: 0.77, blue: 0.63)

    /// A repeatable "random" number between 0 and 1.
    private static func noise(_ seed: Int) -> CGFloat {
        let value = sin(CGFloat(seed) * 12.9898) * 43758.5453
        return value - value.rounded(.down)
    }

    /// Fills a shape and gives it a firm outline, so it reads clearly at any size.
    private static func solid(_ c: inout GraphicsContext, _ path: Path, _ shading: GraphicsContext.Shading, outline: CGFloat = 1) {
        c.fill(path, with: shading)
        c.stroke(path, with: .color(ink), lineWidth: outline)
    }

    private static func metal(_ rect: CGRect) -> GraphicsContext.Shading {
        .linearGradient(chrome, startPoint: rect.origin, endPoint: CGPoint(x: rect.maxX, y: rect.maxY))
    }

    /// The fretboard, its frets and position markers. Frets sit closer together
    /// toward the body, following the twelfth root of two.
    private static func neck(_ c: inout GraphicsContext, _ s: Space, nut: CGFloat, scale: CGFloat, frets: Int,
                             nutHalf: CGFloat, endHalf: CGFloat, wood: [Color], back: Color, doubleAtTwelve: Bool) {
        func fretY(_ n: Int) -> CGFloat { nut + scale * (1 - pow(2, -CGFloat(n) / 12)) }
        let end = fretY(frets) + 0.006
        func half(_ y: CGFloat) -> CGFloat { nutHalf + (endHalf - nutHalf) * (y - nut) / (end - nut) }

        // The neck itself shows as a thin edge either side of the fretboard.
        var edge = Path()
        edge.move(to: s.p(0.5 - nutHalf - 0.009, nut)); edge.addLine(to: s.p(0.5 + nutHalf + 0.009, nut))
        edge.addLine(to: s.p(0.5 + endHalf + 0.009, end)); edge.addLine(to: s.p(0.5 - endHalf - 0.009, end))
        edge.closeSubpath()
        solid(&c, edge, .color(back), outline: 1.2)

        var board = Path()
        board.move(to: s.p(0.5 - nutHalf, nut)); board.addLine(to: s.p(0.5 + nutHalf, nut))
        board.addLine(to: s.p(0.5 + endHalf, end)); board.addLine(to: s.p(0.5 - endHalf, end))
        board.closeSubpath()
        c.fill(board, with: .linearGradient(Gradient(colors: wood), startPoint: s.p(0.5 - endHalf, 0), endPoint: s.p(0.5 + endHalf, 0)))

        // Position markers: pearl dots with a dark rim.
        for fret in [3, 5, 7, 9, 12, 15, 17, 19, 21] where fret <= frets {
            let y = (fretY(fret) + fretY(fret - 1)) / 2
            let spots: [CGFloat] = fret == 12 && doubleAtTwelve ? [0.5 - half(y) * 0.5, 0.5 + half(y) * 0.5] : [0.5]
            for x in spots {
                c.fill(s.circle(x, y, 0.012), with: .color(Color(red: 0.96, green: 0.95, blue: 0.90)))
                c.stroke(s.circle(x, y, 0.012), with: .color(.black.opacity(0.7)), lineWidth: 0.6)
            }
        }

        // Fret wire: a bright bar with a hard shadow below it, so it looks raised.
        let thick = max(1.6, s.h(0.0030))
        for fret in 1...frets {
            let y = fretY(fret), reach = half(y)
            let bar = CGRect(x: s.p(0.5 - reach, 0).x, y: s.p(0, y).y - thick / 2, width: s.w(reach * 2), height: thick)
            c.fill(Path(bar.offsetBy(dx: 0, dy: thick * 0.75)), with: .color(.black.opacity(0.6)))
            c.fill(Path(bar), with: .linearGradient(Gradient(colors: [.white, Color(white: 0.66)]),
                                                    startPoint: bar.origin, endPoint: CGPoint(x: bar.minX, y: bar.maxY)))
        }
        c.stroke(board, with: .color(ink), lineWidth: 0.8)

        // The nut.
        solid(&c, Path(roundedRect: s.r(0.5, nut, nutHalf * 2 + 0.014, 0.008), cornerRadius: 1.2), .color(cream), outline: 0.8)
    }

    /// The strings, from the bridge, over the nut, to their tuning posts.
    private static func strings(_ c: inout GraphicsContext, _ s: Space, bridge: CGFloat, bridgeGap: CGFloat,
                                nut: CGFloat, nutGap: CGFloat, posts: [CGPoint], wound woundColor: Color, plain: Color) {
        for string in 0..<count {
            let offset = across(string) * spread
            var line = Path()
            line.move(to: s.p(0.5 + offset * bridgeGap, bridge))
            line.addLine(to: s.p(0.5 + offset * nutGap, nut))
            line.addLine(to: posts[string])
            let heavy: CGFloat = count == 4 && !nylon ? 0.004 : 0   // bass strings are much thicker
            let thickness = max(0.8, s.w(0.0085 + heavy - CGFloat(string) * 0.0011))
            let isWound = nylon ? false : count == 4 ? true : string < 3
            // A hard shadow just to one side, then the string, then the ridges of a wound string.
            c.stroke(line.offsetBy(dx: thickness / 2 + 0.7, dy: 0), with: .color(.black.opacity(0.55)), lineWidth: max(0.7, thickness * 0.7))
            c.stroke(line, with: .color(isWound ? woundColor : plain), lineWidth: thickness)
            if isWound {
                c.stroke(line, with: .color(.black.opacity(0.16)), style: StrokeStyle(lineWidth: thickness, dash: [0.6, 1.0]))
                c.stroke(line, with: .color(.white.opacity(0.65)), lineWidth: max(0.4, thickness * 0.25))
            }
        }
    }

    private static func screw(_ c: inout GraphicsContext, _ s: Space, _ x: CGFloat, _ y: CGFloat) {
        let head = s.circle(x, y, 0.009)
        c.fill(head, with: .linearGradient(Gradient(colors: [.white, Color(white: 0.50)]), startPoint: s.p(x - 0.009, y - 0.004), endPoint: s.p(x + 0.009, y + 0.004)))
        c.stroke(head, with: .color(ink), lineWidth: 0.6)
        var slot = Path()
        slot.move(to: s.p(x - 0.005, y - 0.0015)); slot.addLine(to: s.p(x + 0.005, y + 0.0015))
        c.stroke(slot, with: .color(ink.opacity(0.8)), lineWidth: 0.6)
    }

    /// A tuning post: a washer, the post, and the slot the string goes through.
    private static func post(_ c: inout GraphicsContext, _ s: Space, _ x: CGFloat, _ y: CGFloat) {
        solid(&c, s.circle(x, y, 0.017), .color(Color(white: 0.72)), outline: 0.7)
        solid(&c, s.circle(x, y, 0.011), .linearGradient(chrome, startPoint: s.p(x - 0.011, y - 0.005), endPoint: s.p(x + 0.011, y + 0.005)), outline: 0.6)
    }

    // MARK: Electric

    private static func electric(_ c: inout GraphicsContext, _ s: Space) {
        let nut: CGFloat = 0.175, scale: CGFloat = 0.655, bridge: CGFloat = 0.83
        let nutGap: CGFloat = 0.0195, bridgeGap: CGFloat = 0.0265
        let light = Color(red: 0.74, green: 0.90, blue: 0.98)
        let paint = Color(red: 0.58, green: 0.80, blue: 0.93)
        let shade = Color(red: 0.34, green: 0.58, blue: 0.76)
        let deep = Color(red: 0.19, green: 0.38, blue: 0.56)
        let maple = Color(red: 0.90, green: 0.72, blue: 0.42)

        // The body: two horns either side of the neck, a waist, and a wide lower half.
        var body = Path()
        body.move(to: s.p(0.42, 0.578))
        body.addCurve(to: s.p(0.33, 0.553), control1: s.p(0.40, 0.585), control2: s.p(0.36, 0.575))
        body.addCurve(to: s.p(0.17, 0.472), control1: s.p(0.30, 0.530), control2: s.p(0.26, 0.478))
        body.addCurve(to: s.p(0.075, 0.575), control1: s.p(0.10, 0.468), control2: s.p(0.06, 0.52))
        body.addCurve(to: s.p(0.14, 0.700), control1: s.p(0.09, 0.63), control2: s.p(0.15, 0.665))
        body.addCurve(to: s.p(0.05, 0.86), control1: s.p(0.13, 0.75), control2: s.p(0.04, 0.79))
        body.addCurve(to: s.p(0.50, 0.985), control1: s.p(0.06, 0.94), control2: s.p(0.25, 0.985))
        body.addCurve(to: s.p(0.95, 0.85), control1: s.p(0.76, 0.985), control2: s.p(0.95, 0.93))
        body.addCurve(to: s.p(0.86, 0.69), control1: s.p(0.95, 0.78), control2: s.p(0.85, 0.74))
        body.addCurve(to: s.p(0.88, 0.575), control1: s.p(0.87, 0.65), control2: s.p(0.92, 0.62))
        body.addCurve(to: s.p(0.79, 0.513), control1: s.p(0.86, 0.54), control2: s.p(0.84, 0.513))
        body.addCurve(to: s.p(0.66, 0.565), control1: s.p(0.74, 0.513), control2: s.p(0.70, 0.545))
        body.addCurve(to: s.p(0.58, 0.578), control1: s.p(0.63, 0.58), control2: s.p(0.60, 0.588))
        body.closeSubpath()

        // The headstock: six tuners in a line, staggered so every string runs straight.
        var head = Path()
        head.move(to: s.p(0.441, 0.175))
        head.addCurve(to: s.p(0.405, 0.160), control1: s.p(0.435, 0.168), control2: s.p(0.415, 0.168))
        head.addLine(to: s.p(0.505, 0.048))
        head.addCurve(to: s.p(0.60, 0.014), control1: s.p(0.525, 0.025), control2: s.p(0.56, 0.012))
        head.addCurve(to: s.p(0.655, 0.06), control1: s.p(0.635, 0.016), control2: s.p(0.66, 0.035))
        head.addCurve(to: s.p(0.559, 0.175), control1: s.p(0.65, 0.11), control2: s.p(0.57, 0.135))
        head.closeSubpath()

        // A tight shadow under the whole instrument.
        var silhouette = body
        silhouette.addPath(head)
        silhouette.addRect(s.r(0.5, 0.40, 0.15, 0.46))
        c.drawLayer { layer in
            layer.addFilter(.shadow(color: .black.opacity(0.55), radius: s.w(0.02), x: s.w(0.02), y: s.w(0.03)))
            layer.fill(silhouette, with: .color(.black))
        }

        // Paint. The edge of the body is rounded over, so it shows as a darker
        // band with a bright line where it meets the flat top.
        c.fill(body, with: .linearGradient(Gradient(colors: [light, paint, shade]), startPoint: s.p(0.15, 0.50), endPoint: s.p(0.95, 1.0)))
        c.drawLayer { layer in
            layer.clip(to: body)
            layer.stroke(body, with: .color(.white.opacity(0.75)), lineWidth: s.w(0.05) + 2.4)
            layer.stroke(body, with: .color(deep), lineWidth: s.w(0.05))
            // Reflections with hard edges, like light from a window on a gloss finish.
            var gleam = Path()
            gleam.move(to: s.p(0.105, 0.80))
            gleam.addQuadCurve(to: s.p(0.215, 0.935), control: s.p(0.095, 0.895))
            gleam.addQuadCurve(to: s.p(0.135, 0.80), control: s.p(0.15, 0.88))
            gleam.closeSubpath()
            layer.fill(gleam, with: .color(.white.opacity(0.75)))
            var glint = Path()
            glint.move(to: s.p(0.115, 0.535))
            glint.addQuadCurve(to: s.p(0.19, 0.495), control: s.p(0.13, 0.497))
            glint.addQuadCurve(to: s.p(0.125, 0.55), control: s.p(0.145, 0.512))
            glint.closeSubpath()
            layer.fill(glint, with: .color(.white.opacity(0.75)))
        }
        c.stroke(body, with: .color(ink), lineWidth: 1.5)

        // The pickguard: white plastic with a black middle layer showing at its bevelled edge.
        var guard_ = Path()
        guard_.move(to: s.p(0.27, 0.575))
        guard_.addCurve(to: s.p(0.412, 0.60), control1: s.p(0.32, 0.56), control2: s.p(0.38, 0.575))
        guard_.addLine(to: s.p(0.412, 0.645)); guard_.addLine(to: s.p(0.588, 0.645)); guard_.addLine(to: s.p(0.588, 0.60))
        guard_.addCurve(to: s.p(0.72, 0.585), control1: s.p(0.62, 0.59), control2: s.p(0.68, 0.565))
        guard_.addCurve(to: s.p(0.80, 0.70), control1: s.p(0.78, 0.61), control2: s.p(0.78, 0.66))
        guard_.addCurve(to: s.p(0.84, 0.84), control1: s.p(0.82, 0.74), control2: s.p(0.87, 0.79))
        guard_.addCurve(to: s.p(0.68, 0.925), control1: s.p(0.82, 0.89), control2: s.p(0.76, 0.925))
        guard_.addCurve(to: s.p(0.63, 0.86), control1: s.p(0.64, 0.925), control2: s.p(0.64, 0.89))
        guard_.addLine(to: s.p(0.63, 0.805)); guard_.addLine(to: s.p(0.37, 0.805))
        guard_.addCurve(to: s.p(0.22, 0.70), control1: s.p(0.30, 0.80), control2: s.p(0.24, 0.75))
        guard_.addCurve(to: s.p(0.27, 0.575), control1: s.p(0.20, 0.65), control2: s.p(0.21, 0.60))
        guard_.closeSubpath()
        c.fill(guard_.offsetBy(dx: 1.2, dy: 1.8), with: .color(.black.opacity(0.45)))
        c.fill(guard_, with: .linearGradient(Gradient(colors: [.white, Color(red: 0.90, green: 0.90, blue: 0.87)]),
                                             startPoint: s.p(0.2, 0.57), endPoint: s.p(0.85, 0.93)))
        c.drawLayer { layer in
            layer.clip(to: guard_)
            layer.stroke(guard_, with: .color(ink), lineWidth: 5.2)
            layer.stroke(guard_, with: .color(.white), lineWidth: 3.2)
        }
        c.stroke(guard_, with: .color(ink), lineWidth: 1)
        for (x, y) in [(0.285, 0.592), (0.395, 0.614), (0.605, 0.614), (0.71, 0.602), (0.782, 0.70), (0.82, 0.83),
                       (0.70, 0.908), (0.39, 0.788), (0.25, 0.70), (0.61, 0.788)] {
            screw(&c, s, x, y)
        }

        // Three single-coil pickups, each with a magnet pole under every string.
        func stringGap(_ y: CGFloat) -> CGFloat { nutGap + (bridgeGap - nutGap) * (y - nut) / (bridge - nut) }
        for (y, tilt) in [(CGFloat(0.672), 0.0), (0.724, 0.0), (0.776, -9.0)] {
            c.drawLayer { layer in
                let centre = s.p(0.5, y)
                layer.translateBy(x: centre.x, y: centre.y)
                layer.rotate(by: .degrees(tilt))
                let cover = CGRect(x: -s.w(0.105), y: -s.h(0.0105), width: s.w(0.21), height: s.h(0.021))
                let shape = Path(roundedRect: cover, cornerRadius: cover.height / 2)
                layer.fill(shape.offsetBy(dx: 1, dy: 1.6), with: .color(.black.opacity(0.5)))
                layer.fill(shape, with: .linearGradient(Gradient(colors: [.white, cream, creamShade]),
                                                        startPoint: CGPoint(x: 0, y: cover.minY), endPoint: CGPoint(x: 0, y: cover.maxY)))
                layer.stroke(shape, with: .color(ink), lineWidth: 0.9)
                for pole in 0..<count {
                    let x = across(pole) * spread * s.w(stringGap(y))
                    let r = max(1.5, s.w(0.0075))
                    let dot = Path(ellipseIn: CGRect(x: x - r, y: -r, width: r * 2, height: r * 2))
                    layer.fill(dot, with: .linearGradient(Gradient(colors: [.white, Color(white: 0.40)]),
                                                          startPoint: CGPoint(x: x - r, y: -r), endPoint: CGPoint(x: x + r, y: r)))
                    layer.stroke(dot, with: .color(ink), lineWidth: 0.5)
                }
            }
        }

        // The bridge: a chrome plate with six adjustable saddles and their screws.
        let plate = s.r(0.5, 0.840, 0.22, 0.050)
        c.fill(Path(roundedRect: plate.offsetBy(dx: 1.2, dy: 2), cornerRadius: 2), with: .color(.black.opacity(0.5)))
        solid(&c, Path(roundedRect: plate, cornerRadius: 2), metal(plate))
        for string in 0..<count {
            let x = 0.5 + across(string) * spread * bridgeGap
            let saddle = s.r(x, 0.832, 0.021, 0.020)
            solid(&c, Path(roundedRect: saddle, cornerRadius: 1.2),
                  .linearGradient(Gradient(colors: [.white, Color(white: 0.58)]), startPoint: saddle.origin, endPoint: CGPoint(x: saddle.minX, y: saddle.maxY)),
                  outline: 0.7)
            var spring = Path()
            spring.move(to: s.p(x, 0.843)); spring.addLine(to: s.p(x, 0.856))
            c.stroke(spring, with: .color(ink.opacity(0.75)), style: StrokeStyle(lineWidth: max(1, s.w(0.007)), dash: [1, 1]))
            c.fill(s.circle(x, 0.859, 0.006), with: .color(Color(white: 0.30)))
        }

        // Volume and two tone knobs, each with a ridged skirt and a pointer.
        for (x, y, turn) in [(0.72, 0.797, 0.6), (0.775, 0.846, 2.2), (0.735, 0.895, 1.4)] as [(CGFloat, CGFloat, Double)] {
            let centre = s.p(x, y)
            c.fill(s.circle(x + 0.006, y + 0.003, 0.035), with: .color(.black.opacity(0.5)))
            solid(&c, s.circle(x, y, 0.035), .linearGradient(Gradient(colors: [.white, cream, creamShade]),
                                                             startPoint: s.p(x - 0.03, y - 0.012), endPoint: s.p(x + 0.03, y + 0.014)))
            for tick in 0..<12 {
                let angle = Double(tick) * .pi / 6
                var mark = Path()
                mark.move(to: CGPoint(x: centre.x + cos(angle) * s.w(0.026), y: centre.y + sin(angle) * s.w(0.026)))
                mark.addLine(to: CGPoint(x: centre.x + cos(angle) * s.w(0.033), y: centre.y + sin(angle) * s.w(0.033)))
                c.stroke(mark, with: .color(ink.opacity(0.7)), lineWidth: 0.6)
            }
            solid(&c, s.circle(x, y, 0.019), .color(.white), outline: 0.7)
            var pointer = Path()
            pointer.move(to: centre)
            pointer.addLine(to: CGPoint(x: centre.x + cos(turn) * s.w(0.018), y: centre.y + sin(turn) * s.w(0.018)))
            c.stroke(pointer, with: .color(ink), lineWidth: 1)
        }

        // The pickup selector, the tremolo arm and the output jack.
        var slot = Path()
        slot.move(to: s.p(0.675, 0.742)); slot.addLine(to: s.p(0.735, 0.700))
        c.stroke(slot, with: .color(ink), style: StrokeStyle(lineWidth: s.w(0.014), lineCap: .round))
        solid(&c, s.circle(0.715, 0.714, 0.015), .color(.white), outline: 0.8)

        var arm = Path()
        arm.move(to: s.p(0.612, 0.848))
        arm.addQuadCurve(to: s.p(0.655, 0.955), control: s.p(0.66, 0.89))
        c.stroke(arm, with: .color(ink), style: StrokeStyle(lineWidth: s.w(0.013) + 1.6, lineCap: .round))
        c.stroke(arm, with: .color(Color(white: 0.88)), style: StrokeStyle(lineWidth: s.w(0.013), lineCap: .round))
        solid(&c, s.circle(0.655, 0.955, 0.015), .color(.white), outline: 0.8)

        c.drawLayer { layer in
            let centre = s.p(0.82, 0.912)
            layer.translateBy(x: centre.x, y: centre.y)
            layer.rotate(by: .degrees(-35))
            let jack = CGRect(x: -s.w(0.05), y: -s.w(0.026), width: s.w(0.10), height: s.w(0.052))
            layer.fill(Path(ellipseIn: jack), with: metal(jack))
            layer.stroke(Path(ellipseIn: jack), with: .color(ink), lineWidth: 0.9)
            layer.fill(Path(ellipseIn: jack.insetBy(dx: s.w(0.03), dy: s.w(0.012))), with: .color(ink))
        }

        // Neck and fretboard.
        neck(&c, s, nut: nut, scale: scale, frets: 21, nutHalf: 0.059, endHalf: 0.079,
             wood: [Color(red: 0.22, green: 0.12, blue: 0.07), Color(red: 0.38, green: 0.22, blue: 0.13), Color(red: 0.20, green: 0.11, blue: 0.06)],
             back: maple, doubleAtTwelve: true)

        // Headstock, tuning posts and their buttons.
        solid(&c, head, .linearGradient(Gradient(colors: [Color(red: 0.98, green: 0.83, blue: 0.54), maple]),
                                        startPoint: s.p(0.40, 0.02), endPoint: s.p(0.66, 0.17)), outline: 1.4)
        var posts: [CGPoint] = []
        for string in 0..<count {
            let step = CGFloat(5) / CGFloat(count - 1)   // spread the posts along the same edge
            let x = 0.451 + CGFloat(string) * step * nutGap, y = 0.150 - CGFloat(string) * step * 0.021
            let edgeX = 0.405 + (0.160 - y) / (0.160 - 0.048) * 0.10
            var shaft = Path()
            shaft.move(to: s.p(edgeX + 0.004, y)); shaft.addLine(to: s.p(edgeX - 0.05, y))
            c.stroke(shaft, with: .color(ink), lineWidth: max(1.6, s.w(0.008)) + 1.2)
            c.stroke(shaft, with: .color(Color(white: 0.80)), lineWidth: max(1.6, s.w(0.008)))
            let button = s.r(edgeX - 0.068, y, 0.052, 0.015)
            solid(&c, Path(roundedRect: button, cornerRadius: button.height / 2),
                  .linearGradient(chrome, startPoint: button.origin, endPoint: CGPoint(x: button.minX, y: button.maxY)), outline: 0.8)
            post(&c, s, x, y)
            posts.append(s.p(x, y))
        }

        strings(&c, s, bridge: 0.832, bridgeGap: bridgeGap, nut: nut, nutGap: nutGap, posts: posts,
                wound: Color(white: 0.80), plain: Color(white: 0.97))

        // String trees hold the thin strings down behind the nut.
        for (x, y) in [(0.5335, 0.128), (0.497, 0.150)] {
            solid(&c, Path(roundedRect: s.r(x, y, 0.034, 0.006), cornerRadius: 1), .color(Color(white: 0.85)), outline: 0.6)
        }

        // Strap buttons.
        solid(&c, s.circle(0.165, 0.480, 0.014), .linearGradient(chrome, startPoint: s.p(0.15, 0.47), endPoint: s.p(0.18, 0.49)), outline: 0.8)
        solid(&c, s.circle(0.50, 0.984, 0.014), .linearGradient(chrome, startPoint: s.p(0.49, 0.98), endPoint: s.p(0.51, 0.99)), outline: 0.8)
    }

    // MARK: Acoustic

    private static func acoustic(_ c: inout GraphicsContext, _ s: Space) {
        let nut: CGFloat = 0.175, scale: CGFloat = 0.605, saddle: CGFloat = 0.780
        let nutGap: CGFloat = 0.0185, bridgeGap: CGFloat = 0.0275
        let mahogany = Color(red: 0.42, green: 0.21, blue: 0.12)
        let ebony = Color(red: 0.13, green: 0.08, blue: 0.06)

        // A dreadnought: square shoulders, a shallow waist and a broad lower bout.
        var body = Path()
        body.move(to: s.p(0.42, 0.512))
        body.addCurve(to: s.p(0.14, 0.575), control1: s.p(0.30, 0.508), control2: s.p(0.16, 0.515))
        body.addCurve(to: s.p(0.17, 0.675), control1: s.p(0.125, 0.615), control2: s.p(0.165, 0.645))
        body.addCurve(to: s.p(0.02, 0.85), control1: s.p(0.175, 0.72), control2: s.p(0.02, 0.76))
        body.addCurve(to: s.p(0.50, 0.989), control1: s.p(0.02, 0.95), control2: s.p(0.28, 0.989))
        body.addCurve(to: s.p(0.98, 0.85), control1: s.p(0.72, 0.989), control2: s.p(0.98, 0.95))
        body.addCurve(to: s.p(0.83, 0.675), control1: s.p(0.98, 0.76), control2: s.p(0.825, 0.72))
        body.addCurve(to: s.p(0.86, 0.575), control1: s.p(0.835, 0.645), control2: s.p(0.875, 0.615))
        body.addCurve(to: s.p(0.58, 0.512), control1: s.p(0.84, 0.515), control2: s.p(0.70, 0.508))
        body.closeSubpath()

        var head = Path()
        head.move(to: s.p(0.446, 0.175))
        head.addCurve(to: s.p(0.395, 0.145), control1: s.p(0.44, 0.165), control2: s.p(0.40, 0.165))
        head.addLine(to: s.p(0.378, 0.035))
        head.addQuadCurve(to: s.p(0.50, 0.012), control: s.p(0.42, 0.030))
        head.addQuadCurve(to: s.p(0.622, 0.035), control: s.p(0.58, 0.030))
        head.addLine(to: s.p(0.605, 0.145))
        head.addCurve(to: s.p(0.554, 0.175), control1: s.p(0.60, 0.165), control2: s.p(0.56, 0.165))
        head.closeSubpath()

        var silhouette = body
        silhouette.addPath(head)
        silhouette.addRect(s.r(0.5, 0.36, 0.14, 0.38))
        c.drawLayer { layer in
            layer.addFilter(.shadow(color: .black.opacity(0.55), radius: s.w(0.02), x: s.w(0.02), y: s.w(0.03)))
            layer.fill(silhouette, with: .color(.black))
        }

        // The spruce top: pale, with fine straight grain running the length of the body.
        c.fill(body, with: .linearGradient(
            Gradient(colors: [Color(red: 0.98, green: 0.87, blue: 0.60), Color(red: 0.91, green: 0.73, blue: 0.42)]),
            startPoint: s.p(0.2, 0.52), endPoint: s.p(0.85, 0.98)))
        let bindingWidth = max(2.4, s.w(0.014))
        c.drawLayer { layer in
            layer.clip(to: body)
            var x = s.rect.minX
            var line = 0
            while x < s.rect.maxX {
                var grain = Path()
                grain.move(to: CGPoint(x: x, y: s.p(0, 0.50).y)); grain.addLine(to: CGPoint(x: x + noise(line) * 2 - 1, y: s.rect.maxY))
                layer.stroke(grain, with: .color(Color(red: 0.50, green: 0.30, blue: 0.08).opacity(0.10 + noise(line + 99) * 0.22)), lineWidth: 0.6)
                x += 1.8 + noise(line + 7) * 1.8
                line += 1
            }
            // Binding: a cream strip round the edge, with dark and light inlaid lines inside it.
            layer.stroke(body, with: .color(ink), lineWidth: bindingWidth * 2 + 8.4)
            layer.stroke(body, with: .color(cream), lineWidth: bindingWidth * 2 + 5.6)
            layer.stroke(body, with: .color(ink), lineWidth: bindingWidth * 2 + 2.8)
            layer.stroke(body, with: .color(cream), lineWidth: bindingWidth * 2)
        }
        c.stroke(body, with: .color(ink), lineWidth: 1.5)

        // Rosette rings, then the sound hole with the inside of the body showing at one edge.
        for (radius, color, width) in [(CGFloat(0.172), ink, CGFloat(1.0)), (0.164, cream, 2.0), (0.156, ink, 1.0),
                                       (0.148, Color(red: 0.25, green: 0.55, blue: 0.50), 1.6), (0.140, ink, 1.0), (0.134, cream, 1.2)] {
            c.stroke(s.circle(0.5, 0.635, radius), with: .color(color), lineWidth: width)
        }
        let hole = s.circle(0.5, 0.635, 0.118)
        c.fill(hole, with: .color(Color(red: 0.36, green: 0.20, blue: 0.10)))
        c.drawLayer { layer in
            layer.clip(to: hole)
            layer.fill(s.circle(0.488, 0.630, 0.118), with: .color(Color(red: 0.05, green: 0.03, blue: 0.02)))
        }
        c.stroke(hole, with: .color(ink), lineWidth: 1.2)

        // A tortoiseshell pickguard hugging the sound hole.
        let centre = s.p(0.5, 0.635)
        var tortoise = Path()
        tortoise.addArc(center: centre, radius: s.w(0.178), startAngle: .degrees(-62), endAngle: .degrees(72), clockwise: false)
        tortoise.addCurve(to: s.p(0.73, 0.73), control1: s.p(0.60, 0.735), control2: s.p(0.68, 0.74))
        tortoise.addCurve(to: s.p(0.79, 0.645), control1: s.p(0.78, 0.72), control2: s.p(0.80, 0.68))
        tortoise.addCurve(to: CGPoint(x: centre.x + s.w(0.178) * cos(-62 * .pi / 180), y: centre.y + s.w(0.178) * sin(-62 * .pi / 180)),
                          control1: s.p(0.78, 0.60), control2: s.p(0.68, 0.572))
        tortoise.closeSubpath()
        c.fill(tortoise.offsetBy(dx: 1, dy: 1.5), with: .color(.black.opacity(0.4)))
        c.fill(tortoise, with: .color(Color(red: 0.26, green: 0.06, blue: 0.03)))
        c.drawLayer { layer in
            layer.clip(to: tortoise)
            for spot in 0..<40 {
                let x = 0.56 + noise(spot) * 0.24, y = 0.57 + noise(spot + 50) * 0.17
                let blotch = s.r(x, y, 0.02 + noise(spot + 20) * 0.045, 0.006 + noise(spot + 31) * 0.012)
                layer.fill(Path(ellipseIn: blotch), with: .color(Color(red: 0.90, green: 0.42, blue: 0.10).opacity(0.35 + noise(spot + 70) * 0.5)))
            }
            layer.stroke(tortoise, with: .color(.white.opacity(0.35)), lineWidth: 2.4)
        }
        c.stroke(tortoise, with: .color(ink), lineWidth: 1)

        // Bridge, saddle and pins.
        var bridge = Path()
        bridge.move(to: s.p(0.31, 0.774))
        bridge.addLine(to: s.p(0.69, 0.774))
        bridge.addQuadCurve(to: s.p(0.69, 0.798), control: s.p(0.715, 0.786))
        bridge.addQuadCurve(to: s.p(0.31, 0.798), control: s.p(0.50, 0.822))
        bridge.addQuadCurve(to: s.p(0.31, 0.774), control: s.p(0.285, 0.786))
        bridge.closeSubpath()
        c.fill(bridge.offsetBy(dx: 1.2, dy: 2), with: .color(.black.opacity(0.5)))
        solid(&c, bridge, .linearGradient(Gradient(colors: [Color(red: 0.30, green: 0.19, blue: 0.13), ebony]),
                                          startPoint: s.p(0.5, 0.774), endPoint: s.p(0.5, 0.81)), outline: 1.2)
        var saddleLine = Path()
        saddleLine.move(to: s.p(0.405, saddle + 0.002)); saddleLine.addLine(to: s.p(0.595, saddle - 0.002))
        c.stroke(saddleLine, with: .color(ink), style: StrokeStyle(lineWidth: max(2, s.h(0.004)) + 1.2, lineCap: .round))
        c.stroke(saddleLine, with: .color(.white), style: StrokeStyle(lineWidth: max(2, s.h(0.004)), lineCap: .round))
        for pin in 0..<count {
            let x = 0.5 + across(pin) * spread * bridgeGap
            solid(&c, s.circle(x, 0.797, 0.011), .color(.white), outline: 0.7)
            c.fill(s.circle(x, 0.797, 0.004), with: .color(ink))
        }

        // Neck and fretboard.
        neck(&c, s, nut: nut, scale: scale, frets: 20, nutHalf: 0.054, endHalf: 0.072,
             wood: [Color(red: 0.12, green: 0.08, blue: 0.07), Color(red: 0.22, green: 0.15, blue: 0.12), Color(red: 0.10, green: 0.06, blue: 0.05)],
             back: mahogany, doubleAtTwelve: true)

        // Headstock: a dark face with a cream edge, and three tuners a side.
        c.fill(head, with: .linearGradient(Gradient(colors: [Color(red: 0.30, green: 0.18, blue: 0.12), ebony]),
                                           startPoint: s.p(0.38, 0.02), endPoint: s.p(0.62, 0.17)))
        c.drawLayer { layer in
            layer.clip(to: head)
            layer.stroke(head, with: .color(cream), lineWidth: max(3, s.w(0.016)))
        }
        c.stroke(head, with: .color(ink), lineWidth: 1.4)
        var posts = [CGPoint](repeating: .zero, count: count)
        // The outer strings go to the posts nearest the nut, so no two strings cross.
        for row in 0..<(count / 2) {
            let y = 0.135 - CGFloat(row) * 0.042
            for (side, string) in [(CGFloat(-1), row), (1, count - 1 - row)] {
                let x = 0.5 + side * 0.058
                var shaft = Path()
                shaft.move(to: s.p(0.5 + side * 0.105, y)); shaft.addLine(to: s.p(0.5 + side * 0.15, y))
                c.stroke(shaft, with: .color(ink), lineWidth: max(1.6, s.w(0.008)) + 1.2)
                c.stroke(shaft, with: .color(Color(white: 0.80)), lineWidth: max(1.6, s.w(0.008)))
                let button = s.r(0.5 + side * 0.168, y, 0.048, 0.019)
                solid(&c, Path(ellipseIn: button), .linearGradient(chrome, startPoint: button.origin, endPoint: CGPoint(x: button.minX, y: button.maxY)), outline: 0.8)
                post(&c, s, x, y)
                posts[string] = s.p(x, y)
            }
        }

        strings(&c, s, bridge: saddle, bridgeGap: bridgeGap, nut: nut, nutGap: nutGap, posts: posts,
                wound: Color(red: 0.86, green: 0.66, blue: 0.34), plain: nylon ? Color(red: 0.97, green: 0.95, blue: 0.88) : Color(white: 0.97))

        solid(&c, s.circle(0.50, 0.988, 0.013), .linearGradient(chrome, startPoint: s.p(0.49, 0.98), endPoint: s.p(0.51, 0.99)), outline: 0.8)
    }
}
