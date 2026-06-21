// Category.swift
// Model untuk kategori transaksi (misal: Makan, Transport, Gaji, dll)

import Foundation
import SwiftData

@Model
class Category {
    var id: UUID
    var name: String
    var icon: String      // Nama SF Symbol, contoh: "fork.knife"
    var color: String     // Hex string, contoh: "#FF6B6B"

    init(name: String, icon: String, color: String) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.color = color
    }
}
