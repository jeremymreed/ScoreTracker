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
        .alert(
            "Round \(session.currentRound) of \(session.config.roundCount) Complete",
            isPresented: Bindable(session).showRoundEndDialog
        ) {
            if session.currentRound < session.config.roundCount {
                Button("Start Round \(session.currentRound + 1)") {
                    session.startNextRound()
                }
                Button("End Game") {
                    session.declareWinnerFromScores()
                }
            } else {
                Button("View Results") {
                    session.declareWinnerFromScores()
                }
            }
        } message: {
            if session.currentRound < session.config.roundCount {
                Text("Ready for the next round?")
            } else {
                Text("Final round complete!")
            }
        }
    }

    private func saveAndDismiss() {
        guard !gameSaved else { return }
        gameSaved = true
        session.saveGame(context: modelContext)
        dismiss()
    }
}
