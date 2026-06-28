// RecurringRulesListView.swift
// Lists all recurring rules. Lets the user create, edit, pause, and delete them.

import SwiftUI
import SwiftData

struct RecurringRulesListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme)  private var colorScheme
    @Environment(\.dismiss)      private var dismiss

    @Query(sort: \RecurringRule.title) private var rules: [RecurringRule]

    @State private var showAddForm = false
    @State private var selectedRule: RecurringRule?

    var body: some View {
        NavigationStack {
            Group {
                if rules.isEmpty {
                    EmptyStateView(
                        title: "No recurring transactions",
                        subtitle: "Tap + to add a subscription or bill"
                    )
                } else {
                    List {
                        ForEach(rules) { rule in
                            ruleRow(rule)
                                .contentShape(Rectangle())
                                .onTapGesture { selectedRule = rule }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        NotificationManager.shared.cancelReminder(for: rule)
                                        context.delete(rule)
                                        try? context.save()
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    //.listStyle(.plain)
                }
            }
            .navigationTitle("Recurring")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Close")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add recurring transaction")
                }
            }
            .sheet(isPresented: $showAddForm) {
                NavigationStack {
                    RecurringRuleFormView(mode: .add)
                }
            }
            .sheet(item: $selectedRule) { rule in
                NavigationStack {
                    RecurringRuleFormView(mode: .edit(rule))
                }
            }
        }
    }

    // MARK: - Row

    private func ruleRow(_ rule: RecurringRule) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: rule.category?.color ?? "#AEB6BF").opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: rule.category?.icon ?? "repeat")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.accessibleHex(rule.category?.color ?? "#AEB6BF", for: colorScheme))
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(rule.title).font(.body)
                    if rule.isPaused {
                        Text("Paused")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .foregroundStyle(.secondary)
                            .clipShape(Capsule())
                    }
                }
                Text(rule.frequency.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text((rule.type == .income ? "+" : "-") + rule.amount.rupiahFormatted)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(rule.type == .income ? Color.financeIncome : Color.primary)

                Toggle("", isOn: pauseBinding(for: rule))
                    .labelsHidden()
                    .scaleEffect(0.8)
                    .accessibilityLabel(rule.isPaused ? "Paused. Tap to resume" : "Active. Tap to pause")
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(rule.title), \(rule.frequency.displayName), \(rule.amount.rupiahFormatted), \(rule.isPaused ? "paused" : "active")")
    }

    // A toggle binding that flips isPaused directly on the model and saves.
    private func pauseBinding(for rule: RecurringRule) -> Binding<Bool> {
        Binding(
            get: { !rule.isPaused },
            set: { isActive in
                rule.isPaused = !isActive
                try? context.save()

                let viewModel = RecurringRuleViewModel()
                let cursor = rule.lastGeneratedDate ?? rule.anchorDate
                let anchorDay = Calendar.current.component(.day, from: rule.anchorDate)
                let next = viewModel.nextDueDate(after: cursor, frequency: rule.frequency, anchorDay: anchorDay)
                NotificationManager.shared.syncReminder(for: rule, nextDueDate: next)
            }
        )
    }
}

#Preview {
    RecurringRulesListView()
        .modelContainer(for: [Transaction.self, Category.self, Wallet.self, RecurringRule.self],
                        inMemory: true)
}
