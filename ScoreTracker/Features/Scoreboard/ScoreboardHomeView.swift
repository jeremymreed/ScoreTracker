import SwiftUI

struct ScoreboardHomeView: View {
    let onNewGame: () -> Void
    let onHistory: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Ready to Play", systemImage: "rectangle.split.2x1")
        } description: {
            Text("Start a two-player game or revisit a previous result.")
        } actions: {
            Button("New Game", systemImage: "plus", action: onNewGame)
                .buttonStyle(.glassProminent)
            Button("History", systemImage: "clock.arrow.circlepath", action: onHistory)
                .buttonStyle(.glass)
        }
    }
}
