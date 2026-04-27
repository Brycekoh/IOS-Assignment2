//
//  PlayerScore.swift
//  BubblePop
//
//  A single high-score entry. Codable so the array can be JSON-encoded
//  and stored in UserDefaults (see HighScoreViewModel).
//

import Foundation

struct PlayerScore: Identifiable, Codable {
    // Stable id so List/ForEach don't reshuffle when the array is sorted.
    var id = UUID()
    let playerName: String
    var score: Int
}
