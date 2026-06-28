//
//  ExportViewModel.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// ExportViewModel.swift
// Builds CSV text and a PDF report for a date-scoped set of transactions.

import Foundation
import UIKit
import PDFKit

@Observable
class ExportViewModel {

    // MARK: - CSV

    func buildCSV(from transactions: [Transaction]) -> String {
        var lines = ["Date,Title,Type,Amount,Category,Wallet,Note"]

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        for tx in transactions.sorted(by: { $0.date < $1.date }) {
            let fields = [
                formatter.string(from: tx.date),
                csvEscape(tx.title),
                tx.type == .income ? "Income" : "Expense",
                String(tx.amount),
                csvEscape(tx.category?.name ?? ""),
                csvEscape(tx.wallet?.name ?? ""),
                csvEscape(tx.note ?? "")
            ]
            lines.append(fields.joined(separator: ","))
        }

        return lines.joined(separator: "\n")
    }

    private func csvEscape(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return value
    }

    func writeCSVToFile(_ transactions: [Transaction], filename: String = "transactions.csv") -> URL? {
        let csv = buildCSV(from: transactions)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    // MARK: - PDF

    func writePDFToFile(
        _ transactions: [Transaction],
        startDate: Date,
        endDate: Date,
        filename: String = "report.pdf"
    ) -> URL? {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)

        do {
            try renderer.writePDF(to: url) { context in
                drawReport(transactions: transactions, startDate: startDate, endDate: endDate, in: context, pageRect: pageRect)
            }
            return url
        } catch {
            return nil
        }
    }

    private func drawReport(
        transactions: [Transaction],
        startDate: Date,
        endDate: Date,
        in context: UIGraphicsPDFRendererContext,
        pageRect: CGRect
    ) {
        let margin: CGFloat = 40
        var y: CGFloat = margin

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "d MMM yyyy"

        let sorted = transactions.sorted(by: { $0.date < $1.date })
        let income = sorted.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
        let expense = sorted.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }

        context.beginPage()

        // Header
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 20)
        ]
        "Transaction Report".draw(at: CGPoint(x: margin, y: y), withAttributes: titleAttrs)
        y += 28

        let subtitleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12),
            .foregroundColor: UIColor.darkGray
        ]
        "\(dateFormatter.string(from: startDate)) – \(dateFormatter.string(from: endDate))"
            .draw(at: CGPoint(x: margin, y: y), withAttributes: subtitleAttrs)
        y += 24

        // Summary
        let summaryAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 13)]
        "Income: \(income.rupiahFormatted)    Expenses: \(expense.rupiahFormatted)    Net: \((income - expense).rupiahFormatted)"
            .draw(at: CGPoint(x: margin, y: y), withAttributes: summaryAttrs)
        y += 30

        // Table header
        let headerAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 11)]
        let columnX: [CGFloat] = [margin, margin + 80, margin + 280, margin + 380]
        "Date".draw(at: CGPoint(x: columnX[0], y: y), withAttributes: headerAttrs)
        "Title".draw(at: CGPoint(x: columnX[1], y: y), withAttributes: headerAttrs)
        "Category".draw(at: CGPoint(x: columnX[2], y: y), withAttributes: headerAttrs)
        "Amount".draw(at: CGPoint(x: columnX[3], y: y), withAttributes: headerAttrs)
        y += 18

        let rowAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10)]

        for tx in sorted {
            if y > pageRect.height - margin - 20 {
                context.beginPage()
                y = margin
            }
            dateFormatter.string(from: tx.date).draw(at: CGPoint(x: columnX[0], y: y), withAttributes: rowAttrs)
            tx.title.draw(at: CGPoint(x: columnX[1], y: y), withAttributes: rowAttrs)
            (tx.category?.name ?? "—").draw(at: CGPoint(x: columnX[2], y: y), withAttributes: rowAttrs)
            let amountText = (tx.type == .income ? "+" : "-") + tx.amount.rupiahFormatted
            amountText.draw(at: CGPoint(x: columnX[3], y: y), withAttributes: rowAttrs)
            y += 16
        }
    }
}