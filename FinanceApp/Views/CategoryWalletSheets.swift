
import SwiftUI

// MARK: - NewCategorySheet
struct NewCategorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    let onSave: (String, String, String) -> Void

    @State private var name  = ""
    @State private var icon  = Presets.categoryIcons.first ?? "star"
    @State private var color = Presets.swatchColors.first  ?? "#FF6B6B"

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        preview(label: name.isEmpty ? "Category name" : name)
                        nameField(placeholder: "Example: Food & Drinks", label: "Category name")
                        iconSection(width: geo.size.width)
                        colorSection(width: geo.size.width)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(width: geo.size.width)
                }
            }
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(name, icon, color); dismiss() }
                        .fontWeight(.semibold)
                        .disabled(!isValid)
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Sections

    private func iconSection(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Icon").font(.caption).foregroundStyle(.secondary)
            iconGrid(icons: Presets.categoryIcons, width: width)
        }
    }

    private func colorSection(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Color").font(.caption).foregroundStyle(.secondary)
            colorGrid(width: width)
        }
    }


    private func iconGrid(icons: [String], width: CGFloat) -> some View {
        let padding: CGFloat = 32  // 16 each side
        let spacing: CGFloat = 8
        let cols: CGFloat = 4
        let cellSize = (width - padding - spacing * (cols - 1)) / cols

        return LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: Int(cols)),
            spacing: spacing
        ) {
            ForEach(icons, id: \.self) { i in
                Button { icon = i } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(icon == i ? Color.financeAccent.opacity(0.15) : Color(.systemGray6))
                        Image(systemName: i)
                            .font(.system(size: 20))
                            .foregroundStyle(icon == i ? Color.financeAccent : Color.secondary)
                    }
                    .frame(width: cellSize, height: cellSize)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(i)
                .accessibilityAddTraits(icon == i ? .isSelected : [])
            }
        }
    }

    private func colorGrid(width: CGFloat) -> some View {
        let padding: CGFloat = 32
        let spacing: CGFloat = 8
        let cols: CGFloat = 6
        let cellSize = (width - padding - spacing * (cols - 1)) / cols

        return LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: Int(cols)),
            spacing: spacing
        ) {
            ForEach(Presets.swatchColors, id: \.self) { hex in
                Button { color = hex } label: {
                    ZStack {
                        Circle().fill(Color(hex: hex))
                        if color == hex {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(width: cellSize, height: cellSize)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Color \(hex)")
                .accessibilityAddTraits(color == hex ? .isSelected : [])
            }
        }
    }

    private func preview(label: String) -> some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color(hex: color).opacity(0.15))
                        .frame(width: 64, height: 64)
                    Image(systemName: icon)
                        .font(.system(size: 28))
                        .foregroundStyle(Color.accessibleHex(color, for: colorScheme))
                }
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(name.isEmpty ? .tertiary : .primary)
            }
            Spacer()
        }
        .padding(.top, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preview: \(name.isEmpty ? "empty" : name)")
    }

    private func nameField(placeholder: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name").font(.caption).foregroundStyle(.secondary)
            TextField(placeholder, text: $name)
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel(label)
        }
        .onTapGesture { hideKeyboard() }
    }
}

// MARK: - NewWalletSheet
struct NewWalletSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    let onSave: (String, String, String) -> Void

    @State private var name  = ""
    @State private var icon  = Presets.walletIcons.first  ?? "banknote"
    @State private var color = Presets.swatchColors.first ?? "#4A90D9"

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        preview(label: name.isEmpty ? "Wallet name" : name)
                        nameField(placeholder: "Example: BCA Savings", label: "Wallet name")
                        iconSection(width: geo.size.width)
                        colorSection(width: geo.size.width)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(width: geo.size.width)
                }
            }
            .navigationTitle("New Wallet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(name, icon, color); dismiss() }
                        .fontWeight(.semibold)
                        .disabled(!isValid)
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func iconSection(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Icon").font(.caption).foregroundStyle(.secondary)
            iconGrid(icons: Presets.walletIcons, width: width)
        }
    }

    private func colorSection(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Color").font(.caption).foregroundStyle(.secondary)
            colorGrid(width: width)
        }
    }

    private func iconGrid(icons: [String], width: CGFloat) -> some View {
        let padding: CGFloat = 32
        let spacing: CGFloat = 8
        let cols: CGFloat = 4
        let cellSize = (width - padding - spacing * (cols - 1)) / cols

        return LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: Int(cols)),
            spacing: spacing
        ) {
            ForEach(icons, id: \.self) { i in
                Button { icon = i } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(icon == i ? Color.financeAccent.opacity(0.15) : Color(.systemGray6))
                        Image(systemName: i)
                            .font(.system(size: 20))
                            .foregroundStyle(icon == i ? Color.financeAccent : Color.secondary)
                    }
                    .frame(width: cellSize, height: cellSize)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(i)
                .accessibilityAddTraits(icon == i ? .isSelected : [])
            }
        }
    }

    private func colorGrid(width: CGFloat) -> some View {
        let padding: CGFloat = 32
        let spacing: CGFloat = 8
        let cols: CGFloat = 6
        let cellSize = (width - padding - spacing * (cols - 1)) / cols

        return LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: Int(cols)),
            spacing: spacing
        ) {
            ForEach(Presets.swatchColors, id: \.self) { hex in
                Button { color = hex } label: {
                    ZStack {
                        Circle().fill(Color(hex: hex))
                        if color == hex {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(width: cellSize, height: cellSize)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Color \(hex)")
                .accessibilityAddTraits(color == hex ? .isSelected : [])
            }
        }
    }

    private func preview(label: String) -> some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color(hex: color).opacity(0.15))
                        .frame(width: 64, height: 64)
                    Image(systemName: icon)
                        .font(.system(size: 28))
                        .foregroundStyle(Color.accessibleHex(color, for: colorScheme))
                }
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(name.isEmpty ? .tertiary : .primary)
            }
            Spacer()
        }
        .padding(.top, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preview: \(name.isEmpty ? "empty" : name)")
    }

    private func nameField(placeholder: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name").font(.caption).foregroundStyle(.secondary)
            TextField(placeholder, text: $name)
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel(label)
        }
        .onTapGesture { hideKeyboard() }
    }
}
