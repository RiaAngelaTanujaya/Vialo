// FinanceAppApp.swift

import SwiftUI
import SwiftData

@main
struct FinanceAppApp: App {

    let container: ModelContainer = {
        let schema = Schema([Transaction.self, Category.self, Wallet.self, RecurringRule.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .modelContainer(container)
        }
    }
}

// MARK: - AppRootView

struct AppRootView: View {
    @Environment(\.modelContext) private var context

    // Tracks whether we've already seeded this device, so seeding
    // only ever runs once — never re-triggers just because a user
    // deleted all their categories.
    @AppStorage("hasSeededDevData") private var hasSeededDevData = false

    @Query private var recurringRules: [RecurringRule]
    private let recurringViewModel = RecurringRuleViewModel()

    var body: some View {
        ContentView()
            .onAppear {
                #if DEBUG
                if !hasSeededDevData {
                    insertSeedData()
                    hasSeededDevData = true
                }
                #endif

                // Runs for every user, every launch — catches up any
                // recurring transactions that are due but haven't fired yet.
                recurringViewModel.generateAllMissingTransactions(
                    for: recurringRules,
                    in: context
                )

                // Re-sync every reminder so each one points at the
                // correct next occurrence after generation runs.
                NotificationManager.shared.syncAllReminders(
                    for: recurringRules,
                    viewModel: recurringViewModel
                )
            }
    }

    // MARK: - Seed data (DEBUG only — stripped entirely from Release builds)
    private func insertSeedData() {
        
        var cats: [Category] = []
        for c in SeedData.categories {
            let cat = Category(name: c.name, icon: c.icon, color: c.color)
            context.insert(cat)
            cats.append(cat)
        }

       
        var wallets: [Wallet] = []
        for w in SeedData.wallets {
            let wallet = Wallet(name: w.name, icon: w.icon, color: w.color)
            context.insert(wallet)
            wallets.append(wallet)
        }

        
        for seed in SeedData.transactions {
            guard seed.catIdx < cats.count,
                  seed.walletIdx < wallets.count else { continue }

            let tx = Transaction(
                title:    seed.title,
                type:     seed.type,
                amount:   seed.amount,
                category: cats[seed.catIdx],
                wallet:   wallets[seed.walletIdx],
                date:     SeedData.date(seed.dateStr),
                note:     seed.note
            )
            context.insert(tx)
        }
        
        try? context.save()
    }
}
