//
//  ScoreTrackerApp.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI
import SwiftData

@main
struct ScoreTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            PlayerProfile.self,
            GameRecord.self,
            ScoreEvent.self
        ])
    }
}
