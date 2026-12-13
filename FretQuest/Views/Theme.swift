import SwiftUI

/// A background the player can buy with coins and switch to. Every theme is dark enough for white text.
struct Theme: Identifiable, Equatable {
    let id: String
    let name: String
    let top: Color
    let bottom: Color
    let accent: Color     // bright; always paired with black text
    let symbol: String    // SF Symbol that drifts across the background
    let price: Int        // in coins; the first background is free

    static let all = [
        Theme(id: "neon", name: "Neon Stage",
              top: Color(red: 0.36, green: 0.11, blue: 0.69), bottom: Color(red: 0.07, green: 0.05, blue: 0.25),
              accent: Color(red: 1.0, green: 0.42, blue: 0.70), symbol: "music.note", price: 0),
        Theme(id: "sunset", name: "Sunset Jam",
              top: Color(red: 0.85, green: 0.30, blue: 0.22), bottom: Color(red: 0.36, green: 0.10, blue: 0.38),
              accent: Color(red: 1.0, green: 0.82, blue: 0.25), symbol: "sun.max.fill", price: 60),
        Theme(id: "ocean", name: "Ocean Wave",
              top: Color(red: 0.04, green: 0.45, blue: 0.62), bottom: Color(red: 0.03, green: 0.15, blue: 0.38),
              accent: Color(red: 0.35, green: 1.0, blue: 0.85), symbol: "drop.fill", price: 120),
        Theme(id: "forest", name: "Forest Gig",
              top: Color(red: 0.10, green: 0.45, blue: 0.30), bottom: Color(red: 0.03, green: 0.18, blue: 0.17),
              accent: Color(red: 0.80, green: 0.95, blue: 0.30), symbol: "leaf.fill", price: 180),
        Theme(id: "night", name: "Starry Night",
              top: Color(red: 0.10, green: 0.12, blue: 0.32), bottom: Color(red: 0.02, green: 0.02, blue: 0.08),
              accent: Color(red: 0.60, green: 0.80, blue: 1.0), symbol: "star.fill", price: 250),
        Theme(id: "bubblegum", name: "Bubblegum Pop",
              top: Color(red: 0.78, green: 0.20, blue: 0.50), bottom: Color(red: 0.36, green: 0.14, blue: 0.58),
              accent: Color(red: 1.0, green: 0.90, blue: 0.35), symbol: "heart.fill", price: 320),
        Theme(id: "ember", name: "Ember Club",
              top: Color(red: 0.55, green: 0.12, blue: 0.06), bottom: Color(red: 0.12, green: 0.03, blue: 0.03),
              accent: Color(red: 1.0, green: 0.60, blue: 0.20), symbol: "flame.fill", price: 400),
        Theme(id: "arctic", name: "Arctic Tour",
              top: Color(red: 0.16, green: 0.36, blue: 0.55), bottom: Color(red: 0.05, green: 0.10, blue: 0.22),
              accent: Color(red: 0.80, green: 0.95, blue: 1.0), symbol: "snowflake", price: 480),
        Theme(id: "desert", name: "Desert Festival",
              top: Color(red: 0.62, green: 0.32, blue: 0.12), bottom: Color(red: 0.24, green: 0.10, blue: 0.20),
              accent: Color(red: 1.0, green: 0.78, blue: 0.45), symbol: "moon.stars.fill", price: 560),
    ]
}

/// A gradient with the theme's symbol slowly floating upward.
struct ThemeBackground: View {
    let theme: Theme
    var isPaused = false   // stops the drifting while another screen covers this one
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom)
            // Two stage lights from above, and darker corners below.
            RadialGradient(colors: [theme.accent.opacity(0.30), .clear], center: UnitPoint(x: 0.15, y: 0), startRadius: 0, endRadius: 420)
            RadialGradient(colors: [.white.opacity(0.16), .clear], center: UnitPoint(x: 0.9, y: 0.05), startRadius: 0, endRadius: 360)
            RadialGradient(colors: [.clear, .black.opacity(0.35)], center: UnitPoint(x: 0.5, y: 0.35), startRadius: 300, endRadius: 900)
            TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion || isPaused)) { timeline in
                Canvas { context, size in
                    let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                    var symbol = context.resolve(Image(systemName: theme.symbol))
                    symbol.shading = .color(.white.opacity(0.10))
                    for i in 0..<14 {
                        let seed = Double(i)
                        let x = (sin(seed * 12.9898) * 0.5 + 0.5) * size.width + sin(time * 0.3 + seed) * 18
                        let speed = 10 + seed.truncatingRemainder(dividingBy: 5) * 4
                        let travel = (time * speed + seed * 97).truncatingRemainder(dividingBy: size.height + 120)
                        var layer = context
                        layer.translateBy(x: x, y: size.height + 60 - travel)
                        let scale = 1.4 + seed.truncatingRemainder(dividingBy: 4) * 0.6
                        layer.scaleBy(x: scale, y: scale)
                        layer.draw(symbol, at: .zero)
                    }
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
