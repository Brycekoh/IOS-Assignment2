//
//  LabeledToggleRow.swift
//  BubblePop
//
//  A small reusable toggle row. Mirrors the week 8 `FavoriteButton`
//  pattern exactly: the child owns no state of its own, it just holds
//  an @Binding to the parent's truth value and flips it when tapped.
//
//  This lets the parent keep its single source of truth while still
//  composing complex settings screens from small self-contained views.
//

import SwiftUI

struct LabeledToggleRow: View {
    // Parent-owned state, passed in as a binding so this view can both
    // read the current value (to show the toggle position) and write
    // it (when the user flips the switch).
    @Binding var isOn: Bool
    
    // Presentation — the caller chooses what to label the row.
    let title: String
    let subtitle: String?
    
    // Default initialiser keeps subtitle optional for simple use cases.
    init(isOn: Binding<Bool>, title: String, subtitle: String? = nil) {
        self._isOn = isOn
        self.title = title
        self.subtitle = subtitle
    }
    
    var body: some View {
        // Standard SwiftUI Toggle. Its label is a VStack so we can show
        // both the title and an optional subtitle for context.
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    // Preview uses .constant(...) just like the week 8 FavoriteButton preview.
    // `.constant(true)` produces a read-only binding that's fine for previews.
    VStack(spacing: 16) {
        LabeledToggleRow(
            isOn: .constant(true),
            title: "Motion",
            subtitle: "Bubbles drift and speed up over time"
        )
        LabeledToggleRow(
            isOn: .constant(false),
            title: "Sound Effects"
        )
    }
    .padding()
}
