// BillSplitView.swift
// Manual entry for splitting a receipt between people. No camera or OCR yet —
// this is the foundation that OCR will later auto-fill into, with the user
// always able to fix what the scanner gets wrong.

import SwiftUI

struct BillSplitView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var participantsText: String = ""
    @State private var lineItems: [BillLineItem]
    @State private var showResults = false

    // When arriving from a scan, items come pre-filled and already reviewed —
    // the user just adds participant names and assigns who owes what.
    init(prefilledItems: [BillLineItem] = []) {
        self._lineItems = State(initialValue: prefilledItems)
    }

    private var participants: [String] {
        participantsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    private var split: BillSplit {
        BillSplit(title: title.isEmpty ? "Bill split" : title,
                  participants: participants,
                  lineItems: lineItems)
    }

    private var canCalculate: Bool {
        !participants.isEmpty && !lineItems.isEmpty && split.unassignedItems.isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                titleField
                participantsField

                if !participants.isEmpty {
                    lineItemsSection
                    addItemButton
                }

                if !lineItems.isEmpty && !split.unassignedItems.isEmpty {
                    unassignedWarning
                }

                calculateButton
            }
            .padding()
        }
        .navigationTitle("Split a bill")
        .navigationBarTitleDisplayMode(.inline)
//        .toolbar {
//            ToolbarItem(placement: .cancellationAction) {
//                Button { dismiss() } label: { Image(systemName: "xmark") }
//                    .accessibilityLabel("Cancel")
//            }
//            ToolbarItem(placement: .confirmationAction) {
//                Button("Calculate") {
//                    showResults = true
//                }
//                .fontWeight(.semibold)
//                .disabled(!canCalculate)
//            }
//        }
        .sheet(isPresented: $showResults) {
            NavigationStack {
                BillSplitResultsView(split: split)
            }
        }
    }

    // MARK: - Sections

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("What's this for?").font(.caption).foregroundStyle(.secondary)
            TextField("Example: Dinner at Sate House", text: $title)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Bill title")
        }
    }

    private var participantsField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Who's splitting this?").font(.caption).foregroundStyle(.secondary)
            TextField("Names, separated by commas", text: $participantsText)
                .autocorrectionDisabled()
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Participant names, comma separated")

            if !participants.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(participants, id: \.self) { name in
                            Text(name)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color(.systemGray5))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    private var lineItemsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Items").font(.caption).foregroundStyle(.secondary)

            ForEach($lineItems) { $item in
                lineItemRow($item)
            }
        }
    }

    private func lineItemRow(_ item: Binding<BillLineItem>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Item name", text: item.name)
                    .textFieldStyle(.plain)
                Spacer()
                TextField("0", text: Binding(
                    get: { item.wrappedValue.amount == 0 ? "" : String(item.wrappedValue.amount) },
                    set: { item.wrappedValue.amount = Int($0) ?? 0 }
                ))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 100)
                Button {
                    lineItems.removeAll { $0.id == item.wrappedValue.id }
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(Color.financeDanger)
                }
                .accessibilityLabel("Remove item")
            }

            // Assign this item to one or more participants — supports
            // shared items (e.g. an appetizer split 3 ways).
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(participants, id: \.self) { name in
                        let isAssigned = item.wrappedValue.assignedTo.contains(name)
                        Button {
                            if isAssigned {
                                item.wrappedValue.assignedTo.removeAll { $0 == name }
                            } else {
                                item.wrappedValue.assignedTo.append(name)
                            }
                        } label: {
                            Text(name)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(isAssigned ? Color.financeAccent.opacity(0.2) : Color(.systemGray6))
                                .foregroundStyle(isAssigned ? Color.financeAccent : .secondary)
                                .clipShape(Capsule())
                        }
                        .accessibilityLabel("\(name), \(isAssigned ? "assigned" : "not assigned")")
                        .accessibilityAddTraits(isAssigned ? .isSelected : [])
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var addItemButton: some View {
        Button {
            lineItems.append(BillLineItem(name: "", amount: 0, assignedTo: []))
        } label: {
            Label("Add item", systemImage: "plus.circle.fill")
                .font(.subheadline)
        }
    }

    private var unassignedWarning: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.orange)
            Text("\(split.unassignedItems.count) item(s) aren't assigned to anyone yet")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var calculateButton: some View {
        Button {
            showResults = true
        } label: {
            Text("Calculate split")
                .font(.body)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(canCalculate ? Color.financeAccent : Color(.systemGray4))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(!canCalculate)
    }
}
