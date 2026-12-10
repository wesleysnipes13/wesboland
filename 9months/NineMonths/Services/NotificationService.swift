import Foundation
import UserNotifications

/// Local notifications: a nudge at the start of each new week (with the letter prompt)
/// and a reminder the evening before any scheduled visit.
enum NotificationService {
    private static let weekPrefix = "week-"
    private static let visitPrefix = "visit-"

    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    static func schedule(profile: PregnancyProfile, records: [String: AppointmentRecord]) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let cal = Calendar.current
        let now = Date()
        var requests: [UNNotificationRequest] = []

        // New-week nudges at 9:00 on the first day of each week (iOS caps pending requests at 64).
        let currentWeek = Pregnancy.gestationalAge(on: now, dueDate: profile.dueDate).weeks
        let firstWeek = currentWeek + 1
        let lastWeek = min(currentWeek + 24, 42)
        for week in stride(from: firstWeek, through: lastWeek, by: 1) {
            let start = Pregnancy.weekStart(week, dueDate: profile.dueDate)
            var comps = cal.dateComponents([.year, .month, .day], from: start)
            comps.hour = 9
            comps.minute = 0
            guard let fire = cal.date(from: comps), fire > now else { continue }

            let size = BabySize.forWeek(week)
            let content = UNMutableNotificationContent()
            content.title = "Week \(week): \(WeekGuide.info(for: week).headline)"
            if let size {
                content.body = profile.personalize(
                    "{Baby} is \(size.headline(profile.comparison).lowercasedFirst). Your letter prompt is waiting.")
            } else {
                content.body = "A new week. Your letter prompt is waiting."
            }
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            requests.append(UNNotificationRequest(identifier: "\(weekPrefix)\(week)", content: content, trigger: trigger))
        }

        // Visit reminders at 19:00 the evening before.
        for (id, record) in records {
            guard let date = record.scheduledDate, !record.completed,
                  let template = AppointmentCatalog.template(id: id),
                  let eve = cal.date(byAdding: .day, value: -1, to: date) else { continue }
            var comps = cal.dateComponents([.year, .month, .day], from: eve)
            comps.hour = 19
            comps.minute = 0
            guard let fire = cal.date(from: comps), fire > now else { continue }

            let open = template.questions.count + record.customQuestions.count - record.asked.count
            let content = UNMutableNotificationContent()
            content.title = "Tomorrow: \(template.title)"
            content.body = "You have \(max(open, 0)) questions ready. Open the Co-Pilot before you go."
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            requests.append(UNNotificationRequest(identifier: "\(visitPrefix)\(id)", content: content, trigger: trigger))
        }

        for request in requests.prefix(60) {
            center.add(request)
        }
    }
}

extension String {
    var lowercasedFirst: String {
        guard let first = first else { return self }
        return first.lowercased() + dropFirst()
    }
}
