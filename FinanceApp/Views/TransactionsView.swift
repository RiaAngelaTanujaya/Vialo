// Vialo 2.0

import SwiftUI
import SwiftData

struct TransactionsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @Query(sort: \Transaction.date, order: .reverse)
    private var transactions: [Transaction]

    @State private var viewModel = TransactionsViewModel()
    @State private var showCalendar = false
    @State private var selectedTransaction: Transaction?
    @State private var showNewTransaction = false
    @State private var showRecurringList = false
    @State private var showBillSplit = false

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
                            title: isSearching ? "No results found" : "No transactions yet",
                            subtitle: isSearching
                                ? "Try another keyword"
                                : "Tap + to add a transaction"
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
                        .background(Color.financeAccent)
                        .clipShape(Circle())
                        .shadow(color: Color.financeAccent.opacity(0.35), radius: 12, x: 0, y: 6)
                }
                .padding(.trailing, 24)
                .padding(.bottom, 30)
                .accessibilityLabel("Add new transaction")
            }
            .onTapGesture { hideKeyboard() }
           
            .navigationDestination(isPresented: $showNewTransaction) {
                NewTransactionView(mode: .add, initialDate: viewModel.selectedDate)
            }
            .sheet(item: $selectedTransaction) { tx in
                NavigationStack {
                    NewTransactionView(mode: .edit(tx))
                }
            }
            .sheet(isPresented: $showRecurringList) {
                RecurringRulesListView()
            }
            .sheet(isPresented: $showBillSplit) {
                NavigationStack {
                    ReceiptScanView()
                }
            }
            .navigationTitle("Transactions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(showNewTransaction ? .hidden : .visible, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showBillSplit = true
                    } label: {
                        Image(systemName: "receipt")
                    }
                    .accessibilityLabel("Split a bill")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showRecurringList = true
                    } label: {
                        Image(systemName: "repeat")
                    }
                    .accessibilityLabel("Manage recurring transactions")
                }
            }
        }
    }

    // MARK: - Subviews

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            TextField("Search transactions...", text: $viewModel.searchQuery)
                .textFieldStyle(.plain)
                .accessibilityLabel("Search transactions")
                .accessibilityHint("Type to search all transactions")
            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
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
            .accessibilityLabel("Previous day")
            .buttonStyle(.plain)

            Button {
                showCalendar.toggle()
            } label: {
                Text(viewModel.selectedDate.isToday ? "Today" : viewModel.selectedDate.dayMonthYear)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Date \(viewModel.selectedDate.dayMonthYear)")
            .accessibilityHint("Tap to open calendar")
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
            .accessibilityLabel("Next day")
        }
        .padding(.vertical, 8)
    }

    private var calendarPicker: some View {
        VStack {
            DatePicker(
                "Choose date",
                selection: $viewModel.selectedDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .accentColor(Color.financeAccent)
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
                TransactionRow(transaction: tx)
                    .contentShape(Rectangle())
                    .onTapGesture { selectedTransaction = tx }
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            context.delete(tx)
                            try? context.save()
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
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
