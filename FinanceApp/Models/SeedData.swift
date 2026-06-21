// SeedData.swift
// Data awal (dummy) untuk mengisi app saat pertama kali dijalankan.
// Dipanggil sekali dari FinanceAppApp.swift jika database masih kosong.

import Foundation

struct SeedData {

    // MARK: - Wallets
    static let wallets: [(name: String, icon: String, color: String)] = [
        ("Checking",    "building.columns",  "#4A90D9"),
        ("Cash",        "banknote",           "#2ECC71"),
        ("Savings",     "piggybank",          "#9B59B6"),
        ("Credit Card", "creditcard",         "#E74C3C")
    ]

    // MARK: - Categories
    static let categories: [(name: String, icon: String, color: String)] = [
        ("Makan & Minum",  "fork.knife",          "#FF6B6B"),
        ("Transport",      "car.fill",             "#4ECDC4"),
        ("Belanja",        "cart.fill",            "#45B7D1"),
        ("Hiburan",        "gamecontroller.fill",  "#96CEB4"),
        ("Kesehatan",      "cross.fill",           "#FFEAA7"),
        ("Tagihan",        "doc.text.fill",        "#DDA0DD"),
        ("Gaji",           "briefcase.fill",       "#98D8C8"),
        ("Freelance",      "laptopcomputer",       "#F7DC6F"),
        ("Investasi",      "chart.line.uptrend.xyaxis", "#82E0AA"),
        ("Lainnya",        "ellipsis.circle.fill", "#AEB6BF")
    ]

    // MARK: - Transactions (26 total, April–Juni 2026)
    // Format: (title, type, amount, categoryIndex, walletIndex, dateString, note?)
    // categoryIndex dan walletIndex merujuk ke array di atas (0-based)
    typealias TxSeed = (title: String, type: TransactionType, amount: Int,
                        catIdx: Int, walletIdx: Int, dateStr: String, note: String?)

    static let transactions: [TxSeed] = [
        // --- April 2026 ---
        ("Gaji April",        .income,  8_500_000, 6, 0, "2026-04-01", nil),
        ("Makan Siang",       .expense,    45_000, 0, 1, "2026-04-03", "Warung Padang"),
        ("Commuter Line",     .expense,     5_000, 1, 1, "2026-04-05", nil),
        ("Belanja Bulanan",   .expense,   350_000, 2, 0, "2026-04-07", "Indomaret"),
        ("Netflix",           .expense,    54_000, 3, 3, "2026-04-10", nil),
        ("Freelance Design",  .income,   1_500_000, 7, 0, "2026-04-15", "Project logo klien"),
        ("Obat & Vitamin",    .expense,    85_000, 4, 1, "2026-04-18", "Apotek K24"),
        ("Listrik & Air",     .expense,   210_000, 5, 0, "2026-04-20", nil),
        ("Grab Food",         .expense,    62_000, 0, 3, "2026-04-22", nil),
        // --- Mei 2026 ---
        ("Gaji Mei",          .income,  8_500_000, 6, 0, "2026-05-01", nil),
        ("Bensin Motor",      .expense,    80_000, 1, 1, "2026-05-02", nil),
        ("Makan Siang",       .expense,    38_000, 0, 1, "2026-05-04", "Warteg"),
        ("Baju Lebaran",      .expense,   420_000, 2, 3, "2026-05-06", "H&M"),
        ("Investasi Reksa Dana", .expense, 500_000, 8, 0, "2026-05-08", "Bibit"),
        ("Freelance Artikel", .income,    750_000, 7, 0, "2026-05-12", nil),
        ("Spotify",           .expense,    39_000, 3, 3, "2026-05-15", nil),
        ("Klinik Umum",       .expense,   150_000, 4, 0, "2026-05-19", nil),
        ("Pulsa & Internet",  .expense,   130_000, 5, 0, "2026-05-22", "Telkomsel"),
        ("Bonus Proyek",      .income,  2_000_000, 7, 0, "2026-05-28", "Bonus milestone"),
        ("Kopi & Snack",      .expense,    55_000, 0, 1, "2026-05-30", nil),
        // --- Juni 2026 ---
        ("Gaji Juni",         .income,  8_500_000, 6, 0, "2026-06-01", nil),
        ("Grab Car",          .expense,    95_000, 1, 3, "2026-06-02", nil),
        ("Makan Siang",       .expense,    42_000, 0, 1, "2026-06-04", nil),
        ("Belanja Mingguan",  .expense,   185_000, 2, 0, "2026-06-07", "Superindo"),
        ("Bioskop",           .expense,    75_000, 3, 3, "2026-06-09", "CGV"),
        ("Lainnya",           .expense,    30_000, 9, 1, "2026-06-11", "Parkir & tol")
    ]

    // MARK: - Date parser helper
    static func date(_ str: String) -> Date {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "Asia/Jakarta")
        return f.date(from: str) ?? Date()
    }
}
