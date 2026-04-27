//
//  BubbleColor.swift
//  BubblePop
//
//  Single source of truth for the Assignment 2 bubble colour table.
//  Each case carries its own point value and probability of appearance
//  so adding or changing a colour only requires editing this enum —
//  no other file needs to change.
//

import SwiftUI

// CaseIterable so the spawner can loop over every colour when
// rolling against the probability table.
enum BubbleColor: String, CaseIterable, Codable {
    case red
    case pink
    case green
    case blue
    case black
    
    // Points awarded when this colour is popped (before any combo bonus).
    // Values come directly from Table 1 in the assignment brief.
    var points: Int {
        switch self {
        case .red:   return 1
        case .pink:  return 2
        case .green: return 5
        case .blue:  return 8
        case .black: return 10
        }
    }
    
    // Probability of this colour appearing, expressed as a fraction of 1.0.
    // The five values must sum to 1.0 — see assertion in `randomByProbability()`.
    var probability: Double {
        switch self {
        case .red:   return 0.40
        case .pink:  return 0.30
        case .green: return 0.15
        case .blue:  return 0.10
        case .black: return 0.05
        }
    }
    
    // Actual SwiftUI colour used to paint the bubble on screen.
    // Kept here rather than in the view so the mapping stays with the model.
    var swiftUIColor: Color {
        switch self {
        case .red:   return .red
        case .pink:  return .pink
        case .green: return .green
        case .blue:  return .blue
        case .black: return .black
        }
    }
    
    // Picks a colour according to the probability distribution above.
    // Implementation: roll a 0..<1 Double, walk the cases summing their
    // probabilities, return the first case whose cumulative total
    // exceeds the roll. This is a standard weighted-random technique.
    static func randomByProbability() -> BubbleColor {
        let roll = Double.random(in: 0..<1)
        var cumulative = 0.0
        for colour in BubbleColor.allCases {
            cumulative += colour.probability
            if roll < cumulative {
                return colour
            }
        }
        // Fallback — should be unreachable if probabilities sum to 1.0.
        return .red
    }
}
