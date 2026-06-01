import SwiftUI

struct ScoreboardView: View {
    let game: GameRecord
    let onAdjustScore: (Int, Int) -> Void
    let onPause: () -> Void
    let onReset: () -> Void
    let onEnd: () -> Void

    var body: some View {
        VStack {
#if os(macOS)
            HStack {
                ScorePanelsView(game: game, onAdjustScore: onAdjustScore)
            }
#else
            VStack {
                ScorePanelsView(game: game, onAdjustScore: onAdjustScore)
            }
#endif

            GlassEffectContainer {
                HStack {
                    Button("Pause", systemImage: "pause.fill", action: onPause)
                        .buttonStyle(.glass)
                    Button("Reset", systemImage: "arrow.counterclockwise", role: .destructive, action: onReset)
                        .buttonStyle(.glass)
                    if game.targetScore == nil {
                        Button("End Game", systemImage: "flag.checkered", action: onEnd)
                            .buttonStyle(.glassProminent)
                    }
                }
            }
        }
        .padding()
        .navigationTitle("Scoreboard")
    }

}

private struct ScorePanelsView: View {
    let game: GameRecord
    let onAdjustScore: (Int, Int) -> Void

    var body: some View {
        PlayerScorePanel(
            name: game.playerOne?.name ?? game.playerOneNameSnapshot,
            score: game.playerOneScore,
            tint: .orange,
            onIncrement: { onAdjustScore(1, 1) },
            onDecrement: { onAdjustScore(1, -1) }
        )
        PlayerScorePanel(
            name: game.playerTwo?.name ?? game.playerTwoNameSnapshot,
            score: game.playerTwoScore,
            tint: .blue,
            onIncrement: { onAdjustScore(2, 1) },
            onDecrement: { onAdjustScore(2, -1) }
        )
    }
}
