//
//  BillSplitResultsView.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// BillSplitResultsView.swift
// Shows the computed per-person split and lets the user share it via
// the system share sheet (text summary — works in any chat app).

import SwiftUI

struct BillSplitResultsView: View {
    @Environment(\.dismiss) private var dismiss
    let split: BillSplit

    @State private var showShareSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryCard
                personRows
                shareButton
            }
            .padding()
        }
        .navigationTitle(split.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Done") { dismiss() }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareText])
        }
    }

    private var summaryCard: some View {
        VStack(spacing: 4) {
            Text("Total").font(.caption).foregroundStyle(.secondary)
            Text(split.total.rupiahFormatted)
                .font(.title)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var personRows: some View {
        VStack(spacing: 8) {
            ForEach(split.participants, id: \.self) { person in
                HStack {
                    Text(person).font(.body)
                    Spacer()
                    Text(split.amountOwed(by: person).rupiahFormatted)
                        .font(.body)
                        .fontWeight(.semibold)
                }
                .padding()
                .background(Color(.systemGray6).opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(person) owes \(split.amountOwed(by: person).rupiahFormatted)")
            }
        }
    }

    private var shareButton: some View {
        Button {
            showShareSheet = true
        } label: {
            Label("Share result", systemImage: "square.and.arrow.up")
                .font(.body)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.financeAccent)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private var shareText: String {
        var lines = ["\(split.title)", "Total: \(split.total.rupiahFormatted)", ""]
        for person in split.participants {
            lines.append("\(person): \(split.amountOwed(by: person).rupiahFormatted)")
        }
        return lines.joined(separator: "\n")
    }
}