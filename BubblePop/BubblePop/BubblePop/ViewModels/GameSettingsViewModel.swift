//
//  GameSettingsViewModel.swift
//  BubblePop
//
//  Owns the player's name and their adjustable game parameters
//  (time limit, max concurrent bubbles). Injected as an @EnvironmentObject
//  at app root so any screen can read or mutate it without parameter
//  threading through NavigationLinks.
//
//  Player name is also persisted to UserDefaults so it survives relaunch —
//  a small convenience that matches the instructor's week-7 reference.
//

import Foundation

final class GameSettingsViewModel: ObservableObject {
    
    // UserDefaults key, kept private and named so there's no typo risk.
    private static let nameKey = "PlayerName"
    
    // Player name. When it changes we write through to UserDefaults so
    // the next launch pre-fills the field. Trimmed at the view layer so
    // whitespace-only names never reach here.
    @Published var playerName: String {
        didSet {
            UserDefaults.standard.set(playerName, forKey: Self.nameKey)
        }
    }
    
    // Game duration in seconds. Brief specifies a default of 60 and that
    // the value must be adjustable in settings. The slider enforces the
    // valid range, so no other guard is needed here.
    @Published var gameTime: Int = 60
    
    // Maximum concurrent bubbles on screen. Brief default is 15, range 0–15.
    @Published var maxBubbles: Int = 15
    
    // Whether bubbles drift around the screen (extended functionality 1).
    // Default on so the app is livelier out of the box, but the user can
    // turn it off via a toggle in settings if they prefer static targets.
    @Published var motionEnabled: Bool = true
    
    // Valid ranges — exposed as constants so the slider and any future
    // validator can reference the same numbers instead of hard-coding them.
    // gameTime range: brief specifies default 60 and "adjustable" without
    // an explicit range, but the program-test hint asks us to prevent
    // negative or excessive values — 10s minimum keeps the game playable,
    // 120s maximum keeps it from running past anyone's patience.
    // maxBubbles range: brief says "between 0 and 15" so we honour that
    // exact bound. 0 is allowed (the user can opt out of bubbles entirely).
    static let gameTimeRange: ClosedRange<Int> = 10...120
    static let maxBubblesRange: ClosedRange<Int> = 0...15
    
    init() {
        // Restore previous player name if one was saved. Nil-coalescing
        // handles the first-launch case cleanly.
        self.playerName = UserDefaults.standard.string(forKey: Self.nameKey) ?? ""
    }
    
    // View-facing helper: returns the name to actually record on the
    // scoreboard. If the user left it blank we fall back to a friendly
    // default rather than showing an empty row.
    var effectivePlayerName: String {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Anonymous" : trimmed
    }
}
