import Foundation
import UserNotifications

/// A once-a-day nudge to play. It is scheduled a week ahead each time the app
/// opens or a stage is played, skipping today once you have played, so it
/// never nags after practice and goes quiet by itself if you stop opening the app.
enum PracticeReminder {
    private static let ids = (0..<7).map { "practice-\($0)" }

    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func schedule(for game: GameState) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ids)
        guard game.remindersOn else { return }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        for offset in ids.indices {
            guard !(offset == 0 && game.practicedToday),
                  let day = calendar.date(byAdding: .day, value: offset, to: today),
                  let fire = calendar.date(bySettingHour: game.reminderMinute / 60, minute: game.reminderMinute % 60,
                                           second: 0, of: day),
                  fire > .now else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Time to play"
            // Only mention the streak on the one day it can still be saved.
            let streakAlive = game.lastPracticeDay.flatMap { calendar.dateComponents([.day], from: $0, to: day).day } == 1
            // A named next step is easier to start than "practise".
            let next = game.nextLevel.map { "Stage \($0.number): \($0.title) is waiting." }
            content.body = streakAlive
                ? "Play one stage to keep your \(game.streak)-day streak going." + (next.map { " " + $0 } ?? "")
                : next ?? "Five minutes with your \(game.track.noun) today keeps the progress coming."
            content.sound = .default

            let when = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            center.add(UNNotificationRequest(identifier: ids[offset], content: content,
                                             trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
        }
    }
}
