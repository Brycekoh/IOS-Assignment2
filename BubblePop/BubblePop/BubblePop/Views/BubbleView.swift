//
//  BubbleView.swift
//  BubblePop
//
//  Visual representation of a single Bubble. Deliberately dumb — it takes
//  a Bubble plus a tap callback and nothing else. No knowledge of the
//  game engine, the ViewModel, or persistence. This makes it trivially
//  reusable (e.g. for tutorials or preview images) and keeps the view
//  layer decoupled from game logic.
//

import SwiftUI

struct BubbleView: View {
    let bubble: Bubble
    
    // Callback invoked when the user taps this bubble. The parent decides
    // what "tapping a bubble" means — scoring, popping, ignoring during
    // pause, etc. Default is a no-op so previews and static layouts can
    // ignore the parameter.
    var onTap: () -> Void = {}
    
    var body: some View {
        // Simple filled circle with a gloss highlight and a subtle outline
        // to give the flat colour some visual depth.
        ZStack {
            // Main body — filled in the colour from the model.
            Circle()
                .fill(bubble.colour.swiftUIColor)
            // Thin stroke so pale bubbles (pink, green) stay visible
            // against the light grey game background.
            Circle()
                .stroke(Color.white.opacity(0.4), lineWidth: 2)
            // Upper-left highlight dot for a glossy "bubble" feel.
            // Extended functionality — not required but cheap.
            Circle()
                .fill(Color.white.opacity(0.35))
                .frame(width: Bubble.diameter * 0.3,
                       height: Bubble.diameter * 0.3)
                .offset(x: -Bubble.diameter * 0.2,
                        y: -Bubble.diameter * 0.2)
        }
        .frame(width: Bubble.diameter, height: Bubble.diameter)
        // Light shadow adds depth without being distracting during play.
        .shadow(radius: 2)
        // Tap gesture delegates to the caller's closure — no game logic here.
        .onTapGesture {
            onTap()
        }
    }
}

#Preview {
    // Showcase all five colours side by side so the preview catches
    // any visual regression.
    HStack(spacing: 8) {
        ForEach(BubbleColor.allCases, id: \.self) { colour in
            BubbleView(bubble: Bubble(colour: colour, position: .zero))
        }
    }
    .padding()
    .background(Color(.systemGray6))
}
