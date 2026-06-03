import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Play", systemImage: "gamecontroller") {
                SetupView()
            }
            Tab("History", systemImage: "clock") {
                HistoryView()
            }
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [GameRecord.self, RoundRecord.self], inMemory: true)
}
