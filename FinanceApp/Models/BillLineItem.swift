//
//  BillLineItem.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// BillSplit.swift
// A one-off bill split between people. Not a SwiftData @Model on purpose —
// a split is a temporary calculation tool, not a transaction record. Once
// the user is happy with the result, THEY decide whether to log a real
// Transaction for their own share — the split itself isn't persisted data.

import Foundation

struct BillLineItem: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var amount: Int
    var assignedTo: [String] // participant names sharing this item

    // Each assigned person pays an equal share of this one item.
    var perPersonShare: Int {
        guard !assignedTo.isEmpty else { return 0 }
        return amount / assignedTo.count
    }
}

struct BillSplit: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var participants: [String]
    var lineItems: [BillLineItem]
    var date: Date = Date()
    var note: String?

    var total: Int {
        lineItems.reduce(0) { $0 + $1.amount }
    }

    // How much each named participant owes, summed across every line
    // item they're assigned to. Returns participants with zero owed too,
    // so the results screen can show "Budi: Rp 0" rather than omitting him.
    func amountOwed(by participant: String) -> Int {
        lineItems
            .filter { $0.assignedTo.contains(participant) }
            .reduce(0) { $0 + $1.perPersonShare }
    }

    // Items nobody has claimed yet — surfaced in the UI so a user notices
    // before sharing results that don't add up to the receipt's total.
    var unassignedItems: [BillLineItem] {
        lineItems.filter { $0.assignedTo.isEmpty }
    }
}