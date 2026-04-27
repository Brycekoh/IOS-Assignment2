//
//  GameViewModel.swift
//  BubblePop
//
//  The gameplay engine. Owns every piece of mutable game state so the view
//  can stay declarative — it reads @Published properties and calls methods
//  when the user taps something or when its timer publisher ticks.
//
//  Timers live in the View (via Timer.publish + .onReceive, the pattern
//  taught in week 7 and used by the Pomodoro reference). The ViewModel
//  exposes `tick()` for the one-second game clock and `advanceMotion()`
//  for the 60Hz animation clock; the view drives both.
//
//  Responsibilities:
//    - Countdown clock state (tick called once per second)
//    - Spawning bubbles (probability-weighted, non-overlapping, within bounds)
//    - Refreshing bubbles every second (CF 9: replace a random subset)
//    - Handling taps, applying the consecutive-same-colour 1.5× multiplier
//    - Optional extended functionality: moving bubbles that speed up over time
//

import SwiftUI

final class GameViewModel: ObservableObject {
    
    // MARK: - Published state (what the view renders)
    
    @Published var bubbles: [Bubble] = []
    @Published var score: Int = 0
    @Published var timeRemaining: Int = 60
    @Published var isGameOver: Bool = false
    
    // Combo streak information. Published so the gameplay view can show
    // "x2 combo!" type indicators as an extended functionality.
    @Published var comboCount: Int = 0
    
    // Countdown-at-start state for the "3, 2, 1" animation.
    // `nil` means "no countdown showing — play normally".
    @Published var startCountdown: Int? = 3
    
    // Highest score seen in any prior game — displayed live during
    // gameplay per extended functionality 3.
    @Published var highestEverScore: Int = 0
    
    // Flag the view can check to decide whether to animate motion.
    // False until the intro countdown finishes, false once the game ends.
    @Published var motionActive: Bool = false
    
    // MARK: - Config (set once at game start)
    
    // Game-area rectangle, measured in the same coordinate space as each
    // bubble's `position`. Set from the view's GeometryReader before
    // the game starts — spawning needs to know the bounds to stay on-screen.
    private var gameArea: CGSize = .zero
    
    private var totalGameTime: Int = 60
    private var maxBubbles: Int = 15
    
    // MARK: - Scoring state
    
    // Tracks the colour of the previously-popped bubble so we can detect
    // two-or-more-in-a-row (CF 8). `nil` means "no streak in progress".
    private var lastPoppedColour: BubbleColor?
    
    // MARK: - Lifecycle
    
    // Called by the gameplay view once it knows its frame. Resets every
    // piece of state so repeated games start from a clean slate.
    func startGame(gameArea: CGSize, settings: GameSettingsViewModel, previousHighScore: Int) {
        self.gameArea = gameArea
        self.totalGameTime = settings.gameTime
        self.maxBubbles = settings.maxBubbles
        self.highestEverScore = previousHighScore
        
        // Reset everything — important when the user replays.
        bubbles = []
        score = 0
        timeRemaining = settings.gameTime
        isGameOver = false
        comboCount = 0
        lastPoppedColour = nil
        startCountdown = 3
        motionActive = false
    }
    
    // Called when the view's geometry changes (e.g. rotation). Updates
    // the known bounds and clamps any existing bubbles back inside the
    // new frame so they don't vanish off-screen after a rotation.
    func resizeGameArea(_ newSize: CGSize) {
        self.gameArea = newSize
        
        // Clamp each bubble's centre to stay at least one radius from
        // every edge. If a bubble was positioned near the right edge
        // in portrait, it might be off-screen in landscape without this.
        let r = Bubble.diameter / 2
        bubbles = bubbles.map { bubble in
            var b = bubble
            b.position.x = min(max(b.position.x, r), max(r, newSize.width - r))
            b.position.y = min(max(b.position.y, r), max(r, newSize.height - r))
            return b
        }
    }
    
    // MARK: - Main loop — called once per second by the View's timer publisher
    
    func tick() {
        // Ignore ticks once the game has ended. Defensive: the view
        // should stop subscribing but this guards against a late fire.
        guard !isGameOver else { return }
        
        // Phase 1: intro countdown ("3 … 2 … 1 … go").
        // The gameplay overlay shows this number; when it hits zero we
        // clear it and begin real play.
        if let count = startCountdown {
            if count > 1 {
                startCountdown = count - 1
            } else {
                startCountdown = nil
                // First round of bubbles appears the moment the game starts.
                refreshBubbles()
                motionActive = true
            }
            return
        }
        
        // Phase 2: normal game second.
        guard timeRemaining > 0 else {
            endGame()
            return
        }
        
        timeRemaining -= 1
        
        // CF 9: every game second, remove a random subset of the
        // still-unpopped bubbles and add a fresh random set.
        refreshBubbles()
        
        // Check for end-of-game the moment we hit zero so the scoreboard
        // sheet appears cleanly without an extra tick.
        if timeRemaining == 0 {
            endGame()
        }
    }
    
    // MARK: - Bubble spawning (CF 6, 7, 9)
    
    // Removes a random subset of current bubbles and spawns a new set.
    // The number of new bubbles is random (CF 6) up to maxBubbles,
    // never exceeding the cap. Overlap is prevented by `findFreePosition`.
    private func refreshBubbles() {
        // Randomly drop a subset — anywhere from "keep all" to "drop all".
        // `.filter` rebuilds the array; simpler than tracking indices.
        bubbles = bubbles.filter { _ in Bool.random() }
        
        // Choose how many to spawn this second. The brief allows 0..<max,
        // so `0...` is the correct lower bound.
        let desired = Int.random(in: 0...maxBubbles)
        let slots = max(0, desired - bubbles.count)
        
        for _ in 0..<slots {
            guard let position = findFreePosition() else {
                // No room left — stop trying this tick. This is normal
                // once the screen is densely packed.
                break
            }
            let newBubble = Bubble(
                colour: BubbleColor.randomByProbability(),
                position: position
            )
            bubbles.append(newBubble)
        }
    }
    
    // Tries up to 50 random positions and returns the first one that
    // (a) fits entirely on-screen and (b) doesn't overlap existing bubbles.
    // 50 attempts is enough in practice; returns nil when the area is full.
    private func findFreePosition() -> CGPoint? {
        let r = Bubble.diameter / 2
        // Valid centre range: radius away from every edge so the bubble
        // is fully visible (CF 7.1).
        let xRange = r...(gameArea.width - r)
        let yRange = r...(gameArea.height - r)
        
        // Guard: if the game area is smaller than a bubble, bail out.
        guard xRange.lowerBound < xRange.upperBound,
              yRange.lowerBound < yRange.upperBound else {
            return nil
        }
        
        for _ in 0..<50 {
            let candidate = CGPoint(
                x: CGFloat.random(in: xRange),
                y: CGFloat.random(in: yRange)
            )
            // CF 7.2: reject if any existing bubble overlaps.
            // Two circles of equal diameter D overlap iff centre distance < D.
            let overlaps = bubbles.contains { existing in
                hypot(existing.position.x - candidate.x,
                      existing.position.y - candidate.y) < Bubble.diameter
            }
            if !overlaps {
                return candidate
            }
        }
        return nil
    }
    
    // MARK: - Tap handling (CF 8)
    
    // Called when the user taps a bubble. Updates score (with combo logic),
    // removes the bubble, and tracks the colour for the next tap.
    func pop(_ bubble: Bubble) {
        // Combo rule: if this colour matches the previous pop, award 1.5×.
        // Rounded to the nearest integer as the brief requires.
        let earned: Int
        if let last = lastPoppedColour, last == bubble.colour {
            let bonus = Double(bubble.points) * 1.5
            earned = Int(bonus.rounded())
            comboCount += 1
        } else {
            earned = bubble.points
            comboCount = 1  // first pop of a (potential) new streak
        }
        
        score += earned
        lastPoppedColour = bubble.colour
        
        // Update the live-displayed high score (EF 3) if we've overtaken it.
        if score > highestEverScore {
            highestEverScore = score
        }
        
        // Remove the popped bubble by id to avoid index-drift bugs when
        // bubbles spawn or move between tap and removal.
        bubbles.removeAll { $0.id == bubble.id }
    }
    
    // MARK: - Motion (extended functionality 1) — called by view at ~60Hz
    
    // One animation frame: give every bubble a velocity if it doesn't have
    // one, advance positions, and cull bubbles that have left the screen.
    // The view calls this via .onReceive on a high-frequency Timer.publish.
    func advanceMotion() {
        // Only animate once real play has begun.
        guard motionActive, !isGameOver else { return }
        
        // EF 1: movement speed scales with elapsed time — as the game
        // counts down, bubbles move faster. `progress` runs 0 → 1.
        let progress = 1.0 - Double(timeRemaining) / Double(totalGameTime)
        let speedMultiplier = 1.0 + progress * 3.0  // 1× at start, 4× at end
        
        // Use `compactMap` so we both mutate each Bubble in place and
        // remove those that have drifted off-screen in a single pass.
        bubbles = bubbles.compactMap { bubble in
            var b = bubble
            
            // First-time velocity assignment. Comparing components
            // directly avoids relying on CGVector's Equatable conformance
            // (which exists only on newer SDKs).
            if b.velocity.dx == 0 && b.velocity.dy == 0 {
                b.assignRandomVelocity()   // mutating method on Bubble
            }
            
            // Advance position by velocity × current speed multiplier.
            // `advance` is a mutating method on Bubble (week 2 pattern).
            b.advance(speedMultiplier: CGFloat(speedMultiplier))
            
            // Cull once the bubble has fully left the game area.
            let r = Bubble.diameter / 2
            let onScreen = b.position.x > -r &&
                           b.position.x < gameArea.width + r &&
                           b.position.y > -r &&
                           b.position.y < gameArea.height + r
            return onScreen ? b : nil
        }
    }
    
    // MARK: - End of game
    
    private func endGame() {
        motionActive = false
        isGameOver = true
    }
}
