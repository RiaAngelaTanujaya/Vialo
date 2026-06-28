// RecurringRuleFormView.swift
// Form for creating and editing recurring transaction rules.
// Mirrors NewTransactionView's structure and validation pattern.

import SwiftUI
import SwiftData

enum RecurringRuleFormMode {
    case add
    case edit(RecurringRule)
}

struct RecurringRuleFormView: View {
    @Environment(\.dismiss)      private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme)  private var colorScheme

    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \Wallet.name)   private var wallets: [Wallet]

    let mode: RecurringRuleFormMode

    // MARK: - Form state
    @State private var type: TransactionType         = .expense
    @State private var amountText: String            = ""
    @State private var title: String                 = ""
    @State private var selectedCategory: Category?
    @State private var selectedWallet: Wallet?
    @State private var frequency: RecurrenceFrequency = .monthly
    @State private var startDate: Date                = Date()
    @State private var hasEndDate: Bool                = false
    @State private var endDate: Date                   = Date()
    @State private var note: String                    = ""
    @State private var reminderEnabled: Bool            = false
    @State private var reminderLeadDays: Int            = 1

    @State private var showDatePicker        = false
    @State private var showNewCategory       = false
    @State private var showNewWallet         = false
    @State private var hasAttemptedSave      = false

    // Set once we know whether this rule has already generated
    // a transaction — if so, its start date can no longer move.
    @State private var hasAlreadyFired       = false

    // MARK: - Validation
    private var amountIsValid: Bool {
        !amountText.isEmpty && rawAmount != nil
    }

    private var titleIsValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var isValid: Bool {
        amountIsValid && titleIsValid
    }

    private var rawAmount: Int? {
        Int(amountText.replacingOccurrences(of: ".", with: ""))
    }

    private var isEditMode: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                typeToggle
                amountField
                titleField
                categorySection
                walletSection
                frequencySection
                startDateSection
                endDateSection
                reminderSection
                noteField
                saveButton
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(isEditMode ? "Edit Recurring" : "New Recurring")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button { dismiss() } label: { Image(systemName: "xmark") }
                    .accessibilityLabel("Cancel")
            }
//            ToolbarItem(placement: .confirmationAction) {
//                Button("Save") {
//                    hasAttemptedSave = true
//                    guard isValid else { return }
//                    save()
//                }
//                .fontWeight(.semibold)
//                .disabled(!isValid)
//            }
        }
        .onAppear { setup() }
    }

    // MARK: - Setup
    private func setup() {
        if case .edit(let rule) = mode {
            type             = rule.type
            amountText       = formatAmount(rule.amount)
            title            = rule.title
            selectedCategory = rule.category
            selectedWallet   = rule.wallet
            frequency        = rule.frequency
            startDate        = rule.anchorDate
            hasEndDate       = rule.endDate != nil
            endDate          = rule.endDate ?? Date()
            note             = rule.note ?? ""
            reminderEnabled  = rule.reminderEnabled
            reminderLeadDays = rule.reminderLeadDays
            hasAlreadyFired  = rule.lastGeneratedDate != nil
        } else {
            selectedCategory = categories.first
            selectedWallet   = wallets.first
        }
    }

    // MARK: - Amount formatting (same pattern as NewTransactionView)
    private func formatAmount(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.groupingSeparator = "."
        formatter.groupingSize = 3
        formatter.usesGroupingSeparator = true
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private func onAmountChange(_ raw: String) {
        let digits = raw.replacingOccurrences(of: ".", with: "")
            .filter { $0.isNumber }
        if let value = Int(digits) {
            amountText = formatAmount(value)
        } else {
            amountText = ""
        }
    }

    // MARK: - Sections

    private var typeToggle: some View {
        Picker("Type", selection: $type) {
            Text("Expense").tag(TransactionType.expense)
            Text("Income").tag(TransactionType.income)
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Transaction type")
    }

    private var amountField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Amount").font(.caption).foregroundStyle(.secondary)
            HStack {
                Text("Rp").font(.title2).fontWeight(.medium).foregroundStyle(.secondary)
                TextField("0", text: $amountText)
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundStyle(type == .income ? Color.financeIncome : Color.primary)
                    .keyboardType(.numberPad)
                    .onChange(of: amountText) { _, new in onAmountChange(new) }
                    .accessibilityLabel("Amount in Rupiah")
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(hasAttemptedSave && !amountIsValid ? Color.financeDanger.opacity(0.8) : .clear, lineWidth: 1.5)
            )

            if hasAttemptedSave && !amountIsValid {
                Text("Amount is required").font(.caption).foregroundStyle(Color.financeDanger)
            }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Title").font(.caption).foregroundStyle(.secondary)
            TextField("Example: Netflix", text: $title)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.sentences)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(hasAttemptedSave && !titleIsValid ? Color.financeDanger.opacity(0.8) : .clear, lineWidth: 1.5)
                )
                .accessibilityLabel("Recurring transaction title")

            if hasAttemptedSave && !titleIsValid {
                Text("Title is required").font(.caption).foregroundStyle(Color.financeDanger)
            }
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category").font(.caption).foregroundStyle(.secondary)
            let columns = Array(repeating: GridItem(.flexible()), count: 4)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(categories) { cat in
                    Button {
                        selectedCategory = cat
                    } label: {
                        VStack(spacing: 4) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(selectedCategory?.id == cat.id
                                          ? Color(hex: cat.color).opacity(0.2)
                                          : Color(.systemGray6))
                                Image(systemName: cat.icon)
                                    .font(.system(size: 18))
                                    .foregroundStyle(Color.accessibleHex(cat.color, for: colorScheme))
                            }
                            .frame(height: 52)
                            Text(cat.name).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(cat.name)
                    .accessibilityAddTraits(selectedCategory?.id == cat.id ? .isSelected : [])
                }
            }
        }
    }

    private var walletSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Wallet").font(.caption).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(wallets) { wallet in
                        Button {
                            selectedWallet = wallet
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: wallet.icon).font(.system(size: 13))
                                Text(wallet.name).font(.subheadline)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selectedWallet?.id == wallet.id
                                        ? Color(hex: wallet.color).opacity(0.15)
                                        : Color(.systemGray6))
                            .clipShape(Capsule())
                            .foregroundStyle(selectedWallet?.id == wallet.id
                                             ? Color.accessibleHex(wallet.color, for: colorScheme)
                                             : .secondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(wallet.name)
                        .accessibilityAddTraits(selectedWallet?.id == wallet.id ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var frequencySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Repeat").font(.caption).foregroundStyle(.secondary)
            Picker("Frequency", selection: $frequency) {
                ForEach(RecurrenceFrequency.allCases, id: \.self) { freq in
                    Text(freq.displayName).tag(freq)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Repeat frequency")
        }
    }

    // Start date: today or future only while the rule has never fired.
    // Once it has generated at least one transaction, it's locked —
    // moving it backward could conflict with lastGeneratedDate and
    // cause duplicate or skipped occurrences.
    private var startDateSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Start date").font(.caption).foregroundStyle(.secondary)

            if hasAlreadyFired {
                HStack {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(startDate.dayMonthYear)
                        .foregroundStyle(.primary)
                    Spacer()
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Start date \(startDate.dayMonthYear), locked because this rule has already run")
                .accessibilityHint("Start date can't change after a recurring transaction has been generated")
            } else {
                Button {
                    withAnimation(.spring(duration: 0.3)) { showDatePicker.toggle() }
                } label: {
                    HStack {
                        Image(systemName: "calendar").foregroundStyle(Color.financeAccent)
                        Text(startDate.dayMonthYear).foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                            .foregroundStyle(.secondary).font(.caption)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Start date \(startDate.dayMonthYear)")
                .accessibilityHint("Tap to choose a date")

                if showDatePicker {
                    DatePicker(
                        "Start date",
                        selection: $startDate,
                        in: Date()...,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .accentColor(Color.financeAccent)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
    }

    private var endDateSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle("Set an end date", isOn: $hasEndDate.animation())
                .font(.subheadline)

            if hasEndDate {
                DatePicker(
                    "End date",
                    selection: $endDate,
                    in: startDate...,
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .accentColor(Color.financeAccent)
            }
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle("Remind me before it's due", isOn: $reminderEnabled.animation())
                .font(.subheadline)

            if reminderEnabled {
                HStack {
                    Text("Remind").font(.subheadline)
                    Spacer()
                    Picker("Lead days", selection: $reminderLeadDays) {
                        ForEach([1, 2, 3, 5, 7], id: \.self) { day in
                            Text("\(day) day\(day == 1 ? "" : "s") before").tag(day)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
        }
    }

    private var noteField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Note (optional)").font(.caption).foregroundStyle(.secondary)
            TextField("Add a note...", text: $note, axis: .vertical)
                .lineLimit(2...4)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Additional note")
        }
    }

    private var saveButton: some View {
        Button {
            hasAttemptedSave = true
            guard isValid else { return }
            save()
        } label: {
            Text(isEditMode ? "Save Changes" : "Add Recurring Transaction")
                .font(.body)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isValid ? Color.financeAccent : Color(.systemGray4))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityLabel(isEditMode ? "Save recurring transaction changes" : "Add new recurring transaction")
    }

    // MARK: - Save
    private func save() {
        guard let amount = rawAmount else { return }
        let resolvedEndDate: Date? = hasEndDate ? endDate : nil
        let viewModel = RecurringRuleViewModel()
        var savedRule: RecurringRule

        switch mode {
        case .add:
            let rule = RecurringRule(
                title: title,
                type: type,
                amount: amount,
                category: selectedCategory,
                wallet: selectedWallet,
                note: note.isEmpty ? nil : note,
                frequency: frequency,
                anchorDate: startDate,
                endDate: resolvedEndDate,
                reminderEnabled: reminderEnabled,
                reminderLeadDays: reminderLeadDays
            )
            context.insert(rule)
            try? context.save()
            savedRule = rule

        case .edit(let rule):
            rule.title    = title
            rule.type     = type
            rule.amount   = amount
            rule.category = selectedCategory
            rule.wallet   = selectedWallet
            rule.note     = note.isEmpty ? nil : note
            rule.frequency = frequency
            // anchorDate is intentionally left untouched if the UI is locked —
            // the locked state never lets startDate change in the first place.
            rule.anchorDate = startDate
            rule.endDate = resolvedEndDate
            rule.reminderEnabled = reminderEnabled
            rule.reminderLeadDays = reminderLeadDays
            try? context.save()
            savedRule = rule
        }

        if reminderEnabled {
            NotificationManager.shared.requestAuthorizationIfNeeded()
        }
        let cursor = savedRule.lastGeneratedDate ?? savedRule.anchorDate
        let anchorDay = Calendar.current.component(.day, from: savedRule.anchorDate)
        let next = viewModel.nextDueDate(after: cursor, frequency: savedRule.frequency, anchorDay: anchorDay)
        NotificationManager.shared.syncReminder(for: savedRule, nextDueDate: next)

        dismiss()
    }
}
