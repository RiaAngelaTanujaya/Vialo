
import Foundation
import Observation

@Observable
class ReportsViewModel {

    // MARK: - Monthly filter helper
    private func transactions(
        from transactions: [Transaction],
        month: Int,
        year: Int
    ) -> [Transaction] {
        transactions.filter {
            let c = Calendar.current
            return c.component(.month, from: $0.date) == month
                && c.component(.year,  from: $0.date) == year
        }
    }

    // MARK: - Monthly summary
    func monthlyIncome(from transactions: [Transaction], month: Int, year: Int) -> Int {
        self.transactions(from: transactions, month: month, year: year)
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    func monthlyExpense(from transactions: [Transaction], month: Int, year: Int) -> Int {
        self.transactions(from: transactions, month: month, year: year)
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    func monthlyBalance(from transactions: [Transaction], month: Int, year: Int) -> Int {
        monthlyIncome(from: transactions, month: month, year: year) -
        monthlyExpense(from: transactions, month: month, year: year)
    }

    // MARK: - Category breakdown
    func expenseByCategory(
        from transactions: [Transaction],
        month: Int,
        year: Int
    ) -> [(category: Category?, total: Int)] {
        let txs = self.transactions(from: transactions, month: month, year: year)
            .filter { $0.type == .expense }

        var dict: [UUID: (category: Category?, total: Int)] = [:]
        for tx in txs {
            let key = tx.category?.id ?? UUID()
            dict[key] = (
                category: tx.category,
                total: (dict[key]?.total ?? 0) + tx.amount
            )
        }
        return dict.values.sorted { $0.total > $1.total }
    }

    func incomeByCategory(
        from transactions: [Transaction],
        month: Int,
        year: Int
    ) -> [(category: Category?, total: Int)] {
        let txs = self.transactions(from: transactions, month: month, year: year)
            .filter { $0.type == .income }

        var dict: [UUID: (category: Category?, total: Int)] = [:]
        for tx in txs {
            let key = tx.category?.id ?? UUID()
            dict[key] = (
                category: tx.category,
                total: (dict[key]?.total ?? 0) + tx.amount
            )
        }
        return dict.values.sorted { $0.total > $1.total }
    }
}
