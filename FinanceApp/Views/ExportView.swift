//
//  ExportView.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// ExportView.swift
// Date-range scoped export to CSV or PDF, shared via the system share sheet.

import SwiftUI
import SwiftData

struct ExportView: View {
    @Query(sort: \Transaction.date) private var allTransactions: [Transaction]

    @State private var startDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var endDate: Date = Date()
    @State private var shareURL: URL?
    @State private var showShareSheet = false

    private let exportViewModel = ExportViewModel()

    private var scopedTransactions: [Transaction] {
        allTransactions.filter { $0.date >= startDate && $0.date <= endDate }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Date range") {
                    DatePicker("From", selection: $startDate, in: ...endDate, displayedComponents: .date)
                    DatePicker("To", selection: $endDate, in: startDate...Date(), displayedComponents: .date)
                }

                Section {
                    Text("\(scopedTransactions.count) transaction(s) in range")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }

                Section("Export") {
                    Button {
                        if let url = exportViewModel.writeCSVToFile(scopedTransactions) {
                            shareURL = url
                            showShareSheet = true
                        }
                    } label: {
                        Label("Export as CSV", systemImage: "doc.text")
                    }
                    .disabled(scopedTransactions.isEmpty)

                    Button {
                        if let url = exportViewModel.writePDFToFile(scopedTransactions, startDate: startDate, endDate: endDate) {
                            shareURL = url
                            showShareSheet = true
                        }
                    } label: {
                        Label("Export as PDF", systemImage: "doc.richtext")
                    }
                    .disabled(scopedTransactions.isEmpty)
                }
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showShareSheet) {
                if let url = shareURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }
}

// UIKit share sheet wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

#Preview {
    ExportView()
        .modelContainer(for: [Transaction.self, Category.self, Wallet.self], inMemory: true)
}