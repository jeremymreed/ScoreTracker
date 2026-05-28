import SwiftUI
import Combine

struct GameView: View {
    let session: GameSession
    var onPlayAgain: () -> Void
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
                    accentColor: .accentColor,
                    isWinner: session.isGameOver && session.winner == 1,
                    onScore: { session.addScore(player: 1, amount: $0) }
                )

                PlayerCardView(
                    name: session.player2Name,
                    score: session.player2Score,
                    accentColor: .orange,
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
                .padding(.horizontal, 4)
            }
            .padding()
            .disabled(session.isGameOver)

            if session.isGameOver {
                WinOverlay(session: session, onPlayAgain: onPlayAgain, onNewGame: onNewGame)
            }

            if session.isShowingRoundSummary {
                RoundSummaryOverlay(session: session)
            }
        }
        .onReceive(timer) { _ in
            session.tickTimer()
        }
    }
}
