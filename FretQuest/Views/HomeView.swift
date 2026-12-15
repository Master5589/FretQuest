import SwiftUI

/// The tour map: your profile on the left, and the stages on a road that runs
/// from left to right, through three venues.
struct HomeView: View {
    @Environment(GameState.self) private var game
    @State private var showShop = false
    @State private var showGuide = false
    @State private var showTiming = false
    @State private var showStages = false
    @State private var showSettings = false
    @State private var cover: Cover?

    /// The pages that cover the map: a stage, or the Pedal Lab.
    enum Cover {
        case level(Level)
        case pedals
        case placement
    }

    /// One stop on the road: a venue sign, or a stage.
    private enum Stop: Identifiable {
        case venue(Tier)
        case level(Level)

        var id: Int {
            switch self {
            case .venue(let tier): return -1 - tier.rawValue
            case .level(let level): return level.id
            }
        }

        /// How far above (-1) or below (1) the middle of the road this stop sits.
        var lane: CGFloat {
            switch self {
            case .venue: return 0
            case .level(let level): return level.number % 2 == 1 ? -1 : 1
            }
        }
    }

    private var stops: [Stop] {
        Tier.allCases.flatMap { tier in
            [Stop.venue(tier)] + game.levels.filter { $0.tier == tier }.map(Stop.level)
        }
    }

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme, isPaused: cover != nil)
            GeometryReader { geometry in
                HStack(alignment: .top, spacing: 14) {
                    ScrollView {
                        profile
                    }
                    .scrollIndicators(.hidden)
                    // Narrower on a small screen, so more of the road shows.
                    .frame(width: min(270, max(210, geometry.size.width * 0.32)))
                    road
                }
            }
            .padding(.leading, 14)
            .padding(.top, 6)
        }
        .foregroundStyle(.white)
        // Always in reach: the shop, the guitar guide and the pedal lab stay pinned along the top.
        // The shop, coins and tools wait until the first stage is cleared: before that,
        // the screen says one thing, what to play next.
        .safeAreaInset(edge: .top, spacing: 0) { if !game.stars.isEmpty { toolBar } }
        .sheet(isPresented: $showShop) {
            ShopView()
                .presentationDetents([.large])
        }
        .fullScreenCover(isPresented: $showGuide) {
            GuitarGuideView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showTiming) {
            TimingView()
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showStages) {
            CustomStagesView(onPlay: { level in
                showStages = false
                cover = .level(level)
            })
            .presentationDetents([.large])
        }
        .accessibilityHidden(cover != nil)
        // Straight from onboarding: into stage 1, so the first thing you do is play.
        .onAppear {
            if game.openPlacement {
                game.openPlacement = false
                cover = .placement
            } else if game.openFirstStage {
                game.openFirstStage = false
                if let first = game.levels.first { cover = .level(first) }
            }
        }
        // Stages and the Pedal Lab cover the map in place and fade in and out.
        .overlay {
            if let cover {
                CoverScreen(theme: game.theme, onDismiss: { self.cover = nil }) {
                    switch cover {
                    case .level(let level): LevelFlowView(level: level)
                    case .pedals: PedalLabView()
                    case .placement: PlacementView(onDone: { self.cover = nil })
                    }
                }
                .transition(.opacity)
            }
        }
    }

    private var toolBar: some View {
        HStack(spacing: 8) {
            toolButton("Shop", "bag.fill") { showShop = true }
                .overlay(alignment: .topTrailing) {
                    CoinLabel(amount: game.coins)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(.black.opacity(0.8), in: Capsule())
                        .offset(x: 4, y: -8)
                }
            toolButton("Guide", "book.fill") { showGuide = true }
            toolButton("Pedals", "slider.horizontal.3") { cover = .pedals }
            toolButton("Timing", "metronome.fill") { showTiming = true }
            toolButton("Make", "pencil.and.scribble") { showStages = true }
            toolButton("Settings", "gearshape.fill") { showSettings = true }
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: 720)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }

    private func toolButton(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.game(.subheadline))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(LinearGradient(colors: [.white.opacity(0.30), .white.opacity(0.12)], startPoint: .top, endPoint: .bottom), in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityHint(title == "Shop" ? "Backgrounds and guitar skins. You have \(game.coins) coins."
                           : title == "Guide" ? "Parts of the guitar, a tuner, and cleaning"
                           : title == "Timing" ? "How early or late your notes land, this week"
                           : title == "Make" ? "Write your own stages and share them as codes"
                           : title == "Settings" ? "Reminders, capo, left-handed, and the beat"
                           : "Try effects pedals and the practice amp")
    }

    private var profile: some View {
        @Bindable var game = game
        return VStack(spacing: 12) {
            if game.tourJustFinished {
                VStack(alignment: .leading, spacing: 4) {
                    Text("That's the idea.").font(.game(.headline))
                    Text("Over 100 stages per instrument. Pick yours from the menu below, then press Play.")
                        .font(.game(.caption, weight: .semibold))
                    Button("Got it") { game.tourJustFinished = false }
                        .font(.game(.footnote))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(game.theme.accent.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
            }
            playNextButton
            HStack(spacing: 12) {
                Mascot(color: game.theme.accent, size: 56)
                VStack(alignment: .leading, spacing: 3) {
                    Text("FretQuest")
                        .font(.game(.title2))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(game.rank)
                        .font(.game(.footnote))
                        .foregroundStyle(game.theme.accent)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 4) {
                if let next = game.nextRank {
                    ProgressView(value: Double(game.xp), total: Double(next.xp))
                        .tint(game.theme.accent)
                    Text("\(game.xp) XP · \(next.title) at \(next.xp)")
                        .font(.game(.caption, weight: .semibold))
                } else if game.xp < game.maxXP {
                    ProgressView(value: Double(game.xp), total: Double(game.maxXP))
                        .tint(game.theme.accent)
                    Text("\(game.xp) XP · three-star every stage at \(game.maxXP)")
                        .font(.game(.caption, weight: .semibold))
                } else {
                    Text("\(game.xp) XP · every stage three-starred!")
                        .font(.game(.caption, weight: .semibold))
                }
            }
            .accessibilityElement(children: .combine)

            if !game.isMaster {
                let real = game.levels.filter(game.clearedForReal).count
                Label("\(real) of \(game.levels.count) cleared on a real \(game.track.noun)", systemImage: "mic.fill")
                    .font(.game(.caption, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityHint("Clear every stage with the microphone to earn the \(game.track.masterTitle) title.")
            }

            streakLine
            weekLine
            if Level.isHolidaySeason {
                Menu {
                    ForEach(Level.holiday(for: game.track)) { level in
                        Button(level.title) { cover = .level(level) }
                    }
                } label: {
                    Label("Holiday stages", systemImage: "snowflake")
                        .font(.game(.footnote))
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(.white.opacity(0.15), in: Capsule())
                }
                .accessibilityHint("Christmas songs, just for the season. They don't count toward stars.")
            }

            Picker("Instrument", selection: $game.track) {
                ForEach(Track.allCases) { track in
                    Label(track.title, systemImage: track.symbol).tag(track)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.12), in: Capsule())

            Picker("How you play", selection: $game.inputMode) {
                Label("Touch", systemImage: "hand.tap.fill").tag(InputMode.touch)
                Label("Mic", systemImage: "mic.fill").tag(InputMode.mic)
                Label("Sing", systemImage: "music.mic").tag(InputMode.voice)
            }
            .pickerStyle(.segmented)
            Text(game.inputMode == .mic ? "Mic: your real \(game.track.noun), and stages earn the mic badge."
                 : game.inputMode == .voice ? "Sing: hum, whistle or sing each note. Chords use the touch strum bar."
                 : "Touch: no instrument needed. Switch to Mic to earn the mic badge.")
                .font(.game(.caption2, weight: .semibold))
                .opacity(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card(padding: 14)
    }

    /// The one thing this panel is for: what to play next.
    @ViewBuilder
    private var playNextButton: some View {
        if let next = game.nextLevel {
            Button {
                cover = .level(next)
            } label: {
                VStack(spacing: 2) {
                    Label("Play", systemImage: "play.fill")
                    Text("\(next.number). \(next.title)")
                        .font(.game(.caption, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            .accessibilityLabel("Play stage \(next.number), \(next.title)")
        }
    }

    /// Progress that is hard to feel day to day, added up for the week.
    @ViewBuilder
    private var weekLine: some View {
        let week = game.weekRecap
        if week.stages > 0 || week.bpm > 0 || week.tightest != nil {
            let parts = [week.stages > 0 ? "\(week.stages) new \(week.stages == 1 ? "stage" : "stages")" : nil,
                         week.bpm > 0 ? "+\(week.bpm) BPM" : nil,
                         week.tightest.map { "\($0) ms from the beat" }].compactMap { $0 }
            Label("This week: " + parts.joined(separator: " · "), systemImage: "chart.line.uptrend.xyaxis")
                .font(.game(.caption, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The daily streak, with the freezes that protect it.
    private var streakLine: some View {
        let streak = game.currentStreak
        let freezing = streak > 0 && !game.practicedToday && game.freezesNeededToday > 0
        return VStack(alignment: .leading, spacing: 2) {
            Label(streak == 0 ? "Play a stage to start a streak"
                  : game.practicedToday ? "\(streak)-day streak"
                  : "\(streak)-day streak · play today to keep it",
                  systemImage: "flame.fill")
                .font(.game(.footnote))
                .foregroundStyle(streak > 0 ? .orange : .white)
            if freezing {
                Label("A freeze is holding your streak", systemImage: "snowflake")
                    .font(.game(.caption, weight: .semibold))
            } else if game.streakFreezes > 0 {
                Label("\(game.streakFreezes) streak \(game.streakFreezes == 1 ? "freeze" : "freezes") saved", systemImage: "snowflake")
                    .font(.game(.caption, weight: .semibold))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: The road

    /// The stages from left to right. It opens on the next stage to play.
    private var road: some View {
        GeometryReader { geometry in
            let height = geometry.size.height
            // How far a stage sits above or below the middle of the road.
            let swing = max(0, min(46, (height - Self.stageHeight) / 2 - 8))
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 0) {
                        let stops = stops
                        // Keyed by each stop's own id, so switching instruments never animates the wrong card.
                        ForEach(Array(stops.enumerated()), id: \.element.id) { i, stop in
                            self.stop(stop, after: i > 0 ? stops[i - 1].lane : nil, swing: swing, height: height)
                                .id(stop.id)
                        }
                    }
                    .padding(.trailing, 30)
                }
                // Stops fade out at the edges instead of being cut off.
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.05),
                                             .init(color: .black, location: 0.95), .init(color: .clear, location: 1)],
                                     startPoint: .leading, endPoint: .trailing))
                .onAppear { proxy.scrollTo(game.nextLevel?.id ?? stops.last?.id, anchor: .center) }
                .onChange(of: game.track) {
                    withAnimation { proxy.scrollTo(game.nextLevel?.id ?? stops.first?.id, anchor: .center) }
                }
            }
        }
    }

    private static let gap: CGFloat = 40
    private static let stageWidth: CGFloat = 150
    private static let stageHeight: CGFloat = 168
    private static let venueWidth: CGFloat = 180

    /// One stop, with the dotted road leading in from the stop before it.
    private func stop(_ stop: Stop, after previousLane: CGFloat?, swing: CGFloat, height: CGFloat) -> some View {
        let middle = height / 2
        return HStack(spacing: 0) {
            Canvas { context, size in
                guard let previousLane else { return }
                var road = Path()
                let from = CGPoint(x: 0, y: middle + previousLane * swing)
                let to = CGPoint(x: size.width, y: middle + stop.lane * swing)
                road.move(to: from)
                road.addCurve(to: to, control1: CGPoint(x: size.width / 2, y: from.y), control2: CGPoint(x: size.width / 2, y: to.y))
                context.stroke(road, with: .color(.black.opacity(0.35)), style: StrokeStyle(lineWidth: 9, lineCap: .round))
                context.stroke(road, with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 8]))
            }
            .frame(width: previousLane == nil ? 4 : Self.gap)
            .accessibilityHidden(true)

            Group {
                switch stop {
                case .venue(let tier): venueSign(tier)
                case .level(let level): stageCard(level)
                }
            }
            .offset(y: stop.lane * swing)
        }
        .frame(height: height)
    }

    private func venueSign(_ tier: Tier) -> some View {
        VStack(spacing: 6) {
            Text(tier.title(for: game.track).uppercased())
                .font(.game(.caption))
                .foregroundStyle(.black)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(game.theme.accent, in: Capsule())
            Text(tier.venue(for: game.track))
                .font(.game(.title3))
                .multilineTextAlignment(.center)
            Text(tier.blurb(for: game.track))
                .font(.game(.caption, weight: .semibold))
                .multilineTextAlignment(.center)
                .opacity(0.85)
        }
        .frame(width: Self.venueWidth - 28, height: Self.stageHeight - 28)
        .card(padding: 14)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func stageCard(_ level: Level) -> some View {
        let earned = game.stars[level.id] ?? 0
        let isNext = game.nextLevel?.id == level.id
        let unlocked = game.isUnlocked(level)

        return Button {
            cover = .level(level)
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(earned > 0 ? game.theme.accent : .white.opacity(0.18))
                        .overlay(Circle().fill(LinearGradient(colors: [.white.opacity(0.35), .clear, .black.opacity(0.18)], startPoint: .top, endPoint: .bottom)))
                        .overlay(Circle().strokeBorder(.white.opacity(earned > 0 ? 0.7 : 0.3), lineWidth: 1.5))
                        .shadow(color: earned > 0 ? game.theme.accent.opacity(0.55) : .clear, radius: 7)
                        .frame(width: 52, height: 52)
                    Image(systemName: unlocked ? level.symbol : "lock.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(earned > 0 ? .black : .white)
                }
                Text("\(level.number). \(level.title)")
                    .font(.game(.subheadline))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .frame(maxHeight: .infinity)
                StarsRow(earned: earned, size: 14)
            }
            .frame(width: Self.stageWidth - 24, height: Self.stageHeight - 24)
            .card(padding: 12)
            .opacity(unlocked ? 1 : 0.5)
            .overlay(alignment: .topTrailing) {
                if game.clearedForReal(level) {
                    // Cleared on a real instrument, not just the touch fretboard.
                    Image(systemName: "mic.fill")
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(.black)
                        .frame(width: 22, height: 22)
                        .background(game.theme.accent, in: Circle())
                        .offset(x: 6, y: -6)
                }
            }
            .overlay(alignment: .top) {
                if isNext {
                    Text("UP NEXT")
                        .font(.game(.caption2))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(game.theme.accent, in: Capsule())
                        .foregroundStyle(.black)
                        .offset(y: -9)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stage \(level.number), \(level.title), \(earned) of 3 stars"
                            + (game.clearedForReal(level) ? ", cleared on a real \(level.track.noun)" : "")
                            + (isNext ? ", up next" : "")
                            + (unlocked ? "" : ", locked. Clear the stage before it to open it."))
        .accessibilityAddTraits(.isButton)
    }
}
