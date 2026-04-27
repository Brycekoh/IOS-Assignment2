//
//  HighScoreViewModel.swift
//  BubblePop
//
//  Persists and retrieves the high-score leaderboard. All UserDefaults
//  access lives in this one place — views just ask for `scores` or call
//  `record(_:)` without knowing (or caring) how persistence works.
//
//  Persistence strategy: JSON-encode the full [PlayerScore] array under a
//  single UserDefaults key. Simple, no external dependencies, survives
//  app relaunch.
//

import Foundation

final class HighScoreViewModel: ObservableObject {
    
    // Key used for the one UserDefaults entry that holds the whole array.
    private static let storageKey = "PlayerScores"
    
    @Published var scores: [PlayerScore] = []
    
    init() {
        load()
    }
    
    // Read the saved array from UserDefaults, if any.
    // Silently falls back to an empty list on any decode/read failure —
    // corrupt data shouldn't crash the app.
    func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey) else {
            scores = []
            return
        }
        if let decoded = try? JSONDecoder().decode([PlayerScore].self, from: data) {
            scores = decoded
        } else {
            scores = []
        }
    }
    
    // Persist the in-memory array back to UserDefaults.
    // If encoding fails we simply skip saving this time — a future save
    // will try again. No crash, no user-visible error.
    private func save() {
        if let encoded = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }
    
    // Record a player's score, keeping only their best ever.
    // The brief (CF 10) says the persistent store holds "all players'
    // names and their highest scores", so when a player records a new
    // score we either replace their old entry (if the new score is
    // better) or skip (if the old one was higher). This guarantees
    // one entry per player on the leaderboard.
    func record(playerName: String, score: Int) {
        // Look for an existing entry under the same name.
        if let idx = scores.firstIndex(where: { $0.playerName == playerName }) {
            // Only overwrite if the new score beats the saved one —
            // a worse run should never lower someone's recorded best.
            if score > scores[idx].score {
                scores[idx].score = score
            }
        } else {
            // First time we've seen this name — add a new entry.
            let entry = PlayerScore(playerName: playerName, score: score)
            scores.append(entry)
        }
        save()
    }
    
    // Returns scores sorted highest-first. Used by the leaderboard view.
    // Exposed as a computed property so the stored array can stay in
    // insertion order — useful for anyone who later wants to show a history.
    var sortedScores: [PlayerScore] {
        scores.sorted { $0.score > $1.score }
    }
    
    // The current top score, or 0 if no games have been played yet.
    // Used during gameplay to show "high score: X" live (EF 3).
    var highestScore: Int {
        sortedScores.first?.score ?? 0
    }
    
    // Wipe the leaderboard. Not required by the brief but handy for
    // testing and for offering the user a "Reset" affordance later.
    func clearAll() {
        scores = []
        save()
    }
}
