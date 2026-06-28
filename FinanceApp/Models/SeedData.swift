

import Foundation

struct SeedData {

    // MARK: - Wallets
    static let wallets: [(name: String, icon: String, color: String)] = [
        ("Wallet",    "wallet.bifold.fill",  "#2563EB"),
        ("Cash",        "banknote",           "#16A34A"),
        ("Savings",     "",          "#7C3AED"),
        ("Card", "creditcard",         "#E11D48")
    ]

    // MARK: - Categories
    static let categories: [(name: String, icon: String, color: String)] = [
        ("Food & Drinks",  "fork.knife",          "#E11D48"),
        ("Transport",      "car.fill",             "#0891B2"),
        ("Shopping",       "cart.fill",            "#F97316"),
        ("Entertainment",  "gamecontroller.fill",  "#7C3AED"),
        ("Health",         "cross.fill",           "#16A34A"),
        ("Bills",          "doc.text.fill",        "#84CC16"),
        ("Salary",         "briefcase.fill",       "#2563EB"),
        ("Freelance",      "laptopcomputer",       "#C026D3"),
        ("Investment",     "chart.line.uptrend.xyaxis", "#EC4899"),
        ("Other",          "ellipsis.circle.fill", "#9CA3AF")
    ]

    // MARK: - Transactions (26 total, April-June 2026)
    typealias TxSeed = (title: String, type: TransactionType, amount: Int,
                        catIdx: Int, walletIdx: Int, dateStr: String, note: String?)

    static let transactions: [TxSeed] = [
        // --- April 2026 ---
        ("April Salary",      .income,  8_500_000, 6, 0, "2026-04-01", nil),
        ("Lunch",             .expense,    45_000, 0, 1, "2026-04-03", "Padang restaurant"),
        ("Commuter Line",     .expense,     5_000, 1, 1, "2026-04-05", nil),
        ("Monthly Groceries", .expense,   350_000, 2, 0, "2026-04-07", "Indomaret"),
        ("Netflix",           .expense,    54_000, 3, 3, "2026-04-10", nil),
        ("Freelance Design",  .income,   1_500_000, 7, 0, "2026-04-15", "Client logo project"),
        ("Medicine & Vitamins", .expense,  85_000, 4, 1, "2026-04-18", "K24 Pharmacy"),
        ("Electricity & Water", .expense, 210_000, 5, 0, "2026-04-20", nil),
        ("Grab Food",         .expense,    62_000, 0, 3, "2026-04-22", nil),
        // --- May 2026 ---
        ("May Salary",        .income,  8_500_000, 6, 0, "2026-05-01", nil),
        ("Motorcycle Fuel",   .expense,    80_000, 1, 1, "2026-05-02", nil),
        ("Lunch",             .expense,    38_000, 0, 1, "2026-05-04", "Warteg"),
        ("Holiday Clothes",   .expense,   420_000, 2, 3, "2026-05-06", "H&M"),
        ("Mutual Fund Investment", .expense, 500_000, 8, 0, "2026-05-08", "Bibit"),
        ("Freelance Article", .income,    750_000, 7, 0, "2026-05-12", nil),
        ("Spotify",           .expense,    39_000, 3, 3, "2026-05-15", nil),
        ("General Clinic",    .expense,   150_000, 4, 0, "2026-05-19", nil),
        ("Mobile Credit & Internet", .expense, 130_000, 5, 0, "2026-05-22", "Telkomsel"),
        ("Project Bonus",     .income,  2_000_000, 7, 0, "2026-05-28", "Milestone bonus"),
        ("Coffee & Snacks",   .expense,    55_000, 0, 1, "2026-05-30", nil),
        // --- June 2026 ---
        ("June Salary",       .income,  8_500_000, 6, 0, "2026-06-01", nil),
        ("Grab Car",          .expense,    95_000, 1, 3, "2026-06-02", nil),
        ("Lunch",             .expense,    42_000, 0, 1, "2026-06-04", nil),
        ("Weekly Groceries",  .expense,   185_000, 2, 0, "2026-06-07", "Superindo"),
        ("Cinema",            .expense,    75_000, 3, 3, "2026-06-09", "CGV"),
        ("Other",             .expense,    30_000, 9, 1, "2026-06-11", "Parking & tolls")
    ]

    // MARK: - Date parser helper
    static func date(_ str: String) -> Date {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "Asia/Jakarta")
        return f.date(from: str) ?? Date()
    }
}
