//
//  HighScoreView.swift
//  BubblePop
//
//  Leaderboard. Two modes:
//    • finalScore == nil  — shown via the home-screen "High Score" link,
//      just a list of historical scores.
//    • finalScore != nil  — shown as a sheet at the end of a game,
//      highlighting what the player just scored and offering a
//      "Play again" shortcut back to Settings.
//
//  The HighScoreViewModel is passed in explicitly as @ObservedObject
//  (week 6 pattern — the parent owns the instance, this view observes it).
//  This is the same style as the Pomodoro reference's TargetView, which
//  received its ViewModel through the initialiser rather than the
//  environment.
//

import SwiftUI

struct HighScoreView: View {
    // Parent-owned ViewModel. We observe it but don't own its lifetime.
    // The owner (ContentView / GameView) passes us the same instance
    // they hold as @EnvironmentObject, so updates stay synchronised.
    @ObservedObject var highScoreVM: HighScoreViewModel
    
    // Settings ViewModel is still pulled from the environment — we only
    // need it to format the player's name on the Game Over banner.
    @EnvironmentObject var settings: GameSettingsViewModel
    
    // The score the player just achieved, if we arrived here from a
    // finished game. nil when opened directly from the home screen.
    let finalScore: Int?
    
    // Callback invoked when the user taps "Play Again" from the
    // end-of-game sheet. nil means no Play Again button is shown
    // (e.g. when viewing the leaderboard from the home screen).
    var onPlayAgain: (() -> Void)? = nil
    
    // Used to dismiss the sheet when presented from GameView.
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            // MARK: - "Just played" banner (end-of-game mode only)
            
            if let score = finalScore {
                VStack(spacing: 4) {
                    Text("Game Over")
                        .font(.title.bold())
                        .foregroundStyle(.red)
                    Text("\(settings.effectivePlayerName) scored \(score)")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top)
            }
            
            // MARK: - Leaderboard title
            
            Text("Top Scores")
                .font(.title2.bold())
                .foregroundStyle(.mint)
            
            // MARK: - Score list
            
            if highScoreVM.sortedScores.isEmpty {
                Spacer()
                Text("No scores yet — play a game!")
                    .foregroundStyle(.secondary)
                    .italic()
                Spacer()
            } else {
                // Top 10 — generous enough to show progression without
                // turning the screen into an unbounded list. Change this
                // single number to show more or fewer.
                let top = Array(highScoreVM.sortedScores.prefix(10))
                List {
                    ForEach(Array(top.enumerated()), id: \.element.id) { index, entry in
                        HStack {
                            Text("\(index + 1).")
                                .foregroundStyle(.secondary)
                                .frame(width: 32, alignment: .leading)
                            Text(entry.playerName)
                            Spacer()
                            Text("\(entry.score)")
                                .monospacedDigit()
                                .bold()
                        }
                    }
                }
                .listStyle(.plain)
            }
            
            // Action buttons: appear only in end-of-game mode (i.e. when
            // a finalScore was passed in). Home-screen mode relies on
            // the system back button.
            if finalScore != nil {
                HStack(spacing: 16) {
                    Button("Close") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    
                    // "Play Again" fires the callback so the parent
                    // (GameView) can pop itself off the navigation
                    // stack, returning the user to Settings.
                    if let onPlayAgain = onPlayAgain {
                        Button("Play Again") {
                            onPlayAgain()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(.bottom)
            }
        }
        .navigationTitle("High Score")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("From home") {
    NavigationView {
        HighScoreView(
            highScoreVM: {
                let vm = HighScoreViewModel()
                vm.scores = [
                    PlayerScore(playerName: "Alice", score: 120),
                    PlayerScore(playerName: "Bob",   score: 85),
                    PlayerScore(playerName: "Carol", score: 150),
                ]
                return vm
            }(),
            finalScore: nil
        )
        .environmentObject(GameSettingsViewModel())
    }
}

#Preview("After game") {
    NavigationView {
        HighScoreView(
            highScoreVM: HighScoreViewModel(),
            finalScore: 95
        )
        .environmentObject(GameSettingsViewModel())
    }
}
