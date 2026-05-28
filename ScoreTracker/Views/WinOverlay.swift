import SwiftUI

struct WinOverlay: View {
    let session: GameSession
    var onPlayAgain: () -> Void
    var onNewGame: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.80)
                .ignoresSafeArea()

            ConfettiView()

            VStack(spacing: 32) {
                Text(session.winner != nil ? "🎉" : "🤝")
                    .font(.system(size: 72))
                    .scaleEffect(appeared ? 1.0 : 0.1)
                    .animation(.spring(response: 0.5, dampingFraction: 0.55), value: appeared)

                VStack(spacing: 14) {
                    if let name = session.winnerName {
                        Text("\(name) Wins!")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    } else {
                        Text("It's a Tie!")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }

                    HStack(spacing: 20) {
                        PlayerScorePill(name: session.player1Name,
                                        score: session.player1Score,
                                        isWinner: session.winner == 1)
                        Text("vs")
                            .foregroundStyle(.white.opacity(0.5))
                            .font(.title3)
                        PlayerScorePill(name: session.player2Name,
                                        score: session.player2Score,
                                        isWinner: session.winner == 2)
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 24)
                .animation(.easeOut(duration: 0.4).delay(0.1), value: appeared)

                HStack(spacing: 16) {
                    OverlayButton(title: "Play Again", color: Color.white.opacity(0.15),
                                  action: onPlayAgain)
                    OverlayButton(title: "New Game", color: .accentColor,
                                  action: onNewGame)
                }
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.3).delay(0.35), value: appeared)
            }
        }
        .onAppear {
            appeared = true
            HapticsManager.playWin()
        }
    }
}

private struct PlayerScorePill: View {
    let name: String
    let score: Int
    let isWinner: Bool

    var body: some View {
        VStack(spacing: 4) {
            Text("\(score)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(isWinner ? Color.yellow : Color.white)
            Text(name)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
    }
}
