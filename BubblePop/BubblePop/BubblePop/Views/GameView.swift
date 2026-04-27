//
//  GameView.swift
//  BubblePop
//
//  The gameplay screen. Renders the HUD (time / score / high score),
//  the bubble playfield, and the start countdown overlay.
//
//  Timer pattern: follows the week-7 lecture and the Pomodoro reference
//  code. Two Timer.publish publishers drive the game via .onReceive —
//  one at 1Hz for the game clock, one at 60Hz for bubble motion.
//  The ViewModel just exposes `tick()` and `advanceMotion()`; the view
//  subscribes and forwards each tick.
//

import SwiftUI

struct GameView: View {
    // Shared environment objects, injected by the app root.
    @EnvironmentObject var settings: GameSettingsViewModel
    @EnvironmentObject var highScoreVM: HighScoreViewModel
    
    // Local game engine — new instance per GameView appearance.
    @StateObject private var game = GameViewModel()
    
    // Sheet presentation flag for the end-of-game scoreboard.
    @State private var showHighScoreSheet = false
    
    // Triggered by the "Play Again" button inside the sheet — pops this
    // GameView off the navigation stack so the user lands back on Settings.
    @Environment(\.dismiss) private var dismissGameView
    
    // MARK: - Timer publishers (week 7 pattern)
    
    // One tick per second. `autoconnect()` starts the publisher as soon
    // as the view subscribes; no manual scheduling needed.
    private let gameClock = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    // ~60Hz publisher for bubble motion. The ViewModel gates actual
    // movement with its `motionActive` flag, so pre-countdown ticks
    // just return without doing work.
    private let motionClock = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        // GeometryReader gives us the exact size of the playfield —
        // needed so the engine can clamp bubble positions within bounds.
        GeometryReader { geo in
            ZStack {
                // Subtle tinted backdrop so the playfield is visually
                // distinct from the navigation bar and HUD.
                Color(.systemGray6)
                    .ignoresSafeArea(edges: .bottom)
                
                // MARK: - Playfield
                
                // Every currently-on-screen bubble. Tap to pop.
                ForEach(game.bubbles) { bubble in
                    BubbleView(bubble: bubble) {
                        // Closure called by BubbleView when the user taps.
                        // Keeps game logic out of the child view.
                        withAnimation(.easeOut(duration: 0.2)) {
                            game.pop(bubble)
                        }
                    }
                    .position(bubble.position)
                    // Scale-in transition on spawn is extended
                    // functionality 2 — "bubbles growing when added".
                    .transition(.scale.combined(with: .opacity))
                }
                
                // MARK: - HUD (top bar)
                
                VStack {
                    hudBar
                    Spacer()
                }
                
                // MARK: - Start countdown overlay ("3, 2, 1, go")
                
                // EF 2: flashing countdown at the start of play.
                if let count = game.startCountdown {
                    Text("\(count)")
                        .font(.system(size: 150, weight: .heavy))
                        .foregroundStyle(.orange)
                        .shadow(radius: 4)
                        // `.id(count)` forces SwiftUI to treat each
                        // number as a distinct view, so the transition
                        // animates every time the countdown changes.
                        .id(count)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .onAppear {
                // Start the game once the view has a concrete size.
                // Subtract HUD height so spawned bubbles don't appear
                // behind the score bar.
                let playAreaSize = CGSize(
                    width: geo.size.width,
                    height: max(0, geo.size.height - hudHeight)
                )
                game.startGame(
                    gameArea: playAreaSize,
                    settings: settings,
                    previousHighScore: highScoreVM.highestScore
                )
            }
            // Rotation handling — whenever the geometry changes, tell
            // the ViewModel to resize and clamp bubbles to the new bounds.
            // We use a hidden background view with a PreferenceKey so
            // SwiftUI fires onPreferenceChange only when the size actually
            // changes (rather than on every body recomputation).
            .background(
                Color.clear.preference(
                    key: GameAreaSizeKey.self,
                    value: CGSize(
                        width: geo.size.width,
                        height: max(0, geo.size.height - hudHeight)
                    )
                )
            )
            .onPreferenceChange(GameAreaSizeKey.self) { newSize in
                // Fires once on first layout and again after every
                // rotation. Safe to call before startGame — the engine
                // only clamps existing bubbles, and there are none yet
                // at that point.
                game.resizeGameArea(newSize)
            }
            // Game clock tick — once per second. This is the exact pattern
            // shown in the week 7 lecture and the Pomodoro template.
            .onReceive(gameClock) { _ in
                game.tick()
            }
            // Motion clock — 60Hz. Only animates bubbles if both the
            // user has motion enabled in settings AND the engine says
            // motion is currently active (post-countdown, pre-game-over).
            .onReceive(motionClock) { _ in
                if settings.motionEnabled {
                    game.advanceMotion()
                }
            }
            .onReceive(game.$isGameOver) { finished in
                // When the engine says we're done, record the score
                // and show the sheet. Using onReceive on the @Published's
                // own publisher is version-agnostic (works on iOS 14+)
                // and emits no deprecation warnings.
                if finished {
                    highScoreVM.record(
                        playerName: settings.effectivePlayerName,
                        score: game.score
                    )
                    showHighScoreSheet = true
                }
            }
            // Animate bubble list mutations — used together with the
            // .transition above to give pop/spawn feedback.
            .animation(.easeInOut(duration: 0.2), value: game.bubbles.count)
        }
        .navigationTitle("BubblePop")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showHighScoreSheet) {
            // Present the leaderboard inside its own NavigationView so
            // the user gets a proper title and done button within the sheet.
            // Passing highScoreVM explicitly — this is the @ObservedObject
            // injection pattern from week 6's Pomodoro reference.
            NavigationView {
                HighScoreView(
                    highScoreVM: highScoreVM,
                    finalScore: game.score,
                    onPlayAgain: {
                        // Close the sheet first, then pop the whole
                        // GameView on the next run-loop cycle so the
                        // animations don't step on each other.
                        showHighScoreSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            dismissGameView()
                        }
                    }
                )
            }
        }
    }
    
    // MARK: - HUD subview
    
    private let hudHeight: CGFloat = 70
    
    // Three-column HUD: time remaining, live score, all-time high score.
    // Pulled out as a computed property to keep `body` readable.
    private var hudBar: some View {
        HStack {
            hudColumn(title: "Time Left", value: "\(game.timeRemaining)")
            Spacer()
            VStack {
                hudColumn(title: "Score", value: "\(game.score)")
                // EF: small combo indicator when a streak is active.
                if game.comboCount >= 2 {
                    Text("×\(game.comboCount) combo!")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                }
            }
            Spacer()
            hudColumn(title: "High Score", value: "\(game.highestEverScore)")
        }
        .padding()
        .frame(height: hudHeight)
        .background(.thinMaterial)
    }
    
    // Small helper to keep the three HUD readings consistently styled.
    private func hudColumn(title: String, value: String) -> some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.bold())
                .monospacedDigit()   // prevents layout jitter as numbers change
        }
    }
}

#Preview {
    NavigationView {
        GameView()
            .environmentObject(GameSettingsViewModel())
            .environmentObject(HighScoreViewModel())
    }
}

// MARK: - Size-tracking preference

// Lets us observe the game area's size from within the view hierarchy.
// When the device rotates, SwiftUI re-runs GeometryReader's builder with
// the new size, which propagates through this preference and triggers
// onPreferenceChange — letting us clamp bubbles to the new bounds.
private struct GameAreaSizeKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}
