//
//  BubblePopApp.swift
//  BubblePop
//
//  Application entry point. Creates the app-wide ObservableObjects once
//  (as @StateObject so SwiftUI keeps them alive for the process lifetime)
//  and injects them into the environment so any descendant view can reach
//  them via @EnvironmentObject. This is the MVVM pattern taught in week 6.
//

import SwiftUI

@main
struct BubblePopApp: App {
    // Settings and high-score data live for the entire app session, so they
    // belong to the App struct rather than to any single view.
    @StateObject private var settings = GameSettingsViewModel()
    @StateObject private var highScoreVM = HighScoreViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .environmentObject(highScoreVM)
        }
    }
}
