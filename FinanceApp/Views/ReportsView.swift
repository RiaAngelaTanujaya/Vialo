import SwiftUI
import SwiftData
import Charts

struct ReportsView: View {
    @Query(sort: \Transaction.date, order: .reverse)
    private var transactions: [Transaction]

    @State private var selectedSegment = 0
    @State private var currentDate     = Date()
    @State private var showExport      = false

    private var currentMonth: Int { Calendar.current.component(.month, from: currentDate) }
    private var currentYear:  Int { Calendar.current.component(.year,  from: currentDate) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("View", selection: $selectedSegment) {
                    Text("Real-Time").tag(0)
                    Text("Monthly").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()
                .accessibilityLabel("Choose report view")

                if selectedSegment == 0 {
                    RealtimeTab(
                        transactions: transactions,
                        currentDate: $currentDate,
                        month: currentMonth,
                        year: currentYear
                    )
                } else {
                    MonthlyTab(transactions: transactions)
                }
            }
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showExport = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Export transactions")
                }
            }
            .sheet(isPresented: $showExport) {
                ExportView()
            }
        }
    }
}

// MARK: - Realtime Tab
struct RealtimeTab: View {
    @Environment(\.colorScheme) private var colorScheme

    let transactions: [Transaction]
    @Binding var currentDate: Date
    let month: Int
    let year: Int

    private let viewModel = ReportsViewModel()

    private var expenseData: [(category: Category?, total: Int)] {
        Array(viewModel.expenseByCategory(from: transactions, month: month, year: year).prefix(7))
    }

    private var totalExpense: Int { viewModel.monthlyExpense(from: transactions, month: month, year: year) }
    private var totalIncome:  Int { viewModel.monthlyIncome(from: transactions, month: month, year: year) }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                monthNavigator

                HStack(spacing: 12) {
                    summaryCard(label: "Total Expenses", amount: totalExpense, color: .primary)
                    summaryCard(label: "Total Income",   amount: totalIncome,  color: .financeIncome)
                }
                .padding(.horizontal)

                if expenseData.isEmpty {
                    EmptyStateView(
                        title: "No expenses yet",
                        subtitle: "Add transactions to see your report"
                    )
                } else {
                    donutChart
                    categoryLegend
                }
            }
            .padding(.bottom, 100)
        }
    }

    private var monthNavigator: some View {
        HStack(spacing: 20) {
            Button {
                currentDate = Calendar.current.date(byAdding: .month, value: -1, to: currentDate)!
            } label: {
                Image(systemName: "chevron.left").fontWeight(.semibold)
            }
            .accessibilityLabel("Previous month")

            Text(currentDate.monthYear)
                .font(.headline)
                .accessibilityLabel("Month \(currentDate.monthYear)")

            Button {
                let next = Calendar.current.date(byAdding: .month, value: 1, to: currentDate)!
                if next <= Date() { currentDate = next }
            } label: {
                Image(systemName: "chevron.right")
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        Calendar.current.isDate(currentDate, equalTo: Date(), toGranularity: .month)
                        ? .tertiary : .primary
                    )
            }
            .disabled(Calendar.current.isDate(currentDate, equalTo: Date(), toGranularity: .month))
            .accessibilityLabel("Next month")
        }
        .padding(.horizontal)
    }

    private func summaryCard(label: String, amount: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(amount.rupiahFormatted)
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundStyle(color)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(amount.rupiahFormatted)")
    }

    private var donutChart: some View {
        Chart(expenseData, id: \.category?.id) { item in
            SectorMark(
                angle: .value("Amount", item.total),
                innerRadius: .ratio(0.6),
                angularInset: 2
            )
            // ✅ Direct relationship access — no catStore.find(id:) needed
            .foregroundStyle(Color.accessibleHex(item.category?.color ?? "#AEB6BF", for: colorScheme))
            .accessibilityLabel(
                "\(item.category?.name ?? "Other"): \(item.total.rupiahFormatted)"
            )
        }
        .frame(height: 220)
        .padding(.horizontal, 40)
        .accessibilityLabel(chartAccessibilityDescription)
    }

    private var chartAccessibilityDescription: String {
        let items = expenseData.map { item -> String in
            let name = item.category?.name ?? "Other"
            let pct  = totalExpense > 0 ? (item.total * 100 / totalExpense) : 0
            return "\(name) \(pct)%"
        }
        return "Expense chart for \(currentDate.monthYear): \(items.joined(separator: ", "))"
    }

    private var categoryLegend: some View {
        VStack(spacing: 0) {
            ForEach(expenseData, id: \.category?.id) { item in
                let pct = totalExpense > 0
                    ? Double(item.total) / Double(totalExpense) * 100
                    : 0.0

                HStack(spacing: 12) {
                    Text(String(format: "%.0f%%", pct))
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(hex: item.category?.color ?? "#AEB6BF").opacity(0.15))
                        .foregroundStyle(Color.accessibleHex(item.category?.color ?? "#AEB6BF", for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .frame(width: 44, alignment: .center)

                    Image(systemName: item.category?.icon ?? "questionmark")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.accessibleHex(item.category?.color ?? "#AEB6BF", for: colorScheme))
                        .frame(width: 20)
                        .accessibilityHidden(true)

                    Text(item.category?.name ?? "Other")
                        .font(.subheadline)

                    Spacer()

                    Text(item.total.rupiahFormatted)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "\(item.category?.name ?? "Other"), \(String(format: "%.0f", pct)) percent, \(item.total.rupiahFormatted)"
                )

                Divider().padding(.horizontal)
            }
        }
    }
}

// MARK: - Monthly Tab
struct MonthlyTab: View {
    let transactions: [Transaction]

    // The earliest month the user has any transaction in. Months before
    // this never "existed" for the user — they hadn't started yet —
    // so they shouldn't appear as fake Rp 0 rows.
    private var earliestTransactionMonthStart: Date? {
        transactions.map { $0.date.startOfMonth }.min()
    }

    private var months: [(month: Int, year: Int, date: Date)] {
        guard let earliest = earliestTransactionMonthStart else { return [] }

        return (0..<6).compactMap { offset in
            guard let d = Calendar.current.date(byAdding: .month, value: -offset, to: Date())
            else { return nil }

            // Skip months that fall before the user's first ever transaction.
            guard d.startOfMonth >= earliest else { return nil }

            return (
                month: Calendar.current.component(.month, from: d),
                year:  Calendar.current.component(.year,  from: d),
                date:  d
            )
        }
    }

    var body: some View {
        if months.isEmpty {
            EmptyStateView(
                title: "No data yet",
                subtitle: "Add transactions to see monthly history"
            )
        } else {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(months, id: \.date) { item in
                        MonthlyRow(
                            transactions: transactions,
                            month: item.month,
                            year:  item.year,
                            date:  item.date
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
    }
}

// MARK: - MonthlyRow z
struct MonthlyRow: View {
    @Environment(\.colorScheme) private var colorScheme

    let transactions: [Transaction]
    let month: Int
    let year: Int
    let date: Date

    @State private var isExpanded = false

    private let viewModel = ReportsViewModel()

    private var expense: Int { viewModel.monthlyExpense(from: transactions, month: month, year: year) }
    private var income:  Int { viewModel.monthlyIncome(from: transactions, month: month, year: year) }
    private var balance: Int { viewModel.monthlyBalance(from: transactions, month: month, year: year) }

    private var expCats: [(category: Category?, total: Int)] {
        viewModel.expenseByCategory(from: transactions, month: month, year: year)
    }
    private var incCats: [(category: Category?, total: Int)] {
        viewModel.incomeByCategory(from: transactions, month: month, year: year)
    }

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(duration: 0.3)) { isExpanded.toggle() }
            } label: {
                HStack {
                    Text(date.monthYear).font(.headline)
                    Spacer()
                    Text(balance.rupiahFormatted)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(balance >= 0 ? Color.financeIncome : Color.financeDanger)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 4)
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(date.monthYear), balance \(balance.rupiahFormatted)")
            .accessibilityHint(isExpanded ? "Tap to collapse" : "Tap to view details")
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                VStack(spacing: 16) {
                    Text(verbatim: "\(date.startOfMonth.shortDayMonth) – \(date.endOfMonth.shortDayMonth) \(year)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        let days = date.daysInMonth
                        statCard(label: "Expenses", value: expense.rupiahFormatted,
                                 sub: "avg/day \((expense / max(days, 1)).rupiahFormatted)")
                        statCard(label: "Income",   value: income.rupiahFormatted,
                                 sub: "avg/day \((income  / max(days, 1)).rupiahFormatted)")
                    }
                    .padding(.horizontal)

                    if !expCats.isEmpty {
                        categoryBreakdown(title: "Expenses by Category", items: expCats, total: expense)
                    }
                    if !incCats.isEmpty {
                        categoryBreakdown(title: "Income by Category", items: incCats, total: income)
                    }
                    if expCats.isEmpty && incCats.isEmpty {
                        Text("No transactions in this month")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                    }
                }
                .padding(.bottom, 12)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 2)
                .transition(.opacity)
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
    }

    private func statCard(label: String, value: String, sub: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.callout).fontWeight(.semibold).minimumScaleFactor(0.7).lineLimit(1)
            Text(sub).font(.caption2).foregroundStyle(.tertiary)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value), \(sub)")
    }

    private func categoryBreakdown(
        title: String,
        items: [(category: Category?, total: Int)],
        total: Int
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            ForEach(items, id: \.category?.id) { item in
                let pct = total > 0 ? CGFloat(item.total) / CGFloat(total) : 0

                HStack(spacing: 10) {
                    Image(systemName: item.category?.icon ?? "questionmark")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.accessibleHex(item.category?.color ?? "#AEB6BF", for: colorScheme))
                        .frame(width: 20)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(item.category?.name ?? "Other").font(.caption)
                            Spacer()
                            Text(item.total.rupiahFormatted).font(.caption).fontWeight(.medium)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color(.systemGray5))
                                    .frame(height: 4)
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.financeAccent)
                                    .frame(width: geo.size.width * pct, height: 4)
                            }
                        }
                        .frame(height: 4)
                    }
                }
                .padding(.horizontal)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "\(item.category?.name ?? "Other"), \(item.total.rupiahFormatted), \(Int(pct * 100)) percent"
                )
            }
        }
    }
}

#Preview {
    ReportsView()
        .modelContainer(for: [Transaction.self, Category.self, Wallet.self],
                        inMemory: true)
}
