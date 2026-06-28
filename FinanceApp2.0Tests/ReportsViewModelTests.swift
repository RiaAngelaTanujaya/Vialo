//
//  ReportsViewModelTests.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// ReportsViewModelTests.swift
// Tests the monthly filtering, sums, and category grouping logic behind
// the Reports tab — including a regression test for the duplicate
// category bug found earlier (two Category rows with the same name
// but different IDs should never be possible to merge incorrectly,
// but this test locks in that grouping is keyed by id, not name).

import Testing
import Foundation
@testable import FinanceApp2_0

struct ReportsViewModelTests {

    private func date(_ string: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter.date(from: string)!
    }

    // MARK: - Monthly income/expense/balance

    @Test func monthlyExpenseSumsOnlyExpensesInThatMonth() {
        let viewModel = ReportsViewModel()

        let groceries = Transaction(title: "Groceries", type: .expense, amount: 100_000, date: date("2026-04-05"))
        let salary    = Transaction(title: "Salary",    type: .income,  amount: 5_000_000, date: date("2026-04-01"))
        let mayExpense = Transaction(title: "Next month", type: .expense, amount: 50_000, date: date("2026-05-01"))

        let result = viewModel.monthlyExpense(from: [groceries, salary, mayExpense], month: 4, year: 2026)
        #expect(result == 100_000)
    }

    @Test func monthlyIncomeSumsOnlyIncomeInThatMonth() {
        let viewModel = ReportsViewModel()

        let salary    = Transaction(title: "Salary", type: .income, amount: 5_000_000, date: date("2026-04-01"))
        let groceries = Transaction(title: "Groceries", type: .expense, amount: 100_000, date: date("2026-04-05"))

        let result = viewModel.monthlyIncome(from: [salary, groceries], month: 4, year: 2026)
        #expect(result == 5_000_000)
    }

    @Test func monthlyBalanceIsIncomeMinusExpense() {
        let viewModel = ReportsViewModel()

        let salary    = Transaction(title: "Salary", type: .income, amount: 5_000_000, date: date("2026-04-01"))
        let groceries = Transaction(title: "Groceries", type: .expense, amount: 100_000, date: date("2026-04-05"))

        let result = viewModel.monthlyBalance(from: [salary, groceries], month: 4, year: 2026)
        #expect(result == 4_900_000)
    }

    @Test func monthlyBalanceIsZeroWhenNoTransactionsExist() {
        let viewModel = ReportsViewModel()
        let result = viewModel.monthlyBalance(from: [], month: 6, year: 2026)
        #expect(result == 0)
    }

    @Test func monthlyExpenseIgnoresTransactionsFromTheSameMonthDifferentYear() {
        let viewModel = ReportsViewModel()

        let thisYear = Transaction(title: "This year", type: .expense, amount: 100_000, date: date("2026-04-05"))
        let lastYear = Transaction(title: "Last year", type: .expense, amount: 999_000, date: date("2025-04-05"))

        let result = viewModel.monthlyExpense(from: [thisYear, lastYear], month: 4, year: 2026)
        #expect(result == 100_000)
    }

    // MARK: - Category grouping (regression test for the duplicate-category bug)

    @Test func expenseByCategoryGroupsByID_NotByName() {
        let viewModel = ReportsViewModel()

        // Two distinct Category rows that happen to share a name —
        // exactly the situation that caused "Shopping" to appear twice
        // in the donut chart earlier, before the seeding bug was fixed.
        let shoppingA = Category(name: "Shopping", icon: "cart.fill", color: "#F97316")
        let shoppingB = Category(name: "Shopping", icon: "cart.fill", color: "#F97316")

        let tx1 = Transaction(title: "Shoes",  type: .expense, amount: 100_000, category: shoppingA, date: date("2026-04-02"))
        let tx2 = Transaction(title: "Jacket", type: .expense, amount: 200_000, category: shoppingB, date: date("2026-04-03"))

        let breakdown = viewModel.expenseByCategory(from: [tx1, tx2], month: 4, year: 2026)

        // This documents the current, correct-by-design behavior: grouping
        // is keyed by Category.id, so two distinct Category objects never
        // silently merge just because they share a display name. If this
        // test ever needs to change to expect 1 group, that's a deliberate
        // product decision (merge by name), not a quiet regression.
        #expect(breakdown.count == 2)
        #expect(breakdown.reduce(0) { $0 + $1.total } == 300_000)
    }

    @Test func expenseByCategoryMergesTransactionsWithTheSameCategory() {
        let viewModel = ReportsViewModel()
        let food = Category(name: "Food", icon: "fork.knife", color: "#E11D48")

        let tx1 = Transaction(title: "Lunch",  type: .expense, amount: 50_000, category: food, date: date("2026-04-02"))
        let tx2 = Transaction(title: "Dinner", type: .expense, amount: 75_000, category: food, date: date("2026-04-03"))

        let breakdown = viewModel.expenseByCategory(from: [tx1, tx2], month: 4, year: 2026)

        #expect(breakdown.count == 1)
        #expect(breakdown.first?.total == 125_000)
    }

    @Test func expenseByCategoryHandlesTransactionsWithNoCategory() {
        let viewModel = ReportsViewModel()

        let tx1 = Transaction(title: "Misc", type: .expense, amount: 10_000, category: nil, date: date("2026-04-02"))
        let tx2 = Transaction(title: "Other misc", type: .expense, amount: 20_000, category: nil, date: date("2026-04-03"))

        let breakdown = viewModel.expenseByCategory(from: [tx1, tx2], month: 4, year: 2026)

        // Each nil-category transaction currently gets its own random UUID
        // fallback key, so they do NOT merge into one "Uncategorized" group.
        // This test documents that current behavior explicitly.
        #expect(breakdown.count == 2)
    }

    @Test func incomeByCategoryOnlyIncludesIncomeTransactions() {
        let viewModel = ReportsViewModel()
        let salaryCategory = Category(name: "Salary", icon: "briefcase.fill", color: "#2563EB")

        let income  = Transaction(title: "Paycheck", type: .income,  amount: 5_000_000, category: salaryCategory, date: date("2026-04-01"))
        let expense = Transaction(title: "Groceries", type: .expense, amount: 100_000,   category: salaryCategory, date: date("2026-04-02"))

        let breakdown = viewModel.incomeByCategory(from: [income, expense], month: 4, year: 2026)

        #expect(breakdown.count == 1)
        #expect(breakdown.first?.total == 5_000_000)
    }
}
