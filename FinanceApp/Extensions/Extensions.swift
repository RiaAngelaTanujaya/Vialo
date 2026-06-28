

import SwiftUI

// MARK: - Int → Format Rupiah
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
extension Color {
    static let financeAccent = Color(
        UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.76, green: 0.63, blue: 1.00, alpha: 1.00)
                : UIColor(red: 0.43, green: 0.16, blue: 0.85, alpha: 1.00)
        }
    )

    static let financeIncome = Color(
        UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.53, green: 0.94, blue: 0.67, alpha: 1.00)
                : UIColor(red: 0.09, green: 0.40, blue: 0.20, alpha: 1.00)
        }
    )

    static let financePositive = Color(
        UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.58, green: 0.77, blue: 0.99, alpha: 1.00)
                : UIColor(red: 0.12, green: 0.31, blue: 0.85, alpha: 1.00)
        }
    )

    static let financeDanger = Color(
        UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.99, green: 0.65, blue: 0.65, alpha: 1.00)
                : UIColor(red: 0.71, green: 0.14, blue: 0.09, alpha: 1.00)
        }
    )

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

    static func accessibleHex(_ hex: String, for colorScheme: ColorScheme) -> Color {
        guard let rgb = RGBComponents(hex: hex) else {
            return Color(hex: hex)
        }

        guard colorScheme == .light else {
            return Color(red: rgb.red, green: rgb.green, blue: rgb.blue)
        }

        var factor = 1.0
        while factor >= 0.2 {
            let candidate = RGBComponents(
                red: rgb.red * factor,
                green: rgb.green * factor,
                blue: rgb.blue * factor
            )

            if candidate.contrastRatio(against: .white) >= 4.5 {
                return Color(red: candidate.red, green: candidate.green, blue: candidate.blue)
            }

            factor -= 0.05
        }

        return Color(red: rgb.red * 0.2, green: rgb.green * 0.2, blue: rgb.blue * 0.2)
    }
}

private struct RGBComponents {
    let red: Double
    let green: Double
    let blue: Double

    static let white = RGBComponents(red: 1, green: 1, blue: 1)

    init(red: Double, green: Double, blue: Double) {
        self.red = min(max(red, 0), 1)
        self.green = min(max(green, 0), 1)
        self.blue = min(max(blue, 0), 1)
    }

    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        guard hex.count == 6 else { return nil }

        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        red = Double((int >> 16) & 0xFF) / 255
        green = Double((int >> 8) & 0xFF) / 255
        blue = Double(int & 0xFF) / 255
    }

    private var relativeLuminance: Double {
        let channels = [red, green, blue].map { value in
            value <= 0.03928
                ? value / 12.92
                : pow((value + 0.055) / 1.055, 2.4)
        }

        return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
    }

    func contrastRatio(against other: RGBComponents) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}

// MARK: - Date helpers
extension Date {
    var dayMonthYear: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: self)
    }

   
    var monthYear: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMMM yyyy"
        return f.string(from: self)
    }

   
    var shortDayMonth: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "d MMM"
        return f.string(from: self)
    }

  
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    
    var startOfMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: self))!
    }

    
    var endOfMonth: Date {
        Calendar.current.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth)!
    }

   
    var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: self)?.count ?? 30
    }
}
