import SwiftUI

struct PausedGameView: View {
    let game: GameRecord
    let onResume: () -> Void
    let onDiscard: () -> Void
    let onHistory: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Game Paused", systemImage: "pause.circle")
        } description: {
            Text(verbatim: "\(game.playerOneNameSnapshot) \(game.playerOneScore) - \(game.playerTwoScore) \(game.playerTwoNameSnapshot)")
        } actions: {
            Button("Resume Game", systemImage: "play.fill", action: onResume)
                .buttonStyle(.glassProminent)
            Button("Discard Game", systemImage: "trash", role: .destructive, action: onDiscard)
            Button("History", systemImage: "clock.arrow.circlepath", action: onHistory)
                .buttonStyle(.glass)
        }
    }
}
