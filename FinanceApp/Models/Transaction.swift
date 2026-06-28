import Foundation
import SwiftData

@Model
class Transaction {
    var id: UUID = UUID()
    var title: String = ""
    var type: TransactionType = TransactionType.expense
    var amount: Int = 0
    var date: Date = Date()
    var note: String?

   
    @Relationship(deleteRule: .nullify)
    var category: Category?

    @Relationship(deleteRule: .nullify)
    var wallet: Wallet?

    init(
        title: String,
        type: TransactionType,
        amount: Int,
        category: Category? = nil,
        wallet: Wallet? = nil,
        date: Date,
        note: String? = nil
    ) {
        self.id       = UUID()
        self.title    = title
        self.type     = type
        self.amount   = amount
        self.category = category
        self.wallet   = wallet
        self.date     = date
        self.note     = note
    }
}

enum TransactionType: String, Codable {
    case income  = "income"
    case expense = "expense"
}
