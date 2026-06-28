import Foundation
import SwiftData

// MARK: - Frequency
// An enum: this value can only ever be one of these three cases.
// Using an enum instead of a String prevents typos like "Weekly " or "weekly"
// ever sneaking into the database — the compiler enforces it.
enum RecurrenceFrequency: String, Codable, CaseIterable {
    case weekly  = "weekly"
    case monthly = "monthly"
    case yearly  = "yearly"

    // Human-readable label for use in pickers
    var displayName: String {
        switch self {
        case .weekly:  return "Weekly"
        case .monthly: return "Monthly"
        case .yearly:  return "Yearly"
        }
    }
}

@Model
class RecurringRule {
    var id: UUID = UUID()

    // MARK: - Identity (same shape as Transaction, so generating
    // a real Transaction from this rule is just copying these fields across)
    var title: String = ""
    var type: TransactionType = TransactionType.expense
    var amount: Int = 0
    var note: String?

    @Relationship(deleteRule: .nullify)
    var category: Category?

    @Relationship(deleteRule: .nullify)
    var wallet: Wallet?

    // MARK: - Schedule
    var frequency: RecurrenceFrequency = RecurrenceFrequency.monthly
    var anchorDate: Date = Date()        // the date this rule "anchors" to — e.g. the 25th of the month
    var endDate: Date?          // nil means "repeats forever"
    var isPaused: Bool = false
    var lastGeneratedDate: Date? // tracks the most recent occurrence we've created, so we never duplicate or skip one

    // MARK: - Reminder (used later by the bill reminders feature)
    var reminderEnabled: Bool = false
    var reminderLeadDays: Int = 1

    init(
        title: String,
        type: TransactionType,
        amount: Int,
        category: Category? = nil,
        wallet: Wallet? = nil,
        note: String? = nil,
        frequency: RecurrenceFrequency,
        anchorDate: Date,
        endDate: Date? = nil,
        isPaused: Bool = false,
        lastGeneratedDate: Date? = nil,
        reminderEnabled: Bool = false,
        reminderLeadDays: Int = 1
    ) {
        self.id                = UUID()
        self.title             = title
        self.type              = type
        self.amount            = amount
        self.category          = category
        self.wallet            = wallet
        self.note              = note
        self.frequency         = frequency
        self.anchorDate        = anchorDate
        self.endDate           = endDate
        self.isPaused          = isPaused
        self.lastGeneratedDate = lastGeneratedDate
        self.reminderEnabled   = reminderEnabled
        self.reminderLeadDays  = reminderLeadDays
    }
}
