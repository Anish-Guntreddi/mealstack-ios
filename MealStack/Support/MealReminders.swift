import Foundation
import UserNotifications

/// One local notification per planned meal, at a default time for the meal type.
enum MealReminders {
    static func requestAuthorizationIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound])
        }
    }

    private static func identifier(for plan: MealPlan) -> String {
        "meal-\(plan.uuid.uuidString)"
    }

    /// Schedules a reminder if the meal time is still in the future; otherwise no-op.
    static func sync(_ plan: MealPlan, calendar: Calendar = .current) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier(for: plan)])
        guard let recipe = plan.recipe else { return }

        let time = plan.type.reminderTime
        var components = calendar.dateComponents([.year, .month, .day], from: plan.date)
        components.hour = time.hour
        components.minute = time.minute
        guard let fireDate = calendar.date(from: components), fireDate > .now else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(plan.type.label): \(recipe.name)"
        content.body = "Planned for today — ingredients are on your grocery list."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: identifier(for: plan),
            content: content,
            trigger: UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )
        )
        center.add(request)
    }

    static func cancel(_ plan: MealPlan) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier(for: plan)])
    }
}
