import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            // Intentionally ignored to keep app flow resilient.
        }
    }

    func scheduleDailyDigestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Naver Morning Briefing"
        content.body = "오늘의 상위 10개 뉴스 요약이 준비되었습니다."
        content.sound = .default

        var components = DateComponents()
        components.hour = 8
        components.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_digest_8am", content: content, trigger: trigger)

        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily_digest_8am"])
        UNUserNotificationCenter.current().add(request)
    }
}
