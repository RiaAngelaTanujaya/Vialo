// NewTransactionView.swift
// Screen 3: Form tambah / edit transaksi
// Refactored: Stores removed — modelContext handles writes directly
//             @Query fetches categories and wallets
//             tx.category and tx.wallet used directly (no UUID matching)

import SwiftUI
import SwiftData

enum TransactionFormMode {
    case add
    case edit(Transaction)
}

struct NewTransactionView: View {
    @Environment(\.dismiss)       private var dismiss
    @Environment(\.modelContext)  private var context

    // ✅ @Query replaces catStore.categories and walletStore.wallets
    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \Wallet.name)   private var wallets: [Wallet]

    let mode: TransactionFormMode

    // MARK: - Form state
    @State private var type: TransactionType     = .expense
    @State private var amountText: String        = ""
    @State private var description: String       = ""
    @State private var selectedCategory: Category?
    @State private var selectedWallet: Wallet?
    @State private var date: Date                = Date()
    @State private var note: String              = ""

    // UI state
    @State private var showDatePicker            = false
    @State private var showNewCategory           = false
    @State private var showNewWallet             = false
    @State private var deleteConfirmPending      = false
    @State private var deleteResetTask: Task<Void, Never>?

    private var isValid: Bool {
        !amountText.isEmpty &&
        Int(amountText) != nil &&
        !description.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var isEditMode: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    typeToggle
                    amountField
                    descriptionField
                    categorySection
                    walletSection
                    dateSection
                    noteField

                    if isEditMode {
                        deleteButton
                    }

                    Spacer(minLength: 24)
                }
                .padding()
            }
            .navigationTitle(isEditMode ? "Edit Transaksi" : "Transaksi Baru")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .accessibilityLabel("Batal, tutup form")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditMode ? "Simpan" : "Tambah") { save() }
                        .fontWeight(.semibold)
                        .disabled(!isValid)
                        .accessibilityLabel(isEditMode
                            ? "Simpan perubahan transaksi"
                            : "Tambah transaksi baru")
                        .accessibilityHint(isValid ? "" : "Isi jumlah dan deskripsi terlebih dahulu")
                }
            }
        }
        .onAppear { prefillIfEditing() }
    }

    // MARK: - Form sections

    private var typeToggle: some View {
        Picker("Tipe", selection: $type) {
            Text("Pengeluaran").tag(TransactionType.expense)
            Text("Pemasukan").tag(TransactionType.income)
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Tipe transaksi")
    }

    private var amountField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Jumlah")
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
                    .foregroundStyle(type == .income ? .green : .primary)
                    .keyboardType(.numberPad)
                    .accessibilityLabel("Jumlah dalam Rupiah")
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var descriptionField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Deskripsi")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("Untuk apa ini?", text: $description)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Deskripsi transaksi")
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Kategori")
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
                        Text("Baru")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Buat kategori baru")
            }
        }
        .sheet(isPresented: $showNewCategory) {
            // ✅ Write directly via modelContext — no CategoryStore needed
            NewCategorySheet { name, icon, color in
                let cat = Category(name: name, icon: icon, color: color)
                context.insert(cat)
                try? context.save()
            }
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
                        .foregroundStyle(Color(hex: cat.color))
                }
                .frame(height: 52)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(selectedCategory?.id == cat.id
                                ? Color(hex: cat.color)
                                : .clear, lineWidth: 1.5)
                )
                Text(cat.name)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cat.name)
        .accessibilityAddTraits(selectedCategory?.id == cat.id ? .isSelected : [])
    }

    private var walletSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dompet")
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
                        Label("Baru", systemImage: "plus")
                            .font(.subheadline)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color(.systemGray6))
                            .clipShape(Capsule())
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Tambah dompet baru")
                }
                .padding(.horizontal, 2)
            }
        }
        .sheet(isPresented: $showNewWallet) {
            // ✅ Write directly via modelContext — no WalletStore needed
            NewWalletSheet { name, icon, color in
                let wallet = Wallet(name: name, icon: icon, color: color)
                context.insert(wallet)
                try? context.save()
            }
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
                    selectedWallet?.id == wallet.id ? Color(hex: wallet.color) : .clear,
                    lineWidth: 1.5
                )
            )
            .foregroundStyle(selectedWallet?.id == wallet.id
                             ? Color(hex: wallet.color)
                             : .secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(wallet.name)
        .accessibilityAddTraits(selectedWallet?.id == wallet.id ? .isSelected : [])
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Tanggal")
                .font(.caption)
                .foregroundStyle(.secondary)
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    showDatePicker.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundStyle(.purple)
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
            .accessibilityLabel("Tanggal transaksi: \(date.dayMonthYear)")
            .accessibilityHint("Ketuk untuk memilih tanggal")
            .accessibilityValue(showDatePicker ? "Kalender terbuka" : "Kalender tertutup")

            if showDatePicker {
                DatePicker(
                    "Pilih tanggal",
                    selection: $date,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .accentColor(.purple)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var noteField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Catatan (opsional)")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("Tambahkan catatan...", text: $note, axis: .vertical)
                .lineLimit(2...4)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Catatan tambahan")
        }
    }

    private var deleteButton: some View {
        Button {
            if deleteConfirmPending {
                deleteResetTask?.cancel()
                if case .edit(let tx) = mode {
                    // ✅ Delete directly via modelContext — no txStore.delete() needed
                    context.delete(tx)
                    try? context.save()
                }
                dismiss()
            } else {
                deleteConfirmPending = true
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "Ketuk sekali lagi untuk menghapus transaksi"
                )
                deleteResetTask = Task {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    if !Task.isCancelled {
                        deleteConfirmPending = false
                    }
                }
            }
        } label: {
            Text(deleteConfirmPending ? "Ketuk Lagi untuk Hapus" : "Hapus Transaksi")
                .font(.body)
                .fontWeight(.medium)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityLabel(deleteConfirmPending
            ? "Konfirmasi hapus transaksi, ketuk lagi untuk menghapus"
            : "Hapus transaksi ini")
    }

    // MARK: - Actions

    private func prefillIfEditing() {
        if case .edit(let tx) = mode {
            type             = tx.type
            amountText       = "\(tx.amount)"
            description      = tx.title
            // ✅ Direct relationship access — no UUID matching needed
            selectedCategory = tx.category
            selectedWallet   = tx.wallet
            date             = tx.date
            note             = tx.note ?? ""
        }
    }

    private func save() {
        guard let amount = Int(amountText) else { return }

        switch mode {
        case .add:
            // ✅ Pass real objects, not UUIDs
            let tx = Transaction(
                title:    description,
                type:     type,
                amount:   amount,
                category: selectedCategory ?? categories.first,
                wallet:   selectedWallet   ?? wallets.first,
                date:     date,
                note:     note.isEmpty ? nil : note
            )
            context.insert(tx)
            try? context.save()

        case .edit(let tx):
            tx.title    = description
            tx.type     = type
            tx.amount   = amount
            tx.category = selectedCategory ?? categories.first
            tx.wallet   = selectedWallet   ?? wallets.first
            tx.date     = date
            tx.note     = note.isEmpty ? nil : note
            try? context.save()
        }

        dismiss()
    }
}
