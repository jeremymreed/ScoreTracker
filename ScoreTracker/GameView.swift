import SwiftUI
import Combine

struct GameView: View {
    let session: GameSession
    var onNewGame: () -> Void

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            VStack(spacing: 12) {
                if session.gameMode == .timedRounds {
                    RoundStatusBar(session: session)
                }

                PlayerCardView(
                    name: session.player1Name,
                    score: session.player1Score,
                    isWinner: session.isGameOver && session.winner == 1,
                    onScore: { session.addScore(player: 1, amount: $0) }
                )

                PlayerCardView(
                    name: session.player2Name,
                    score: session.player2Score,
                    isWinner: session.isGameOver && session.winner == 2,
                    onScore: { session.addScore(player: 2, amount: $0) }
                )

                HStack {
                    if session.gameMode != .timedRounds {
                        Button("End Game") { session.endGame() }
                            .buttonStyle(.bordered)
                    }
                    Spacer()
                    Button("New Game", action: onNewGame)
                        .buttonStyle(.bordered)
                }
            }
            .padding()
            .disabled(session.isGameOver)

            if session.isGameOver {
                WinOverlay(session: session, onNewGame: onNewGame)
            }
        }
        .onReceive(timer) { _ in
            session.tickTimer()
        }
    }
}

private struct RoundStatusBar: View {
    let session: GameSession

    var body: some View {
        HStack {
            Label("Round \(session.currentRound) of \(session.roundCount)", systemImage: "flag")
                .font(.headline)
            Spacer()
            Text(timeString(session.timeRemaining))
                .font(.system(.headline, design: .monospaced))
                .foregroundStyle(session.timeRemaining <= 10 ? .red : .primary)
        }
        .padding(.horizontal, 4)
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
