//
//  BillSplitReviewView.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// BillSplitReviewView.swift
// The scan produced a guess. This screen is where that guess becomes
// the truth — every name, amount, and row is editable, addable, deletable.
// Nothing here is "confirm this" — it's "fix this until it's right."

import SwiftUI

struct BillSplitReviewView: View {
    let scannedItems: [BillLineItem]
    let receiptImage: UIImage?

    @State private var items: [BillLineItem]
    @State private var showOriginalPhoto = false
    @State private var navigateToSplit = false

    init(scannedItems: [BillLineItem], receiptImage: UIImage?) {
        self.scannedItems = scannedItems
        self.receiptImage = receiptImage
        self._items = State(initialValue: scannedItems)
    }

    private var detectedTotal: Int {
        items.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header

                ForEach($items) { $item in
                    reviewRow($item)
                }

                addItemButton
                totalRow
                continueButton
            }
            .padding()
        }
        .navigationTitle("Review items")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if receiptImage != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showOriginalPhoto = true
                    } label: {
                        Image(systemName: "photo")
                    }
                    .accessibilityLabel("View original receipt photo")
                }
            }
        }
        .sheet(isPresented: $showOriginalPhoto) {
            if let receiptImage {
                NavigationStack {
                    Image(uiImage: receiptImage)
                        .resizable()
                        .scaledToFit()
                        .navigationTitle("Original photo")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
        .navigationDestination(isPresented: $navigateToSplit) {
            BillSplitView(prefilledItems: items)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(Color.financeAccent)
                Text("Check these against your receipt")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            Text("Scanning isn't perfect — fix anything that's wrong, add anything missing.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.financeAccent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func reviewRow(_ item: Binding<BillLineItem>) -> some View {
        HStack {
            TextField("Item name", text: item.name)
                .textFieldStyle(.plain)

            Spacer()

            HStack(spacing: 2) {
                Text("Rp").font(.subheadline).foregroundStyle(.secondary)
                TextField("0", text: Binding(
                    get: { item.wrappedValue.amount == 0 ? "" : String(item.wrappedValue.amount) },
                    set: { item.wrappedValue.amount = Int($0) ?? 0 }
                ))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            }

            Button {
                items.removeAll { $0.id == item.wrappedValue.id }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(Color.financeDanger)
            }
            .accessibilityLabel("Remove \(item.wrappedValue.name)")
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var addItemButton: some View {
        Button {
            items.append(BillLineItem(name: "", amount: 0, assignedTo: []))
        } label: {
            Label("Add a missed item", systemImage: "plus.circle.fill")
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var totalRow: some View {
        HStack {
            Text("Detected total").font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(detectedTotal.rupiahFormatted).font(.subheadline).fontWeight(.semibold)
        }
        .padding(.top, 4)
    }

    private var continueButton: some View {
        Button {
            navigateToSplit = true
        } label: {
            Text("Looks good — choose who's splitting")
                .font(.body).fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(items.isEmpty ? Color(.systemGray4) : Color.financeAccent)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(items.isEmpty)
    }
}