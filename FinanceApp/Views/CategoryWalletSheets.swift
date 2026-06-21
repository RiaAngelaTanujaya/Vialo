// NewCategorySheet.swift + NewWalletSheet.swift
// Sheet terpisah untuk membuat kategori dan wallet baru.
// Letakkan di Views/NewTransaction/ atau Components/

import SwiftUI

// MARK: - NewCategorySheet
struct NewCategorySheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (String, String, String) -> Void  // name, icon, color

    @State private var name  = ""
    @State private var icon  = Presets.categoryIcons.first ?? "star"
    @State private var color = Presets.swatchColors.first  ?? "#FF6B6B"

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Preview
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: color).opacity(0.15))
                                    .frame(width: 64, height: 64)
                                Image(systemName: icon)
                                    .font(.system(size: 28))
                                    .foregroundStyle(Color(hex: color))
                            }
                            Text(name.isEmpty ? "Nama kategori" : name)
                                .font(.subheadline)
                                .foregroundStyle(name.isEmpty ? .tertiary : .primary)
                        }
                        Spacer()
                    }
                    .padding(.top, 8)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Preview kategori: \(name.isEmpty ? "belum diisi" : name)")

                    // Nama
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Nama")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField("Contoh: Makan & Minum", text: $name)
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityLabel("Nama kategori")
                    }

                    // Pilih ikon
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ikon")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        CategoryIconGrid(icons: Presets.categoryIcons, selected: $icon)
                    }

                    // Pilih warna
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Warna")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ColorSwatchRow(colors: Presets.swatchColors, selected: $color)
                    }
                }
                .padding()
            }
            .navigationTitle("Kategori Baru")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        onSave(name, icon, color)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - NewWalletSheet
struct NewWalletSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (String, String, String) -> Void  // name, icon, color

    @State private var name  = ""
    @State private var icon  = Presets.walletIcons.first  ?? "banknote"
    @State private var color = Presets.swatchColors.first ?? "#4A90D9"

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Preview
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: color).opacity(0.15))
                                    .frame(width: 64, height: 64)
                                Image(systemName: icon)
                                    .font(.system(size: 28))
                                    .foregroundStyle(Color(hex: color))
                            }
                            Text(name.isEmpty ? "Nama dompet" : name)
                                .font(.subheadline)
                                .foregroundStyle(name.isEmpty ? .tertiary : .primary)
                        }
                        Spacer()
                    }
                    .padding(.top, 8)

                    // Nama
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Nama")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField("Contoh: BCA Tabungan", text: $name)
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityLabel("Nama dompet")
                    }

                    // Pilih ikon
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ikon")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        CategoryIconGrid(icons: Presets.walletIcons, selected: $icon)
                    }

                    // Pilih warna
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Warna")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ColorSwatchRow(colors: Presets.swatchColors, selected: $color)
                    }
                }
                .padding()
            }
            .navigationTitle("Dompet Baru")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        onSave(name, icon, color)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
