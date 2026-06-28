//
//  CategoryIconGrid.swift
//  FinanceApp
//
//  Created by Ria Angela Tanujaya on 17/06/26.
//

import SwiftUI

struct CategoryIconGrid: View {
    @Environment(\.colorScheme) private var colorScheme

    let icons: [String]
    @Binding var selected: String

    private var selectedColor: Color {
        Color.accessibleHex("#7C3AED", for: colorScheme)
    }

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(minimum: 60, maximum: 80), spacing: 8),
            count: 4
        )

        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(icons, id: \.self) { icon in
                Button {
                    selected = icon
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(selected == icon
                                  ? selectedColor.opacity(0.15)
                                  : Color(.systemGray6))
                        Image(systemName: icon)
                            .font(.system(size: 20))
                            .foregroundStyle(selected == icon ? selectedColor : .secondary)
                    }
                    .aspectRatio(1, contentMode: .fit)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(icon)
                .accessibilityAddTraits(selected == icon ? .isSelected : [])
            }
        }
    }
}

#Preview {
    CategoryIconGridPreview()
        .padding()
}

private struct CategoryIconGridPreview: View {
    @State private var selected = "fork.knife"

    private let icons = [
        "fork.knife",
        "car.fill",
        "cart.fill",
        "gamecontroller.fill",
        "cross.fill",
        "doc.text.fill",
        "briefcase.fill",
        "ellipsis.circle.fill"
    ]

    var body: some View {
        CategoryIconGrid(icons: icons, selected: $selected)
    }
}
