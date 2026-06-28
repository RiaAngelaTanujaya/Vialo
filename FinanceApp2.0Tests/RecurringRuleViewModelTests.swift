//
//  RecurringRuleViewModelTests.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// RecurringRuleViewModelTests.swift
// Tests the calendar-correct date math and the catch-up generation loop —
// this is the riskiest logic in the app, since a bug here means duplicate
// or missing transactions that nobody notices until the numbers look wrong.

import Testing
import SwiftData
import Foundation
@testable import FinanceApp2_0


struct RecurringRuleViewModelTests {

    // MARK: - Helpers

    private func date(_ string: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter.date(from: string)!
    }

    // An in-memory container so generateMissingTransactions has a real
    // ModelContext to insert into, without touching the real database.
    private func makeInMemoryContext() -> ModelContext {
        let schema = Schema([Transaction.self, Category.self, Wallet.self, RecurringRule.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        return ModelContext(container)
    }

    // MARK: - nextDueDate: the month-end drift bug

    @Test func monthlyNextDueDateKeepsTheSameAnchorDayAcrossShortMonths() {
        let viewModel = RecurringRuleViewModel()

        // January 31st is the classic trap — naive "+30 days" drifts to
        // March 2nd by the third month. Calendar-based math should instead
        // clamp to the last valid day of each short month.
        let jan31 = date("2026-01-31")

        let feb = viewModel.nextDueDate(after: jan31, frequency: .monthly, anchorDay: 31)!
        #expect(Calendar.current.component(.month, from: feb) == 2)
        #expect(Calendar.current.component(.day, from: feb) == 28) // 2026 is not a leap year
        

        let mar = viewModel.nextDueDate(after: feb, frequency: .monthly, anchorDay: 31)!
        #expect(Calendar.current.component(.month, from: mar) == 3)
        #expect(Calendar.current.component(.day, from: mar) == 31)
    }

    @Test func weeklyNextDueDateAddsExactlySevenDays() {
        let viewModel = RecurringRuleViewModel()
        let start = date("2026-06-01") // a Monday
        let next = viewModel.nextDueDate(after: start, frequency: .weekly)!
        let daysBetween = Calendar.current.dateComponents([.day], from: start, to: next).day
        #expect(daysBetween == 7)
    }

    @Test func yearlyNextDueDateHandlesLeapDayCorrectly() {
        let viewModel = RecurringRuleViewModel()
        let leapDay = date("2024-02-29")
        let next = viewModel.nextDueDate(after: leapDay, frequency: .yearly)!
        // 2025 isn't a leap year — Calendar should clamp to Feb 28, not crash or skip to March.
        #expect(Calendar.current.component(.month, from: next) == 2)
        #expect(Calendar.current.component(.day, from: next) == 28)
    }

    // MARK: - generateMissingTransactions: the catch-up loop

    @Test func generatesOneTransactionWhenExactlyOnePeriodHasPassed() {
        let viewModel = RecurringRuleViewModel()
        let context = makeInMemoryContext()

        let rule = RecurringRule(
            title: "Netflix",
            type: .expense,
            amount: 54_000,
            frequency: .monthly,
            anchorDate: date("2026-05-01")
        )
        context.insert(rule)

        viewModel.generateMissingTransactions(
            for: rule,
            upTo: date("2026-06-02"), // a bit over one month after the anchor
            in: context
        )

        let generated = try! context.fetch(FetchDescriptor<Transaction>())
        #expect(generated.count == 1)
        #expect(generated.first?.title == "Netflix")
        #expect(rule.lastGeneratedDate != nil)
    }

    @Test func catchesUpMultipleMissedMonthsInOneRun() {
        let viewModel = RecurringRuleViewModel()
        let context = makeInMemoryContext()

        // Simulates a user who set up a monthly rule in January, then
        // didn't open the app again until June — 5 occurrences are due.
        let rule = RecurringRule(
            title: "Rent",
            type: .expense,
            amount: 2_000_000,
            frequency: .monthly,
            anchorDate: date("2026-01-01")
        )
        context.insert(rule)

        viewModel.generateMissingTransactions(
            for: rule,
            upTo: date("2026-06-15"),
            in: context
        )

        let generated = try! context.fetch(FetchDescriptor<Transaction>())
        #expect(generated.count == 5) // Feb, Mar, Apr, May, Jun occurrences
    }

    @Test func pausedRuleNeverGeneratesTransactions() {
        let viewModel = RecurringRuleViewModel()
        let context = makeInMemoryContext()

        let rule = RecurringRule(
            title: "Gym",
            type: .expense,
            amount: 300_000,
            frequency: .monthly,
            anchorDate: date("2026-01-01"),
            isPaused: true
        )
        context.insert(rule)

        viewModel.generateMissingTransactions(
            for: rule,
            upTo: date("2026-12-31"),
            in: context
        )

        let generated = try! context.fetch(FetchDescriptor<Transaction>())
        #expect(generated.isEmpty)
    }

    @Test func ruleNeverGeneratesPastItsEndDate() {
        let viewModel = RecurringRuleViewModel()
        let context = makeInMemoryContext()

        // A 3-month subscription that should stop generating after April.
        let rule = RecurringRule(
            title: "Trial subscription",
            type: .expense,
            amount: 50_000,
            frequency: .monthly,
            anchorDate: date("2026-02-01"),
            endDate: date("2026-04-15")
        )
        context.insert(rule)

        viewModel.generateMissingTransactions(
            for: rule,
            upTo: date("2026-12-31"), // far beyond the end date
            in: context
        )

        let generated = try! context.fetch(FetchDescriptor<Transaction>())
        // Should generate Mar 1 and Apr 1 only — May 1 is past the end date.
        #expect(generated.count == 2)
    }

    @Test func runningTwiceInARowNeverDuplicatesTransactions() {
        // This is the regression test for the exact bug class we found
        // earlier with duplicate categories — running generation twice
        // must never create the same occurrence twice.
        let viewModel = RecurringRuleViewModel()
        let context = makeInMemoryContext()

        let rule = RecurringRule(
            title: "Spotify",
            type: .expense,
            amount: 60_000,
            frequency: .monthly,
            anchorDate: date("2026-05-01")
        )
        context.insert(rule)

        let referenceDate = date("2026-06-10")
        viewModel.generateMissingTransactions(for: rule, upTo: referenceDate, in: context)
        viewModel.generateMissingTransactions(for: rule, upTo: referenceDate, in: context) // run again

        let generated = try! context.fetch(FetchDescriptor<Transaction>())
        #expect(generated.count == 1)
    }
}
