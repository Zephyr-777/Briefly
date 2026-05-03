import Foundation

@MainActor
class ReminderViewModel: ObservableObject {
    @Published var reminders: [Reminder] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func fetchReminders() async {
        isLoading = true
        errorMessage = nil
        do {
            reminders = try await APIService.shared.fetchReminders()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func addReminder(title: String, body: String, type: ReminderType, hour: Int, minute: Int, repeatType: RepeatType) async {
        do {
            let new = try await APIService.shared.createReminder(CreateReminderBody(
                title: title, body: body, reminderType: type.rawValue,
                hour: hour, minute: minute, repeatType: repeatType.rawValue
            ))
            reminders.append(new)
            NotificationService.shared.scheduleReminder(new)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteReminder(_ reminder: Reminder) async {
        do {
            try await APIService.shared.deleteReminder(id: reminder.id)
            reminders.removeAll { $0.id == reminder.id }
            NotificationService.shared.removeReminder(id: reminder.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleReminder(_ reminder: Reminder) async {
        do {
            let updated = try await APIService.shared.toggleReminder(id: reminder.id)
            if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
                reminders[index] = updated
            }
            if updated.isActive {
                NotificationService.shared.scheduleReminder(updated)
            } else {
                NotificationService.shared.removeReminder(id: updated.id)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func importRecommendedReminders() async {
        do {
            let result = try await APIService.shared.importRecommendedReminders()
            reminders = result.reminders
            for reminder in result.created where reminder.isActive {
                NotificationService.shared.scheduleReminder(reminder)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
