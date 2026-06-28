//
//  TransactionRow.swift
//  FinanceApp
//
//  Created by Ria Angela Tanujaya on 17/06/26.
//

import SwiftUI

struct TransactionRow: View {
    @Environment(\.colorScheme) private var colorScheme

    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: transaction.category?.color ?? "#AEB6BF").opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: transaction.category?.icon ?? "questionmark")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.accessibleHex(transaction.category?.color ?? "#AEB6BF", for: colorScheme))
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title)
                    .font(.body)
                    .foregroundStyle(.primary)
                Text([transaction.category?.name, transaction.wallet?.name]
                        .compactMap { $0 }
                        .joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text((transaction.type == .income ? "+" : "-") + transaction.amount.rupiahFormatted)
                .font(.callout)
                .fontWeight(.medium)
                .foregroundStyle(transaction.type == .income ? Color.financeIncome : Color.primary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        let typeText = transaction.type == .income ? "income" : "expense"
        let catName  = transaction.category?.name ?? "no category"
        let walName  = transaction.wallet?.name   ?? "no wallet"
        return "\(transaction.title), \(typeText) \(transaction.amount.rupiahFormatted), \(catName), \(walName)"
    }
}
