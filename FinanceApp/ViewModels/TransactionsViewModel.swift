
import Foundation
import Observation

@Observable
class TransactionsViewModel {
    var selectedDate: Date = Date()
    var searchQuery: String = ""


    var isSearching: Bool {
        !searchQuery.isEmpty
    }

    func displayedTransactions(from transactions: [Transaction]) -> [Transaction] {
        if isSearching {
            return transactions.filter {
                $0.title.localizedCaseInsensitiveContains(searchQuery)
            }
        } else {
            return transactions
                .filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
                .sorted { $0.date > $1.date }
        }
    }

  
    func groupedByDate(from transactions: [Transaction]) -> [(date: Date, transactions: [Transaction])] {
        let displayed = displayedTransactions(from: transactions)
        let dict = Dictionary(grouping: displayed) { tx in
            Calendar.current.startOfDay(for: tx.date)
        }
        return dict.keys.sorted(by: >).map { date in
            (date: date, transactions: dict[date]!.sorted { $0.date > $1.date })
        }
    }


    func totalIncome(from transactions: [Transaction], for date: Date) -> Int {
        transactions
            .filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    func totalExpense(from transactions: [Transaction], for date: Date) -> Int {
        transactions
            .filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    func balance(from transactions: [Transaction], for date: Date) -> Int {
        totalIncome(from: transactions, for: date) -
        totalExpense(from: transactions, for: date)
    }
}
