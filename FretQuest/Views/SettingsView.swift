import SwiftUI

/// Everything about how you play that you set once and then forget:
/// the daily reminder, a capo, which hand you fret with, and the beat you feel.
struct SettingsView: View {
    @Environment(GameState.self) private var game
    @Environment(\.dismiss) private var dismiss
    @State private var reminderNote: String?

    var body: some View {
        @Bindable var game = game
        ZStack {
            ThemeBackground(theme: game.theme, isPaused: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Settings")
                            .font(.game(.title2))
                        Spacer()
                        Button("Done") { dismiss() }
                            .font(.game(.headline))
                    }

                    section("DAILY PRACTICE") {
                        Toggle("Daily reminder", isOn: $game.remindersOn)
                            .tint(game.theme.accent)
                        if game.remindersOn {
                            DatePicker("Remind me at", selection: reminderTime, displayedComponents: .hourAndMinute)
                        }
                        if let reminderNote {
                            Text(reminderNote).font(.game(.footnote, weight: .semibold))
                        }
                        Label("Streak freezes: \(game.streakFreezes) of \(GameState.maxFreezes). You earn one for every seven days in a row, and each one saves your streak on a day you miss.",
                              systemImage: "snowflake")
                            .font(.game(.footnote, weight: .semibold))
                    }

                    section("YOUR \(game.track.title.uppercased())") {
                        if game.usesCapo {
                            Stepper(game.capo == 0 ? "No capo" : "Capo on fret \(game.capo)", value: $game.capo, in: 0...7)
                            if game.capo > 0 {
                                Text("Chord names stay as the shapes you play. What you hear, and what the mic listens for, is \(game.capo) half \(game.capo == 1 ? "step" : "steps") higher.")
                                    .font(.game(.footnote, weight: .semibold))
                            }
                        }
                        Toggle("Left-handed", isOn: $game.leftHanded)
                            .tint(game.theme.accent)
                        Text("Mirrors the fretboard so the nut is on the right, the way you see your own neck. Other tunings are in the tuner, in the Guide.")
                            .font(.game(.footnote, weight: .semibold))
                    }

                    section("THE BEAT") {
                        Toggle("Feel the beat", isOn: $game.hapticBeat)
                            .tint(game.theme.accent)
                        Text("A light tap on every beat of a timed stage. It works through the speaker too, and the mic can't hear it.")
                            .font(.game(.footnote, weight: .semibold))
                        Toggle("Backing drums with headphones", isOn: $game.backingDrums)
                            .tint(game.theme.accent)
                        Text("A simple drum beat under timed stages when you play through the mic with headphones on, so practice sounds like a band.")
                            .font(.game(.footnote, weight: .semibold))
                    }

                    section("HANDS FREE") {
                        Toggle("Spoken coach with headphones", isOn: $game.spokenCoach)
                            .tint(game.theme.accent)
                        Text("Says where your next note or chord is, so you can keep both hands on your instrument. It only talks through headphones, where the mic can't hear it. With VoiceOver on, VoiceOver says it instead.")
                            .font(.game(.footnote, weight: .semibold))
                    }
                }
                .font(.game(.subheadline, weight: .semibold))
                .padding(18)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
        .onChange(of: game.remindersOn) { _, on in
            reminderNote = nil
            guard on else { return PracticeReminder.schedule(for: game) }
            Task {
                if await PracticeReminder.requestPermission() {
                    PracticeReminder.schedule(for: game)
                } else {
                    game.remindersOn = false
                    reminderNote = "Notifications are off for FretQuest. You can allow them in Settings."
                }
            }
        }
        .onChange(of: game.reminderMinute) { PracticeReminder.schedule(for: game) }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    /// The reminder time as a date for the picker, stored as minutes after midnight.
    private var reminderTime: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: game.reminderMinute / 60, minute: game.reminderMinute % 60,
                                  second: 0, of: .now) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            game.reminderMinute = (parts.hour ?? 18) * 60 + (parts.minute ?? 0)
        }
    }
}
