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

            if session.isShowingRoundSummary {
                RoundSummaryOverlay(session: session)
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

private struct RoundSummaryOverlay: View {
    let session: GameSession

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Round \(session.currentRound) Complete")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    RoundScoreRow(
                        name: session.player1Name,
                        roundScore: session.roundSummaryP1Score,
                        total: session.player1Score
                    )
                    Divider().background(.white.opacity(0.3))
                    RoundScoreRow(
                        name: session.player2Name,
                        roundScore: session.roundSummaryP2Score,
                        total: session.player2Score
                    )
                }
                .padding()
                .background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                HStack(spacing: 16) {
                    if !session.isLastRound {
                        Button("Start Round \(session.currentRound + 1)") {
                            session.startNextRound()
                        }
                        .font(.headline)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }

                    Button(session.isLastRound ? "See Results" : "End Game") {
                        session.confirmEndFromRoundSummary()
                    }
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(session.isLastRound ? Color.accentColor : Color.secondary.opacity(0.5))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
            }
            .padding(40)
        }
    }
}

private struct RoundScoreRow: View {
    let name: String
    let roundScore: Int
    let total: Int

    var body: some View {
        HStack {
            Text(name)
                .foregroundStyle(.white)
                .fontWeight(.medium)
            Spacer()
            Text(roundScore > 0 ? "+\(roundScore)" : "\(roundScore)")
                .foregroundStyle(roundScore > 0 ? .green : (roundScore < 0 ? .red : .white.opacity(0.5)))
                .fontWeight(.semibold)
                .frame(width: 56, alignment: .trailing)
            Text("(\(total) total)")
                .foregroundStyle(.white.opacity(0.65))
                .frame(width: 90, alignment: .trailing)
        }
        .font(.title3)
    }
}
