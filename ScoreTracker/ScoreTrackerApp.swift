import SwiftUI
import SwiftData

@main
struct ScoreTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [GameRecord.self, RoundRecord.self])
    }
}
