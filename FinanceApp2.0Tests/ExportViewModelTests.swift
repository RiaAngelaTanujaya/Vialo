//
//  ExportViewModelTests.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// ExportViewModelTests.swift
// Tests CSV generation — especially the escaping logic, since a title or
// note containing a comma or quote can silently corrupt the whole file
// if not escaped correctly.

import Testing
import Foundation
@testable import FinanceApp2_0


struct ExportViewModelTests {

    private func date(_ string: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter.date(from: string)!
    }

    @Test func csvIncludesHeaderRow() {
        let viewModel = ExportViewModel()
        let csv = viewModel.buildCSV(from: [])
        #expect(csv.hasPrefix("Date,Title,Type,Amount,Category,Wallet,Note"))
    }

    @Test func csvIncludesOneLinePerTransaction() {
        let viewModel = ExportViewModel()
        let tx1 = Transaction(title: "Coffee", type: .expense, amount: 25_000, date: date("2026-06-01"))
        let tx2 = Transaction(title: "Salary", type: .income,  amount: 5_000_000, date: date("2026-06-02"))

        let csv = viewModel.buildCSV(from: [tx1, tx2])
        let lines = csv.split(separator: "\n")

        #expect(lines.count == 3) // header + 2 rows
    }

    @Test func csvSortsTransactionsByDateAscending() {
        let viewModel = ExportViewModel()
        let later   = Transaction(title: "Later",   type: .expense, amount: 1, date: date("2026-06-10"))
        let earlier = Transaction(title: "Earlier", type: .expense, amount: 1, date: date("2026-06-01"))

        let csv = viewModel.buildCSV(from: [later, earlier])
        let lines = csv.split(separator: "\n")

        // Row 1 is the header, so row 2 should be the earlier transaction.
        #expect(lines[1].contains("Earlier"))
        #expect(lines[2].contains("Later"))
    }

    @Test func titleContainingACommaGetsWrappedInQuotes() {
        let viewModel = ExportViewModel()
        let tx = Transaction(title: "Dinner, drinks, and dessert", type: .expense, amount: 150_000, date: date("2026-06-01"))

        let csv = viewModel.buildCSV(from: [tx])

        // Without escaping, the commas inside the title would be misread
        // as extra columns and shift every value after it.
        #expect(csv.contains("\"Dinner, drinks, and dessert\""))
    }

    @Test func noteContainingAQuoteCharacterIsEscapedCorrectly() {
        let viewModel = ExportViewModel()
        let tx = Transaction(title: "Gift", type: .expense, amount: 50_000, date: date("2026-06-01"), note: "She said \"thank you\"")

        let csv = viewModel.buildCSV(from: [tx])

        // CSV escaping rule: a literal " inside a quoted field becomes "".
        #expect(csv.contains("\"She said \"\"thank you\"\"\""))
    }

    @Test func plainTitleWithNoSpecialCharactersIsNotQuoted() {
        let viewModel = ExportViewModel()
        let tx = Transaction(title: "Netflix", type: .expense, amount: 54_000, date: date("2026-06-01"))

        let csv = viewModel.buildCSV(from: [tx])

        // Quoting everything would still be valid CSV, but unnecessary
        // quotes make the file harder to read when opened in a text editor.
        #expect(csv.contains(",Netflix,"))
        #expect(!csv.contains("\"Netflix\""))
    }

    @Test func emptyTransactionListProducesOnlyTheHeaderRow() {
        let viewModel = ExportViewModel()
        let csv = viewModel.buildCSV(from: [])
        let lines = csv.split(separator: "\n")
        #expect(lines.count == 1)
    }
}
