import SwiftUI
import SwiftData

struct GameView: View {
    @State private var session: GameSession
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var gameSaved = false

    init(config: GameConfig) {
        _session = State(wrappedValue: GameSession(config: config))
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                if session.config.mode == .timedRounds {
                    RoundInfoBar(
                        currentRound: session.currentRound,
                        totalRounds: session.config.roundCount,
                        timeRemaining: session.timeRemaining
                    )
                }

                PlayerCardView(
                    name: session.player1Name,
                    score: session.player1Score
                ) { amount in
                    session.addScore(toPlayer: 1, amount: amount)
                }

                Divider()

                PlayerCardView(
                    name: session.player2Name,
                    score: session.player2Score
                ) { amount in
                    session.addScore(toPlayer: 2, amount: amount)
                }
            }
            .blur(radius: session.gameOver ? 4 : 0)

            if session.gameOver {
                WinView(winner: session.winner) {
                    saveAndDismiss()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: session.gameOver)
        .navigationTitle(session.config.mode.rawValue)
        .navigationBarBackButtonHidden(session.gameOver)
        .toolbar {
            if !session.gameOver, session.config.mode == .openEnded {
                ToolbarItem(placement: .automatic) {
                    Button("End Game") {
                        session.declareWinnerFromScores()
                    }
                }
            }
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            session.startGame()
        }
        .onDisappear {
            session.cancel()
        }
        .sensoryFeedback(.success, trigger: session.gameOver) { _, newValue in
            newValue
        }
    }

    private func saveAndDismiss() {
        guard !gameSaved else { return }
        gameSaved = true
        session.saveGame(context: modelContext)
        dismiss()
    }
}
