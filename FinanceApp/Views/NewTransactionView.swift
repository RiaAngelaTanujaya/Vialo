// NewTransactionView.swift
// Updated:
// 1. hasAttemptedSave → inline validation errors
// 2. Save button moved to bottom of form
// 3. .presentationDetents on sheets
// 4. Pre-select first category + wallet on add mode
// 5. Tab bar hidden on push
// 6. Amount formats with thousands separator as you type

import SwiftUI
import SwiftData

enum TransactionFormMode {
    case add
    case edit(Transaction)
}

struct NewTransactionView: View {
    @Environment(\.dismiss)       private var dismiss
    @Environment(\.modelContext)  private var context
    @Environment(\.colorScheme)   private var colorScheme

    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \Wallet.name)   private var wallets: [Wallet]

    let mode: TransactionFormMode
    var initialDate: Date = Date()

    // MARK: - Form state
    @State private var type: TransactionType  = .expense
    @State private var amountText: String     = ""
    @State private var description: String    = ""
    @State private var selectedCategory: Category?
    @State private var selectedWallet: Wallet?
    @State private var date: Date             = Date()
    @State private var note: String           = ""

    // UI state
    @State private var showDatePicker         = false
    @State private var showNewCategory        = false
    @State private var showNewWallet          = false
    @State private var deleteConfirmPending   = false
    @State private var deleteResetTask: Task<Void, Never>?

   
    @State private var hasAttemptedSave       = false

    // MARK: - Validation
    private var amountIsValid: Bool {
        !amountText.isEmpty && rawAmount != nil
    }

    private var descriptionIsValid: Bool {
        !description.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var isValid: Bool {
        amountIsValid && descriptionIsValid
    }

    // Raw integer from formatted string (strips "." thousands separators)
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
                descriptionField
                categorySection
                walletSection
                dateSection
                noteField
                saveButton

                if isEditMode {
                    deleteButton
                       
                }

                Spacer(minLength: 24)
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(isEditMode ? "Edit Transaction" : "New Transaction")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isEditMode {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Cancel editing transaction")
                }
            }
        }
//        .toolbar(.hidden, for: .tabBar)
        .onAppear { setup() }
    }

    // MARK: - Setup

    private func setup() {
        if case .edit(let tx) = mode {
            // Edit mode: prefill existing values
            type             = tx.type
            amountText       = formatAmount(tx.amount)
            description      = tx.title
            selectedCategory = tx.category
            selectedWallet   = tx.wallet
            date             = tx.date
            note             = tx.note ?? ""
        } else {
            
            selectedCategory = categories.first
            selectedWallet   = wallets.first
            date             = initialDate 
        }
    }

    // MARK: - Amount formatting

    // Formats an Int to Indonesian thousands: 1200000 → "1.200.000"
    private func formatAmount(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.groupingSeparator = "."
        formatter.groupingSize = 3
        formatter.usesGroupingSeparator = true
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    // Called on every keystroke — keeps only digits then reformats
    private func onAmountChange(_ raw: String) {
        let digits = raw.replacingOccurrences(of: ".", with: "")
            .filter { $0.isNumber }
        if let value = Int(digits) {
            amountText = formatAmount(value)
        } else {
            amountText = ""
        }
    }

    // MARK: - Form sections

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
            Text("Amount")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Text("Rp")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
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
                    .stroke(
                        hasAttemptedSave && !amountIsValid ? Color.financeDanger.opacity(0.8) : Color.clear,
                        lineWidth: 1.5
                    )
            )

          
            if hasAttemptedSave && !amountIsValid {
                Text("Amount is required")
                    .font(.caption)
                    .foregroundStyle(Color.financeDanger)
                    .transition(.opacity)
            }
        }
        .onTapGesture { hideKeyboard() }
    }

    private var descriptionField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Description")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                TextField("What is this for?", text: $description)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.sentences)
                    .accessibilityLabel("Transaction description")

                if !description.isEmpty {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            description = ""
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Clear description")
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        hasAttemptedSave && !descriptionIsValid ? Color.financeDanger.opacity(0.8) : Color.clear,
                        lineWidth: 1.5
                    )
            )

            if hasAttemptedSave && !descriptionIsValid {
                Text("Description is required")
                    .font(.caption)
                    .foregroundStyle(Color.financeDanger)
                    .transition(.opacity)
            }
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .font(.caption)
                .foregroundStyle(.secondary)

            let columns = Array(repeating: GridItem(.flexible()), count: 4)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(categories) { cat in
                    categoryButton(cat)
                }
                Button {
                    showNewCategory = true
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(.systemGray6))
                            Image(systemName: "plus")
                                .font(.system(size: 18))
                                .foregroundStyle(.secondary)
                        }
                        .frame(height: 52)
                        Text("New")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Create new category")
            }
        }
       
        .sheet(isPresented: $showNewCategory) {
            NewCategorySheet { name, icon, color in
                let cat = Category(name: name, icon: icon, color: color)
                context.insert(cat)
                try? context.save()
                selectedCategory = cat  // auto-select newly created category
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func categoryButton(_ cat: Category) -> some View {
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
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(selectedCategory?.id == cat.id
                                ? Color.accessibleHex(cat.color, for: colorScheme)
                                : .clear, lineWidth: 1.5)
                )
                Text(cat.name)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cat.name)
        .accessibilityAddTraits(selectedCategory?.id == cat.id ? .isSelected : [])
    }

    private var walletSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Wallet")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(wallets) { wallet in
                        walletPill(wallet)
                    }
                    Button {
                        showNewWallet = true
                    } label: {
                        Label("New", systemImage: "plus")
                            .font(.subheadline)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color(.systemGray6))
                            .clipShape(Capsule())
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Add new wallet")
                }
                .padding(.horizontal, 2)
            }
        }
     
        .sheet(isPresented: $showNewWallet) {
            NewWalletSheet { name, icon, color in
                let wallet = Wallet(name: name, icon: icon, color: color)
                context.insert(wallet)
                try? context.save()
                selectedWallet = wallet
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func walletPill(_ wallet: Wallet) -> some View {
        Button {
            selectedWallet = wallet
        } label: {
            HStack(spacing: 6) {
                Image(systemName: wallet.icon)
                    .font(.system(size: 13))
                Text(wallet.name)
                    .font(.subheadline)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(selectedWallet?.id == wallet.id
                        ? Color(hex: wallet.color).opacity(0.15)
                        : Color(.systemGray6))
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(
                    selectedWallet?.id == wallet.id ? Color.accessibleHex(wallet.color, for: colorScheme) : .clear,
                    lineWidth: 1.5
                )
            )
            .foregroundStyle(selectedWallet?.id == wallet.id
                             ? Color.accessibleHex(wallet.color, for: colorScheme)
                             : .secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(wallet.name)
        .accessibilityAddTraits(selectedWallet?.id == wallet.id ? .isSelected : [])
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Date")
                .font(.caption)
                .foregroundStyle(.secondary)
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    showDatePicker.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundStyle(Color.financeAccent)
                        .accessibilityHidden(true)
                    Text(date.dayMonthYear)
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel("Transaction date: \(date.dayMonthYear)")
            .accessibilityHint("Tap to choose a date")
            .accessibilityValue(showDatePicker ? "Calendar open" : "Calendar closed")

            if showDatePicker {
                DatePicker(
                    "Choose date",
                    selection: $date,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .accentColor(Color.financeAccent)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var noteField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Note (optional)")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(alignment: .top) {
                TextField("Add a note...", text: $note, axis: .vertical)
                    .lineLimit(2...4)
                    .accessibilityLabel("Additional note")

                if !note.isEmpty {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            note = ""
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Clear note")
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

   
    private var saveButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                hasAttemptedSave = true
            }
            guard isValid else { return }
            save()
        } label: {
            Text(isEditMode ? "Save Changes" : "Add Transaction")
                .font(.body)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isValid ? Color.financeAccent : Color(.systemGray4))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .animation(.easeInOut(duration: 0.2), value: isValid)
        .accessibilityLabel(isEditMode ? "Save transaction changes" : "Add new transaction")
        .accessibilityHint(!isValid ? "Enter an amount and description first" : "")
    }

    // Two-tap delete (edit mode only)
    private var deleteButton: some View {
        Button {
            if deleteConfirmPending {
                deleteResetTask?.cancel()
                if case .edit(let tx) = mode {
                    context.delete(tx)
                    try? context.save()
                }
                dismiss()
            } else {
                deleteConfirmPending = true
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "Tap once more to delete this transaction"
                )
                deleteResetTask = Task {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    if !Task.isCancelled { deleteConfirmPending = false }
                }
            }
        } label: {
            Text(deleteConfirmPending ? "Tap Again to Delete" : "Delete Transaction")
                .font(.body)
                .fontWeight(.medium)
                .foregroundStyle(Color.financeDanger)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.financeDanger.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityLabel(deleteConfirmPending
            ? "Confirm transaction deletion, tap again to delete"
            : "Delete this transaction")
    }

    // MARK: - Save

    private func save() {
        guard let amount = rawAmount else { return }

        switch mode {
        case .add:
            let tx = Transaction(
                title:    description,
                type:     type,
                amount:   amount,
                category: selectedCategory,
                wallet:   selectedWallet,
                date:     date,
                note:     note.isEmpty ? nil : note
            )
            context.insert(tx)
            try? context.save()

        case .edit(let tx):
            tx.title    = description
            tx.type     = type
            tx.amount   = amount
            tx.category = selectedCategory
            tx.wallet   = selectedWallet
            tx.date     = date
            tx.note     = note.isEmpty ? nil : note
            try? context.save()
        }

        dismiss()
    }
}
