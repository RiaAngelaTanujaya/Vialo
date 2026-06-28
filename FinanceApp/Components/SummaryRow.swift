
import SwiftUI

struct SummaryRow: View {
    let income: Int
    let expense: Int
    let balance: Int

    var body: some View {
        HStack(spacing: 0) {
            summaryItem(label: "Income",   amount: income,  color: .financeIncome)
            Divider().frame(height: 32)
            summaryItem(label: "Expenses", amount: expense, color: .primary)
            Divider().frame(height: 32)
            summaryItem(label: "Balance",  amount: balance, color: balance >= 0 ? .financePositive : .financeDanger)
        }
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }

    private func summaryItem(label: String, amount: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(amount.rupiahFormatted)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(color)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}


enum Presets {
    static let categoryIcons: [String] = [
        "fork.knife", "car.fill", "cart.fill", "gamecontroller.fill",
        "cross.fill", "doc.text.fill", "briefcase.fill", "laptopcomputer",
        "chart.line.uptrend.xyaxis", "ellipsis.circle.fill",
        "house.fill", "tram.fill", "airplane", "gift.fill",
    ]

    static let walletIcons: [String] = [
        "banknote", "creditcard", "building.columns",
        "banknote.fill", "wallet.pass.fill", "dollarsign.circle.fill"
    ]

    static let swatchColors: [String] = [
        "#E11D48", "#F97316", "#84CC16", "#16A34A", "#0891B2",
        "#2563EB", "#7C3AED", "#C026D3", "#EC4899", "#9CA3AF"
    ]
}
