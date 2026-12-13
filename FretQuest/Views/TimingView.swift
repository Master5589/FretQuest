import SwiftUI
import Charts

/// How early or late your notes have landed on timed stages, day by day this week.
struct TimingView: View {
    @Environment(GameState.self) private var game
    @Environment(\.dismiss) private var dismiss

    private var week: [(day: Date, record: TimingDay?)] { game.timingWeek }
    private var played: [(day: Date, record: TimingDay)] { week.compactMap { entry in entry.record.map { (entry.day, $0) } } }

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme, isPaused: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Your Timing")
                            .font(.game(.title2))
                        Spacer()
                        Button("Done") { dismiss() }
                            .font(.game(.headline))
                    }

                    if played.isEmpty {
                        Text("Play a timed stage (from the second venue on) and this page shows whether you tend to rush ahead of the beat or drag behind it.")
                            .font(.game(.body, weight: .medium))
                            .card()
                    } else {
                        summary
                        chart
                        Text("Each bar is one day: how far your notes landed from the beat, on average. Below the line you rushed (early), above it you dragged (late). Anything inside the green band is tight.")
                            .font(.game(.footnote, weight: .semibold))
                            .opacity(0.85)
                    }
                }
                .padding(18)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
    }

    private var summary: some View {
        let total = played.reduce(TimingDay()) { sum, entry in
            var sum = sum
            sum.total += entry.record.total; sum.spread += entry.record.spread; sum.count += entry.record.count
            return sum
        }
        let trend: String? = {
            guard played.count >= 2, let first = played.first?.record, let last = played.last?.record else { return nil }
            let change = first.spreadMilliseconds - last.spreadMilliseconds
            if abs(change) < 5 { return "About as steady as at the start of the week." }
            return change > 0 ? "\(change) ms tighter than at the start of the week." : "\(-change) ms looser than at the start of the week."
        }()
        return VStack(alignment: .leading, spacing: 6) {
            Text("THIS WEEK")
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            Text(TimingDay.describe(lean: total.leanMilliseconds))
                .font(.game(.title3))
            Text("Notes land \(total.spreadMilliseconds) ms from the beat on average, over \(total.count) notes.")
                .font(.game(.subheadline, weight: .semibold))
            if let trend {
                Text(trend)
                    .font(.game(.subheadline, weight: .semibold))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .accessibilityElement(children: .combine)
    }

    private var chart: some View {
        Chart {
            RectangleMark(yStart: .value("Tight", -12), yEnd: .value("Tight", 12))
                .foregroundStyle(.green.opacity(0.18))
            RuleMark(y: .value("On the beat", 0))
                .foregroundStyle(.white.opacity(0.6))
            ForEach(week, id: \.day) { entry in
                if let record = entry.record {
                    BarMark(x: .value("Day", entry.day, unit: .day), y: .value("Lean (ms)", record.leanMilliseconds))
                        .foregroundStyle(record.leanMilliseconds < 0 ? Color.orange : game.theme.accent)
                        .accessibilityValue(TimingDay.describe(lean: record.leanMilliseconds))
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: week.map(\.day)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.abbreviated)).foregroundStyle(.white)
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine().foregroundStyle(.white.opacity(0.15))
                AxisValueLabel { if let ms = value.as(Int.self) { Text("\(ms) ms").foregroundStyle(.white) } }
            }
        }
        .frame(height: 220)
        .card()
    }
}
