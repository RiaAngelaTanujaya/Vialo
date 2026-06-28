//
//  RecurringViewModel.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//

import Foundation
import Observation
import SwiftData

@Observable
class RecurringRuleViewModel {

    
    // like real subscription billing (Feb is the exception, not a new rule).
    func nextDueDate(after lastDate: Date, frequency: RecurrenceFrequency, anchorDay: Int? = nil) -> Date? {
        let calendar = Calendar.current

        switch frequency {
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: lastDate)

        case .monthly:
            guard let next = calendar.date(byAdding: .month, value: 1, to: lastDate) else { return nil }
            guard let anchorDay else { return next }
            return dateSettingDay(anchorDay, basedOn: next, calendar: calendar)

        case .yearly:
            guard let next = calendar.date(byAdding: .year, value: 1, to: lastDate) else { return nil }
            guard let anchorDay else { return next }
            return dateSettingDay(anchorDay, basedOn: next, calendar: calendar)
        }
    }

    // Rebuilds a date using the target anchor day within the month/year of
    // `basedOn`, clamping to that month's actual last day if the anchor day
    // doesn't exist there (e.g. asking for the 31st of a 30-day month).
    private func dateSettingDay(_ anchorDay: Int, basedOn date: Date, calendar: Calendar) -> Date {
        var components = calendar.dateComponents([.year, .month], from: date)
        let range = calendar.range(of: .day, in: .month, for: date) ?? (1..<29)
        components.day = min(anchorDay, range.upperBound - 1)
        return calendar.date(from: components) ?? date
    }

    // MARK: - Generate missing occurrences
    // Walks forward from the rule's last known date, creating one Transaction
    // per missed period, until we catch up to "today". This is what makes
    // a paused or never-opened-in-months app catch up correctly on next launch.
    func generateMissingTransactions(
        for rule: RecurringRule,
        upTo referenceDate: Date = Date(),
        in context: ModelContext
    ) {
        guard !rule.isPaused else { return }

        // The rule's intended day-of-month, captured once from its anchor date.
        // Passed to nextDueDate every iteration so a February clamp doesn't
        // permanently "downgrade" later months — see nextDueDate's doc comment.
        let anchorDay = Calendar.current.component(.day, from: rule.anchorDate)

        // Start from the last generated date, or the rule's anchor date
        // if this is the very first time it's ever firing.
        var cursor = rule.lastGeneratedDate ?? rule.anchorDate

        // If the rule has an end date and we're already past it, do nothing.
        if let endDate = rule.endDate, cursor > endDate {
            return
        }

        var didGenerate = false

        // Keep generating occurrences as long as the next due date
        // is on or before today (or the rule's end date, whichever is sooner).
        while let next = nextDueDate(after: cursor, frequency: rule.frequency, anchorDay: anchorDay),
              next <= referenceDate {

            if let endDate = rule.endDate, next > endDate {
                break
            }

            let tx = Transaction(
                title:    rule.title,
                type:     rule.type,
                amount:   rule.amount,
                category: rule.category,
                wallet:   rule.wallet,
                date:     next,
                note:     rule.note
            )
            context.insert(tx)

            cursor = next
            didGenerate = true
        }

        if didGenerate {
            rule.lastGeneratedDate = cursor
        }

    }

    // MARK: - Run for all rules
    // Called once on app launch — checks every recurring rule and
    // catches each one up to today.
    func generateAllMissingTransactions(
        for rules: [RecurringRule],
        in context: ModelContext
    ) {
        for rule in rules {
            generateMissingTransactions(for: rule, in: context)
        }
        try? context.save()
    }
}
