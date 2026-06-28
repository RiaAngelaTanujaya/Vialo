//
//  ColorSwatchRow.swift
//  FinanceApp
//
//  Created by Ria Angela Tanujaya on 17/06/26.
//

import SwiftUI

struct ColorSwatchRow: View {
    let colors: [String]
    @Binding var selected: String

    var body: some View {
        HStack(spacing: 10) {
            ForEach(colors, id: \.self) { hex in
                Button {
                    selected = hex
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 32, height: 32)
                        if selected == hex {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Color \(hex)")
                .accessibilityAddTraits(selected == hex ? .isSelected : [])
                .frame(minWidth: 44, minHeight: 44)
            }
        }
    }
}

//#Preview {
//    ColorSwatchRow()
//}
