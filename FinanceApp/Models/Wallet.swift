// Wallet.swift
// Model untuk dompet / akun (misal: Cash, BCA, OVO, dll)

import Foundation
import SwiftData

@Model
class Wallet {
    var id: UUID
    var name: String
    var icon: String      // Nama SF Symbol, contoh: "creditcard"
    var color: String     // Hex string, contoh: "#4A90D9"

    init(name: String, icon: String, color: String) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.color = color
    }
}
