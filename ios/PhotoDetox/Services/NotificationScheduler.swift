import Foundation
import UserNotifications

final class NotificationScheduler {
    func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleWeeklyReminder(weekday: Int, hour: Int, minute: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "照片整理时间"
        content.body = "本周照片已经准备好了，花 3 分钟整理一下吧。"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.weekday = weekday
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly_review", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    func scheduleArchiveReminder(dayOfMonth: Int, hour: Int, minute: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "旧照片清理提醒"
        content.body = "今天适合处理一批旧照片。"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.day = dayOfMonth
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "archive_review", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
