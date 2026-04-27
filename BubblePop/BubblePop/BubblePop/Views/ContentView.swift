//
//  ContentView.swift
//  BubblePop
//
//  Home screen. Two navigation actions:
//    • New Game  → SettingsView  (player configures then starts)
//    • High Score → HighScoreView (view leaderboard directly)
//
//  Deliberately kept trivial — all state and logic live in ViewModels.
//

import SwiftUI

struct ContentView: View {
    // Pulled in so we can hand it to the HighScoreView explicitly
    // (which takes it as @ObservedObject rather than reading from
    // the environment — see HighScoreView for why).
    @EnvironmentObject var highScoreVM: HighScoreViewModel
    
    var body: some View {
        // Single root NavigationView as the week-7 lecture specified —
        // child screens push onto this one stack rather than wrapping
        // their own NavigationViews.
        NavigationView {
            VStack {
                Text("Bubble Pop")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.mint)
                
                Spacer()
                
                NavigationLink(destination: SettingsView()) {
                    Text("New Game")
                        .font(.title)
                }
                .padding(50)
                
                NavigationLink(destination: HighScoreView(
                    highScoreVM: highScoreVM,
                    finalScore: nil
                )) {
                    Text("High Score")
                        .font(.title)
                }
                
                Spacer()
            }
            .padding()
            .toolbar(.hidden, for: .navigationBar)
        }
        // On iPad this forces the stack (rather than split) style so the
        // navigation feels correct on every device — one of the marking
        // criteria is correct display on different screen sizes.
        .navigationViewStyle(.stack)
    }
}

#Preview {
    ContentView()
        .environmentObject(GameSettingsViewModel())
        .environmentObject(HighScoreViewModel())
}
