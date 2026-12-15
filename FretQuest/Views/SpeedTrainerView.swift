import SwiftUI

/// Loop a hard part of a timed stage: pick the steps, start slow, and the tempo
/// goes up 5 BPM after every clean pass. Nothing here changes your stars.
struct SpeedTrainerView: View {
    let level: Level
    let onClose: () -> Void

    @Environment(GameState.self) private var game
    @State private var from = 0
    @State private var to = 0
    @State private var bpm = 60
    @State private var isRunning = false
    @State private var attempt = 0
    @State private var cleanPasses = 0
    @State private var lastResult: String?

    static let step = 5

    private var target: Int { level.bpm ?? 80 }

    /// The chosen steps as a stage of their own, at the trainer's tempo.
    private var section: Level {
        var part = level
        let range = from...max(from, to)
        part.steps = Array(level.steps[range])
        part.beats = range.map { level.length(ofStep: $0) }
        part.strokes = level.strokes.map { Array($0[range]) }
        part.lead = 0
        part.bpm = bpm
        part.passMark = 1
        return part
    }

    var body: some View {
        if isRunning {
            ChallengeView(level: section, onFinish: finished, onClose: { isRunning = false })
                .id(attempt)
                .overlay(alignment: .bottom) { banner }
        } else {
            setup
        }
    }

    private var banner: some View {
        Text("Speed trainer · \(bpm) BPM · goal \(target) · \(cleanPasses) clean")
            .font(.game(.caption, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.black.opacity(0.6), in: Capsule())
            .padding(.bottom, 6)
    }

    private var setup: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .bold))
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.18), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back to results")
                    Text("Speed trainer: \(level.title)")
                        .font(.game(.title3))
                }

                Text("Pick the part that trips you up. It loops at a slow tempo, and every clean pass, with every note on the beat, adds \(Self.step) BPM until you reach the stage's \(target).")
                    .font(.game(.footnote, weight: .medium))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Steps \(from + 1) to \(max(from, to) + 1) of \(level.steps.count)")
                        .font(.game(.headline))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(level.steps.indices, id: \.self) { i in
                                let inside = (from...max(from, to)).contains(i)
                                Button {
                                    pick(i)
                                } label: {
                                    Text(level.label(ofStep: i))
                                        .font(.game(.subheadline))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 7)
                                        .background(inside ? game.theme.accent : .white.opacity(0.15), in: Capsule())
                                        .foregroundStyle(inside ? .black : .white)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Step \(i + 1), \(level.label(ofStep: i))")
                                .accessibilityAddTraits(inside ? .isSelected : [])
                            }
                        }
                    }
                    Text("Tap a step to start there, then tap another to end there.")
                        .font(.game(.caption, weight: .semibold))
                        .opacity(0.8)
                    Stepper("Start at \(bpm) BPM", value: $bpm, in: 30...max(30, target), step: Self.step)
                        .font(.game(.subheadline, weight: .semibold))
                }
                .card(padding: 14)

                if let lastResult {
                    Text(lastResult)
                        .font(.game(.footnote, weight: .semibold))
                }

                Button {
                    attempt += 1
                    isRunning = true
                } label: {
                    Label("Start looping", systemImage: "repeat")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            to = min(3, level.steps.count - 1)
            bpm = max(30, (target * 6 / 10) / Self.step * Self.step)
        }
    }

    /// A tap at or before the start moves the start; a tap after it sets the end.
    private func pick(_ step: Int) {
        if step <= from {
            from = step
        } else {
            to = step
        }
        to = max(to, from)
    }

    private func finished(_ run: ChallengeSession) {
        // Looping a hard part is practice too: it counts for the streak and the daily coins.
        if run.playedAny, game.markPracticed() != nil { PracticeReminder.schedule(for: game) }
        let clean = run.onBeatCount == run.level.steps.count
        if clean {
            cleanPasses += 1
            if bpm >= target {
                let coins = game.reachTrainerGoal(level)
                lastResult = "Clean at the full \(target) BPM. Take it back to the whole stage."
                    + (coins > 0 ? " +\(coins) coins for reaching full speed." : "")
                isRunning = false
                return
            }
            game.addTrainerGain(min(target, bpm + Self.step) - bpm)
            bpm = min(target, bpm + Self.step)
            lastResult = "Clean! Up to \(bpm) BPM."
        } else {
            lastResult = "\(run.onBeatCount) of \(run.level.steps.count) on the beat. Same tempo again."
        }
        attempt += 1
    }
}
