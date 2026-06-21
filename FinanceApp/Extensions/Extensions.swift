// Extensions.swift
// Helper kecil yang dipakai di banyak tempat.
// Letakkan di folder Extensions/

import SwiftUI

// MARK: - Int → Format Rupiah
// Contoh: 85000.rupiahFormatted → "Rp 85.000"
extension Int {
    var rupiahFormatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        formatter.locale = Locale(identifier: "id_ID")
        let formatted = formatter.string(from: NSNumber(value: self)) ?? "\(self)"
        return "Rp \(formatted)"
    }
}

// MARK: - String (hex) → SwiftUI Color
// Contoh: Color(hex: "#FF6B6B")
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8)  & 0xFF) / 255
            b = Double(int         & 0xFF) / 255
        default:
            r = 1; g = 1; b = 1
        }
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Date helpers
extension Date {
    /// "11 Juni 2026"
    var dayMonthYear: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: self)
    }

    /// "Juni 2026"
    var monthYear: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "MMMM yyyy"
        return f.string(from: self)
    }

    /// "11 Jun"
    var shortDayMonth: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "d MMM"
        return f.string(from: self)
    }

    /// Apakah hari ini?
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    /// Tanggal pertama bulan ini
    var startOfMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: self))!
    }

    /// Tanggal terakhir bulan ini
    var endOfMonth: Date {
        Calendar.current.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth)!
    }

    /// Jumlah hari dalam bulan ini (untuk rata-rata harian)
    var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: self)?.count ?? 30
    }
}
