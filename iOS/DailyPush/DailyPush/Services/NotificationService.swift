import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    func scheduleReminder(_ reminder: Reminder) {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.body.isEmpty ? "该\(reminder.reminderType.displayName)了" : reminder.body
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = reminder.hour
        dateComponents.minute = reminder.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: reminder.repeatType == .daily)
        let request = UNNotificationRequest(identifier: "reminder_\(reminder.id)", content: content, trigger: trigger)

        removeReminder(id: reminder.id)
        UNUserNotificationCenter.current().add(request)
    }

    func removeReminder(id: Int) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["reminder_\(id)"])
    }

    func removeAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
