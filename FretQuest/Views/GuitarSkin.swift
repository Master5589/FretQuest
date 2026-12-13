import SwiftUI

/// A look for the on-screen fretboard, bought with coins in the shop.
/// Each one nods to a famous style or era of guitar, without copying any one instrument.
struct GuitarSkin: Identifiable, Equatable {
    enum Inlay { case dots, blocks, triangles, stars }

    let id: String
    let name: String
    let story: String          // the style or era it is inspired by
    let boardTop: Color        // fretboard wood, top edge
    let boardBottom: Color     // fretboard wood, bottom edge
    let edge: Color?           // binding along both edges of the neck
    let fretWire: Color
    let nut: Color
    let strings: Color
    let inlay: Color
    let inlayStyle: Inlay
    var polkaDots = false      // a field of small dots across the whole board
    var rainbow = false        // a painted rainbow instead of plain wood
    let price: Int

    static let all = [
        GuitarSkin(id: "rosewood", name: "Rosewood Classic",
                   story: "Dark rosewood with pearl dots: the fretboard most guitars have worn since the 1960s.",
                   boardTop: Color(red: 0.36, green: 0.22, blue: 0.13), boardBottom: Color(red: 0.22, green: 0.13, blue: 0.08),
                   edge: nil, fretWire: Color(white: 0.72), nut: Color(white: 0.95),
                   strings: Color(red: 0.90, green: 0.86, blue: 0.74),
                   inlay: .white.opacity(0.28), inlayStyle: .dots, price: 0),

        GuitarSkin(id: "maple", name: "Maple Fifties",
                   story: "Pale maple with black dots, like the first solid-body electrics of the early 1950s.",
                   boardTop: Color(red: 0.93, green: 0.80, blue: 0.56), boardBottom: Color(red: 0.84, green: 0.68, blue: 0.42),
                   edge: nil, fretWire: Color(white: 0.55), nut: Color(white: 0.20),
                   strings: Color(white: 0.35),
                   inlay: .black.opacity(0.75), inlayStyle: .dots, price: 60),

        GuitarSkin(id: "surf", name: "Seafoam Surf",
                   story: "Rosewood trimmed in seafoam green, after the pastel car-paint finishes surf bands loved in the early 1960s.",
                   boardTop: Color(red: 0.33, green: 0.20, blue: 0.13), boardBottom: Color(red: 0.21, green: 0.12, blue: 0.08),
                   edge: Color(red: 0.56, green: 0.90, blue: 0.78), fretWire: Color(white: 0.75), nut: Color(white: 0.95),
                   strings: Color(red: 0.92, green: 0.90, blue: 0.82),
                   inlay: Color(red: 0.88, green: 0.82, blue: 0.68), inlayStyle: .dots, price: 110),

        GuitarSkin(id: "sunburst", name: "Sunburst Blues",
                   story: "Cream binding and pearl block inlays, in the manner of the big hollow guitars the blues greats played.",
                   boardTop: Color(red: 0.30, green: 0.17, blue: 0.10), boardBottom: Color(red: 0.16, green: 0.09, blue: 0.05),
                   edge: Color(red: 0.96, green: 0.90, blue: 0.72), fretWire: Color(white: 0.78), nut: Color(red: 0.96, green: 0.92, blue: 0.80),
                   strings: Color(red: 0.92, green: 0.88, blue: 0.76),
                   inlay: Color(red: 0.93, green: 0.92, blue: 0.86).opacity(0.85), inlayStyle: .blocks, price: 160),

        GuitarSkin(id: "gold", name: "Gold Rush",
                   story: "Gold frets and gold trim, a nod to the gold-painted solid-bodies of the early 1950s.",
                   boardTop: Color(red: 0.26, green: 0.15, blue: 0.09), boardBottom: Color(red: 0.14, green: 0.08, blue: 0.05),
                   edge: Color(red: 0.86, green: 0.68, blue: 0.24), fretWire: Color(red: 0.90, green: 0.74, blue: 0.32), nut: Color(red: 0.97, green: 0.93, blue: 0.80),
                   strings: Color(red: 0.95, green: 0.86, blue: 0.56),
                   inlay: Color(red: 0.95, green: 0.82, blue: 0.42).opacity(0.9), inlayStyle: .blocks, price: 210),

        GuitarSkin(id: "shred", name: "Ebony Shred",
                   story: "Jet-black ebony, sharp fin inlays and neon trim: the pointy, high-speed guitars of 1980s metal.",
                   boardTop: Color(red: 0.10, green: 0.10, blue: 0.12), boardBottom: Color(red: 0.03, green: 0.03, blue: 0.04),
                   edge: Color(red: 0.55, green: 1.0, blue: 0.20), fretWire: Color(white: 0.85), nut: Color(white: 0.92),
                   strings: Color(white: 0.88),
                   inlay: Color(red: 0.55, green: 1.0, blue: 0.20).opacity(0.9), inlayStyle: .triangles, price: 260),

        GuitarSkin(id: "polka", name: "Polka Dot",
                   story: "Black with white polka dots, a pattern worn by guitars in both Chicago blues and heavy metal.",
                   boardTop: Color(red: 0.08, green: 0.08, blue: 0.09), boardBottom: Color(red: 0.04, green: 0.04, blue: 0.05),
                   edge: .white, fretWire: Color(white: 0.80), nut: .white,
                   strings: Color(white: 0.90),
                   inlay: .clear, inlayStyle: .dots, polkaDots: true, price: 310),

        GuitarSkin(id: "psychedelic", name: "Psychedelic Sixties",
                   story: "A hand-painted rainbow, after the guitars that players decorated themselves in the summer of 1967.",
                   boardTop: .purple, boardBottom: .orange,
                   edge: Color(red: 1.0, green: 0.85, blue: 0.20), fretWire: Color(white: 0.92), nut: .white,
                   strings: .white,
                   inlay: .white.opacity(0.9), inlayStyle: .stars, rainbow: true, price: 360),

        GuitarSkin(id: "koa", name: "Island Koa",
                   story: "Golden koa wood with shell dots, the warm look of a Hawaiian ukulele.",
                   boardTop: Color(red: 0.62, green: 0.36, blue: 0.16), boardBottom: Color(red: 0.44, green: 0.24, blue: 0.10),
                   edge: Color(red: 0.95, green: 0.90, blue: 0.78), fretWire: Color(white: 0.80), nut: Color(white: 0.96),
                   strings: Color(red: 0.96, green: 0.95, blue: 0.90),
                   inlay: Color(red: 0.85, green: 0.95, blue: 0.92).opacity(0.85), inlayStyle: .dots, price: 420),

        GuitarSkin(id: "tortoise", name: "Tortoiseshell",
                   story: "Rosewood with mottled tortoiseshell binding, like the jangly twelve-strings of the mid-sixties.",
                   boardTop: Color(red: 0.30, green: 0.18, blue: 0.11), boardBottom: Color(red: 0.18, green: 0.10, blue: 0.06),
                   edge: Color(red: 0.55, green: 0.28, blue: 0.10), fretWire: Color(white: 0.76), nut: Color(red: 0.97, green: 0.94, blue: 0.84),
                   strings: Color(red: 0.92, green: 0.88, blue: 0.76),
                   inlay: Color(red: 0.95, green: 0.90, blue: 0.78).opacity(0.85), inlayStyle: .triangles, price: 480),

        GuitarSkin(id: "pearl", name: "Arctic Pearl",
                   story: "White-painted neck with pearl blocks, after the glossy white guitars of glam rock.",
                   boardTop: Color(white: 0.94), boardBottom: Color(white: 0.80),
                   edge: Color(white: 0.30), fretWire: Color(white: 0.55), nut: Color(white: 0.25),
                   strings: Color(white: 0.40),
                   inlay: Color(red: 0.70, green: 0.80, blue: 0.95), inlayStyle: .blocks, price: 540),

        GuitarSkin(id: "cherry", name: "Cherry Bomb",
                   story: "Deep cherry red with gold stars, for the stage lights of a big arena encore.",
                   boardTop: Color(red: 0.55, green: 0.06, blue: 0.10), boardBottom: Color(red: 0.30, green: 0.02, blue: 0.05),
                   edge: Color(red: 0.95, green: 0.80, blue: 0.35), fretWire: Color(red: 0.92, green: 0.80, blue: 0.45), nut: .white,
                   strings: Color(white: 0.92),
                   inlay: Color(red: 1.0, green: 0.84, blue: 0.40), inlayStyle: .stars, price: 600),
    ]
}

/// A small swatch of a skin's fretboard, for the shop.
struct SkinSwatch: View {
    let skin: GuitarSkin

    var body: some View {
        Canvas { context, size in
            NeckPainter(skin: skin).paint(in: &context, board: CGRect(origin: .zero, size: size),
                                          fretXs: [size.width * 0.33, size.width * 0.66],
                                          inlayXs: [size.width * 0.5],
                                          stringYs: (0..<6).map { (CGFloat($0) + 0.5) * size.height / 6 },   // a swatch always shows six
                                          nutX: nil)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Draws a fretboard in a given skin, with wood grain, raised fret wire,
/// pearl inlays and wound strings. Shared by the stage fretboard, the shop
/// swatch and the pedal lab.
struct NeckPainter {
    let skin: GuitarSkin

    /// A repeatable "random" number between 0 and 1.
    private func noise(_ seed: Int) -> CGFloat {
        let value = sin(CGFloat(seed) * 12.9898) * 43758.5453
        return value - value.rounded(.down)
    }

    /// `stringsEndX` lets the strings run on past the end of the board, over a guitar body.
    func paint(in context: inout GraphicsContext, board: CGRect, fretXs: [CGFloat], inlayXs: [CGFloat],
               stringYs: [CGFloat], nutX: CGFloat?, stringsEndX: CGFloat? = nil) {
        let shape = Path(roundedRect: board, cornerRadius: 8)

        // The wood.
        if skin.rainbow {
            context.fill(shape, with: .linearGradient(
                Gradient(colors: [.red, .orange, .yellow, .green, .blue, .purple]),
                startPoint: CGPoint(x: board.minX, y: board.minY), endPoint: CGPoint(x: board.maxX, y: board.maxY)))
            context.fill(shape, with: .color(.black.opacity(0.35)))   // toned down so the dots stay readable
        } else {
            context.fill(shape, with: .linearGradient(
                Gradient(colors: [skin.boardTop, skin.boardBottom]),
                startPoint: board.origin, endPoint: CGPoint(x: board.minX, y: board.maxY)))
        }

        context.drawLayer { layer in
            layer.clip(to: shape)

            // Grain: long, slightly wavy streaks running along the neck.
            var y = board.minY + 1
            var streak = 0
            while y < board.maxY {
                var line = Path()
                line.move(to: CGPoint(x: board.minX, y: y))
                var x = board.minX
                while x < board.maxX {
                    x += 40
                    line.addLine(to: CGPoint(x: x, y: y + (noise(streak * 31 + Int(x)) - 0.5) * 2.4))
                }
                let dark = streak.isMultiple(of: 3)
                layer.stroke(line, with: .color((dark ? Color.black : .white).opacity(dark ? 0.10 + noise(streak) * 0.16 : 0.03 + noise(streak) * 0.05)),
                             lineWidth: 0.5 + noise(streak + 5) * 1.1)
                y += 1.5 + noise(streak + 11) * 2.6
                streak += 1
            }

            if skin.polkaDots {
                var row = 0
                var dotY = board.minY + 12
                while dotY < board.maxY {
                    var dotX = board.minX + (row.isMultiple(of: 2) ? 12 : 26)
                    while dotX < board.maxX {
                        layer.fill(Path(ellipseIn: CGRect(x: dotX - 4, y: dotY - 4, width: 8, height: 8)), with: .color(.white.opacity(0.8)))
                        dotX += 28
                    }
                    dotY += 22
                    row += 1
                }
            }

            // A fretboard is gently curved, so it is darker toward both edges.
            layer.fill(Path(board), with: .linearGradient(
                Gradient(stops: [.init(color: .black.opacity(0.38), location: 0), .init(color: .clear, location: 0.22),
                                 .init(color: .clear, location: 0.74), .init(color: .black.opacity(0.42), location: 1)]),
                startPoint: board.origin, endPoint: CGPoint(x: board.minX, y: board.maxY)))
        }

        // Position markers, with a soft sheen like mother-of-pearl.
        for x in inlayXs {
            let centre = CGPoint(x: x, y: board.midY)
            let mark: Path
            switch skin.inlayStyle {
            case .dots:
                mark = Path(ellipseIn: CGRect(x: centre.x - 7.5, y: centre.y - 7.5, width: 15, height: 15))
            case .blocks:
                mark = Path(roundedRect: CGRect(x: centre.x - 11, y: centre.y - 26, width: 22, height: 52), cornerRadius: 3)
            case .triangles:
                var fin = Path()
                fin.move(to: CGPoint(x: centre.x - 12, y: board.maxY - 4))
                fin.addLine(to: CGPoint(x: centre.x + 12, y: board.maxY - 4))
                fin.addLine(to: CGPoint(x: centre.x + 12, y: centre.y - 10))
                fin.closeSubpath()
                mark = fin
            case .stars:
                var star = Path()
                for point in 0..<10 {
                    let angle = CGFloat(point) * .pi / 5 - .pi / 2
                    let radius: CGFloat = point.isMultiple(of: 2) ? 11 : 5
                    let spot = CGPoint(x: centre.x + cos(angle) * radius, y: centre.y + sin(angle) * radius)
                    if point == 0 { star.move(to: spot) } else { star.addLine(to: spot) }
                }
                star.closeSubpath()
                mark = star
            }
            context.fill(mark, with: .color(skin.inlay))
            context.stroke(mark, with: .color(.black.opacity(0.6)), lineWidth: 1)
            context.drawLayer { layer in
                layer.clip(to: mark)
                layer.fill(Path(ellipseIn: CGRect(x: centre.x - 9, y: centre.y - 12, width: 12, height: 10)), with: .color(.white.opacity(0.35)))
            }
        }

        // Binding along the edges.
        if let edge = skin.edge {
            context.fill(Path(CGRect(x: board.minX, y: board.minY, width: board.width, height: 3)), with: .color(edge))
            context.fill(Path(CGRect(x: board.minX, y: board.maxY - 3, width: board.width, height: 3)), with: .color(edge))
        }

        // Fret wire: rounded metal with a shadow on one side and a highlight down the middle.
        for x in fretXs {
            context.fill(Path(CGRect(x: x + 2, y: board.minY, width: 2.5, height: board.height)), with: .color(.black.opacity(0.55)))
            context.fill(Path(CGRect(x: x - 2.5, y: board.minY, width: 5, height: board.height)), with: .color(.black.opacity(0.85)))
            context.fill(Path(CGRect(x: x - 2, y: board.minY, width: 4, height: board.height)), with: .color(skin.fretWire))
            context.fill(Path(CGRect(x: x - 2, y: board.minY, width: 4, height: board.height)), with: .linearGradient(
                Gradient(colors: [.black.opacity(0.30), .white.opacity(0.9), .black.opacity(0.25)]),
                startPoint: CGPoint(x: x - 2, y: 0), endPoint: CGPoint(x: x + 2, y: 0)))
        }

        // The nut, with a slot for each string.
        if let nutX {
            let nut = CGRect(x: nutX - 4, y: board.minY, width: 8, height: board.height)
            context.fill(Path(roundedRect: nut, cornerRadius: 1.5), with: .color(skin.nut))
            context.fill(Path(roundedRect: nut, cornerRadius: 1.5), with: .linearGradient(
                Gradient(colors: [.white.opacity(0.5), .clear, .black.opacity(0.30)]),
                startPoint: CGPoint(x: nut.minX, y: 0), endPoint: CGPoint(x: nut.maxX, y: 0)))
            context.stroke(Path(roundedRect: nut, cornerRadius: 1.5), with: .color(.black.opacity(0.85)), lineWidth: 1)
            for y in stringYs {
                context.fill(Path(CGRect(x: nut.minX, y: y - 1.5, width: nut.width, height: 3)), with: .color(.black.opacity(0.45)))
            }
        }

        // Strings: each casts a shadow on the wood and has a line of light along
        // its top. The three low strings are wound, so they carry fine ridges.
        // `stringYs` runs from the top of the drawing down, thin string first.
        for (row, y) in stringYs.enumerated() {
            let thickness = 1.5 + CGFloat(row) * 0.46
            let width = stringsEndX ?? board.maxX
            context.fill(Path(CGRect(x: board.minX, y: y - thickness / 2 + 2.2, width: width - board.minX, height: thickness)),
                         with: .color(.black.opacity(0.45)))
            context.fill(Path(CGRect(x: 0, y: y - thickness / 2 - 0.4, width: width, height: thickness + 0.8)), with: .color(.black.opacity(0.7)))
            context.fill(Path(CGRect(x: 0, y: y - thickness / 2, width: width, height: thickness)), with: .color(skin.strings))
            context.fill(Path(CGRect(x: 0, y: y + thickness * 0.12, width: width, height: thickness * 0.38)), with: .color(.black.opacity(0.28)))
            context.fill(Path(CGRect(x: 0, y: y - thickness / 2, width: width, height: max(0.6, thickness * 0.28))), with: .color(.white.opacity(0.55)))
            if row >= 3 {
                var ridges = Path()
                var x: CGFloat = 0
                while x < width {
                    ridges.addRect(CGRect(x: x, y: y - thickness / 2, width: 0.7, height: thickness))
                    x += 2.4
                }
                context.fill(ridges, with: .color(.black.opacity(0.22)))
            }
        }
    }
}
