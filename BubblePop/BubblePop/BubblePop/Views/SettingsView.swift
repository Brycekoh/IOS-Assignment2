//
//  SettingsView.swift
//  BubblePop
//
//  Pre-game configuration screen. The user enters their name and adjusts
//  game time (CF 4) and max bubble count (CF 5) via sliders.
//
//  Sliders use computed Bindings that read and write settings directly —
//  this keeps the ViewModel as the single source of truth without needing
//  .onChange observers. Avoids the iOS 17 .onChange deprecation and works
//  cleanly across all supported SDK versions.
//

import SwiftUI

struct SettingsView: View {
    // Shared settings object — the same instance used by every other
    // screen in the app. Passed down via @EnvironmentObject from the app root.
    @EnvironmentObject var settings: GameSettingsViewModel
    
    // Sliders work with Doubles; the VM stores Ints. Computed bindings
    // bridge the two cleanly, read-writing the VM on every slider drag.
    private var gameTimeBinding: Binding<Double> {
        Binding(
            get: { Double(settings.gameTime) },
            set: { settings.gameTime = Int($0) }
        )
    }
    
    private var maxBubblesBinding: Binding<Double> {
        Binding(
            get: { Double(settings.maxBubbles) },
            set: { settings.maxBubbles = Int($0) }
        )
    }
    
    // Slider ranges as Doubles, computed once from the VM's Int ranges.
    // Pulled out as properties so the Slider call sites stay short and
    // single-line — Xcode's parser handles long ranges across lines poorly.
    private var gameTimeSliderRange: ClosedRange<Double> {
        let r = GameSettingsViewModel.gameTimeRange
        return Double(r.lowerBound)...Double(r.upperBound)
    }
    
    private var maxBubblesSliderRange: ClosedRange<Double> {
        let r = GameSettingsViewModel.maxBubblesRange
        return Double(r.lowerBound)...Double(r.upperBound)
    }
    
    var body: some View {
        // ScrollView ensures the screen still works on small devices
        // (e.g. iPhone SE) where the sliders would otherwise be clipped.
        ScrollView {
            VStack(spacing: 24) {
                Text("Settings")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.green)
                
                // MARK: - Player name
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Player Name")
                        .font(.headline)
                    TextField("Enter your name", text: $settings.playerName)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                    if settings.playerName.trimmingCharacters(in: .whitespaces).isEmpty {
                        Text("Please enter a name to start — you'll be listed as 'Anonymous' otherwise.")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                
                // MARK: - Game time slider (CF 4)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Game Time")
                            .font(.headline)
                        Spacer()
                        Text("\(settings.gameTime) seconds")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: gameTimeBinding, in: gameTimeSliderRange, step: 1)
                }
                
                // MARK: - Max bubbles slider (CF 5)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Max Bubbles")
                            .font(.headline)
                        Spacer()
                        Text("\(settings.maxBubbles)")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: maxBubblesBinding, in: maxBubblesSliderRange, step: 1)
                }
                
                // MARK: - Motion toggle (EF 1)
                
                LabeledToggleRow(
                    isOn: $settings.motionEnabled,
                    title: "Moving Bubbles",
                    subtitle: "Bubbles drift and speed up as time runs out"
                )
                
                Spacer(minLength: 20)
                
                // MARK: - Start button
                
                NavigationLink(destination: GameView()) {
                    Text("Start Game")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.mint)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationView {
        SettingsView()
            .environmentObject(GameSettingsViewModel())
            .environmentObject(HighScoreViewModel())
    }
}
