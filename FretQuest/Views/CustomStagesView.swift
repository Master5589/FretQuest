import SwiftUI

/// Write your own stage, play it, and share it as a code that anyone can paste in.
struct CustomStagesView: View {
    let onPlay: (Level) -> Void

    @Environment(GameState.self) private var game
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var notes = ""
    @State private var timed = false
    @State private var bpm = 80
    @State private var pasted = ""
    @State private var message: String?

    /// Only stages for the course you are on can be played: their frets belong to that instrument.
    private var mine: [CustomStage] { game.customStages.filter { $0.track == game.track } }

    private var draft: CustomStage {
        CustomStage(title: title.isEmpty ? "My Stage" : String(title.prefix(40)), track: game.track,
                    notes: notes, bpm: timed ? bpm : nil)
    }

    private var problem: String? {
        do { _ = try draft.positions(); return nil } catch let problem as CustomStage.Problem { return problem.message } catch { return nil }
    }

    var body: some View {
        ZStack {
            ThemeBackground(theme: game.theme, isPaused: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Your Stages")
                            .font(.game(.title2))
                        Spacer()
                        Button("Done") { dismiss() }
                            .font(.game(.headline))
                    }
                    editor
                    importer
                    if !mine.isEmpty { saved }
                }
                .padding(18)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("NEW \(game.track.title.uppercased()) STAGE")
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            TextField("Name", text: $title)
                .textFieldStyle(.roundedBorder)
                .foregroundStyle(.black)
            TextField("Notes, like E2 G2 A2 or tab like 6:0 6:3 5:0", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .foregroundStyle(.black)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .lineLimit(2...4)
            Text("Note names with an octave number (C4 is middle C, sharps as F#3, flats as Bb2), or string:fret, with string 1 the thinnest. Separate them with spaces.")
                .font(.game(.caption, weight: .semibold))
                .opacity(0.85)
            Toggle("Play to a beat", isOn: $timed)
                .font(.game(.subheadline, weight: .semibold))
                .tint(game.theme.accent)
            if timed {
                Stepper("\(bpm) BPM", value: $bpm, in: CustomStage.tempos, step: 5)
                    .font(.game(.subheadline, weight: .semibold))
            }
            if !notes.isEmpty, let problem {
                Label(problem, systemImage: "exclamationmark.triangle.fill")
                    .font(.game(.footnote, weight: .semibold))
                    .foregroundStyle(.orange)
            }
            HStack(spacing: 10) {
                Button {
                    if let level = draft.level { onPlay(level) }
                } label: {
                    Label("Try it", systemImage: "play.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: .white.opacity(0.25), textColor: .white))
                .disabled(problem != nil)
                Button {
                    game.customStages.append(draft)
                    title = ""; notes = ""
                    message = "Saved. Share its code from the list below."
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: game.theme.accent))
                .disabled(problem != nil)
            }
            if let message {
                Text(message).font(.game(.footnote, weight: .semibold))
            }
        }
        .card()
    }

    private var importer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("GOT A CODE?")
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            HStack {
                TextField("Paste a FretQuest code", text: $pasted)
                    .textFieldStyle(.roundedBorder)
                    .foregroundStyle(.black)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Add") { add() }
                    .font(.game(.headline))
                    .disabled(pasted.isEmpty)
            }
        }
        .card()
    }

    private var saved: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SAVED")
                .font(.game(.caption))
                .foregroundStyle(game.theme.accent)
            ForEach(mine) { stage in
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stage.title).font(.game(.headline))
                        Text(stage.bpm.map { "\($0) BPM · " } ?? "Own pace · ")
                            .font(.game(.caption, weight: .semibold)) +
                        Text(stage.notes).font(.game(.caption, weight: .semibold))
                    }
                    .lineLimit(1)
                    Spacer(minLength: 0)
                    Button {
                        if let level = stage.level { onPlay(level) }
                    } label: { Image(systemName: "play.fill").frame(width: 36, height: 36) }
                        .accessibilityLabel("Play \(stage.title)")
                    ShareLink(item: "Try my FretQuest stage \u{201C}\(stage.title)\u{201D}: \(stage.code)") {
                        Image(systemName: "square.and.arrow.up").frame(width: 36, height: 36)
                    }
                    .accessibilityLabel("Share \(stage.title)")
                    Button(role: .destructive) {
                        game.deleteStage(stage)
                    } label: { Image(systemName: "trash").frame(width: 36, height: 36) }
                        .accessibilityLabel("Delete \(stage.title)")
                }
                .buttonStyle(.plain)
            }
        }
        .card()
    }

    private func add() {
        guard let stage = CustomStage(code: pasted) else {
            message = "That code didn't work. Check you copied all of it."
            return
        }
        pasted = ""
        guard !game.customStages.contains(where: { $0.code == stage.code }) else {
            message = "You already have \u{201C}\(stage.title)\u{201D}."
            return
        }
        game.customStages.append(stage)
        message = stage.track == game.track
            ? "Added \u{201C}\(stage.title)\u{201D}."
            : "Added \u{201C}\(stage.title)\u{201D}. It's a \(stage.track.title.lowercased()) stage, so switch to that instrument to play it."
    }
}
