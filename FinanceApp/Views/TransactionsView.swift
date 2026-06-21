// TransactionsView.swift
// Screen 1: Day navigator + list transaksi + search
// Refactored: @Query replaces TransactionStore fetch logic
//             ViewModel handles display logic and calculations
//             modelContext handles writes directly

import SwiftUI
import SwiftData

struct TransactionsView: View {
    @Environment(\.modelContext) private var context

    // ✅ @Query replaces txStore.fetchAll() — reactive, automatic
    @Query(sort: \Transaction.date, order: .reverse)
    private var transactions: [Transaction]

    @State private var viewModel = TransactionsViewModel()
    @State private var showCalendar = false
    @State private var selectedTransaction: Transaction?
    @State private var showNewTransaction = false

    private var isSearching: Bool { viewModel.isSearching }

    private var displayedTransactions: [Transaction] {
        viewModel.displayedTransactions(from: transactions)
    }

    private var groupedByDate: [(date: Date, transactions: [Transaction])] {
        viewModel.groupedByDate(from: transactions)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    searchBar

                    if !isSearching {
                        dayNavigator
                        summaryBar
                    }

                    if displayedTransactions.isEmpty {
                        Spacer()
                        EmptyStateView(
                            title: isSearching ? "Tidak ditemukan" : "Belum ada transaksi",
                            subtitle: isSearching
                                ? "Coba kata kunci lain"
                                : "Ketuk + untuk menambahkan transaksi"
                        )
                        Spacer()
                    } else if isSearching {
                        searchResultsList
                    } else {
                        dayTransactionsList
                    }
                }

                Button {
                    showNewTransaction = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.purple)
                        .clipShape(Circle())
                        .shadow(color: .purple.opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .padding(.trailing, 24)
                .padding(.bottom, 30)
                .accessibilityLabel("Tambah transaksi baru")
            }
            // ✅ No more .environment(store) passing — NewTransactionView
            // reads modelContext directly from the environment
            .sheet(isPresented: $showNewTransaction) {
                NewTransactionView(mode: .add)
            }
            .sheet(item: $selectedTransaction) { tx in
                NewTransactionView(mode: .edit(tx))
            }
            .navigationTitle("Transactions")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Subviews

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            TextField("Cari transaksi...", text: $viewModel.searchQuery)
                .textFieldStyle(.plain)
                .accessibilityLabel("Cari transaksi")
                .accessibilityHint("Ketik untuk mencari di semua transaksi")
            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Hapus pencarian")
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var dayNavigator: some View {
        HStack(spacing: 16) {
            Button {
                viewModel.selectedDate = Calendar.current.date(
                    byAdding: .day, value: -1, to: viewModel.selectedDate)!
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
            }
            .accessibilityLabel("Hari sebelumnya")
            .buttonStyle(.plain)

            Button {
                showCalendar.toggle()
            } label: {
                Text(viewModel.selectedDate.isToday ? "Hari Ini" : viewModel.selectedDate.dayMonthYear)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Tanggal \(viewModel.selectedDate.dayMonthYear)")
            .accessibilityHint("Ketuk untuk membuka kalender")
            .accessibilityAddTraits(.isButton)
            .popover(isPresented: $showCalendar) {
                calendarPicker
                    .presentationCompactAdaptation(.popover)
            }

            Button {
                let tomorrow = Calendar.current.date(
                    byAdding: .day, value: 1, to: viewModel.selectedDate)!
                if tomorrow <= Date() {
                    viewModel.selectedDate = tomorrow
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(
                        Calendar.current.isDateInToday(viewModel.selectedDate) ? .tertiary : .primary
                    )
            }
            .buttonStyle(.plain)
            .disabled(Calendar.current.isDateInToday(viewModel.selectedDate))
            .accessibilityLabel("Hari berikutnya")
        }
        .padding(.vertical, 8)
    }

    private var calendarPicker: some View {
        VStack {
            DatePicker(
                "Pilih tanggal",
                selection: $viewModel.selectedDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .accentColor(.purple)
            .onChange(of: viewModel.selectedDate) { showCalendar = false }
            .padding()
        }
        .frame(minWidth: 300)
    }

    private var summaryBar: some View {
        VStack(spacing: 0) {
            SummaryRow(
                income:  viewModel.totalIncome(from: transactions, for: viewModel.selectedDate),
                expense: viewModel.totalExpense(from: transactions, for: viewModel.selectedDate),
                balance: viewModel.balance(from: transactions, for: viewModel.selectedDate)
            )
            .padding(.horizontal)
            Divider()
        }
    }

    private var dayTransactionsList: some View {
        List {
            ForEach(displayedTransactions) { tx in
                // ✅ TransactionRow now reads tx.category and tx.wallet directly
                // No more catStore.find(id:) or walletStore.find(id:)
                TransactionRow(transaction: tx)
                    .contentShape(Rectangle())
                    .onTapGesture { selectedTransaction = tx }
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
    }

    private var searchResultsList: some View {
        List {
            ForEach(groupedByDate, id: \.date) { group in
                Section(header: Text(group.date.dayMonthYear)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ) {
                    ForEach(group.transactions) { tx in
                        TransactionRow(transaction: tx)
                            .contentShape(Rectangle())
                            .onTapGesture { selectedTransaction = tx }
                            .listRowSeparator(.hidden)
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

#Preview {
    TransactionsView()
        .modelContainer(for: [Transaction.self, Category.self, Wallet.self],
                        inMemory: true)
}
