//
//  NotificationManager.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// NotificationManager.swift
// Schedules and cancels local notifications for recurring rule reminders.
// One notification request per rule, identified by the rule's UUID so it
// can always be found and cancelled/rescheduled without duplicates.

import Foundation
import UserNotifications

@Observable
class NotificationManager {

    static let shared = NotificationManager()

    func requestAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if settings.authorizationStatus == .notDetermined {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
            }
        }
    }

    // Cancels any existing notification for this rule, then schedules a
    // new one if reminders are enabled. Always cancel-then-reschedule —
    // never just "add" — so edits and pauses never leave stale reminders.
    func syncReminder(for rule: RecurringRule, nextDueDate: Date?) {
        let identifier = "recurring-\(rule.id.uuidString)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])

        guard rule.reminderEnabled, !rule.isPaused, let dueDate = nextDueDate else { return }

        guard let fireDate = Calendar.current.date(
            byAdding: .day, value: -rule.reminderLeadDays, to: dueDate
        ), fireDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = rule.title
        content.body = "\(rule.amount.rupiahFormatted) is due on \(dueDate.dayMonthYear)"
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func cancelReminder(for rule: RecurringRule) {
        let identifier = "recurring-\(rule.id.uuidString)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    // Re-syncs every rule's reminder. Call this after generating
    // transactions on launch, so reminders always point at the
    // correct next occurrence.
    func syncAllReminders(for rules: [RecurringRule], viewModel: RecurringRuleViewModel) {
        for rule in rules {
            let cursor = rule.lastGeneratedDate ?? rule.anchorDate
            let next = viewModel.nextDueDate(after: cursor, frequency: rule.frequency)
            syncReminder(for: rule, nextDueDate: next)
        }
    }
}