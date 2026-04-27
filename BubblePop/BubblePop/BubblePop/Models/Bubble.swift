//
//  Bubble.swift
//  BubblePop
//
//  A single bubble currently on screen. Plain value type — the game engine
//  produces, mutates, and discards these freely without reference aliasing.
//
//  Behaviour that changes a bubble's own state (velocity, position) lives
//  here as mutating methods rather than in the ViewModel, so Bubble is
//  responsible for describing how a bubble moves. This follows the week 2
//  `struct` + `mutating` pattern (see `Car.drive(newMilage:)` in the
//  course labs).
//

import SwiftUI

struct Bubble: Identifiable {
    // UUID rather than an Int index so bubbles can be added/removed
    // in any order without ForEach losing track of which view is which.
    let id = UUID()
    let colour: BubbleColor
    
    // Centre position of the bubble in the game-area coordinate space.
    // `var` because extended functionality 1 (moving bubbles) needs to
    // update position over time.
    var position: CGPoint
    
    // Velocity, used only when the "bubbles move" extended functionality
    // is active. Kept here so Bubble can describe its own motion.
    var velocity: CGVector = .zero
    
    // Rendered diameter. Constant across colours to keep overlap detection
    // simple — change one number here and the whole game updates.
    static let diameter: CGFloat = 60
    
    // Convenience access — the score engine only cares about points.
    var points: Int { colour.points }
    
    // MARK: - Mutating behaviour (week 2 pattern)
    
    // Give this bubble a random drift direction at a fixed base speed.
    // Called once when a bubble first starts animating — the angle is
    // uniformly distributed around the circle so bubbles spread naturally.
    mutating func assignRandomVelocity() {
        let baseSpeed: CGFloat = 0.5  // pixels per animation frame
        let angle = Double.random(in: 0..<(2 * .pi))
        velocity = CGVector(
            dx: baseSpeed * CGFloat(cos(angle)),
            dy: baseSpeed * CGFloat(sin(angle))
        )
    }
    
    // Advance this bubble's position by one frame, scaled by a multiplier
    // so the game engine can speed up bubbles as the clock runs down.
    mutating func advance(speedMultiplier: CGFloat) {
        position.x += velocity.dx * speedMultiplier
        position.y += velocity.dy * speedMultiplier
    }
}
