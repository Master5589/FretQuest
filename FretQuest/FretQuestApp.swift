import SwiftUI

@main
struct FretQuestApp: App {
    @State private var game = GameState()
    @State private var audio = AudioEngine()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            Group {
                if game.hasOnboarded {
                    HomeView()
                } else {
                    OnboardingView()
                }
            }
            .environment(game)
            .environment(audio)
            .preferredColorScheme(.dark)
            .onChange(of: scenePhase, initial: true) { _, phase in
                if phase == .active {
                    audio.start()
                    PracticeReminder.schedule(for: game)
                }
            }
        }
    }
}
