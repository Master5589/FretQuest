import SwiftUI

/// A square picture of a cleared stage for posting: stars, streak and timing.
/// It is drawn on the device and handed to the share sheet; nothing is uploaded by the app.
struct ShareCard: View {
    let level: Level
    let stars: Int
    let streak: Int
    let lean: Int?
    let onGuitar: Bool
    let theme: Theme

    var body: some View {
        ZStack {
            LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [theme.accent.opacity(0.35), .clear], center: UnitPoint(x: 0.2, y: 0), startRadius: 0, endRadius: 300)
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Mascot(color: theme.accent, size: 44)
                    Text("FretQuest")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                }
                Text("\(level.track.title) · Stage \(level.number)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.accent)
                    .opacity(level.isCustom ? 0 : 1)
                Text(level.title)
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < stars ? "star.fill" : "star")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundStyle(i < stars ? Color.yellow : .white.opacity(0.35))
                    }
                }
                VStack(spacing: 6) {
                    if onGuitar {
                        Label("Played on a real \(level.track.noun)", systemImage: "mic.fill")
                    }
                    if streak > 0 {
                        Label("\(streak)-day streak", systemImage: "flame.fill")
                            .foregroundStyle(.orange)
                    }
                    if let lean {
                        Label(TimingDay.describe(lean: lean), systemImage: "metronome.fill")
                    }
                }
                .font(.system(size: 17, weight: .bold, design: .rounded))
            }
            .padding(28)
        }
        .foregroundStyle(.white)
        .frame(width: 360, height: 360)
    }

    /// Draws the card at three times its size for a sharp image.
    @MainActor
    static func render(level: Level, stars: Int, streak: Int, lean: Int?, onGuitar: Bool, theme: Theme) -> Image? {
        let renderer = ImageRenderer(content: ShareCard(level: level, stars: stars, streak: streak, lean: lean,
                                                        onGuitar: onGuitar, theme: theme))
        renderer.scale = 3
        return renderer.uiImage.map { Image(uiImage: $0) }
    }
}
