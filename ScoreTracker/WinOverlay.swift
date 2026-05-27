import SwiftUI

struct WinOverlay: View {
    let session: GameSession
    var onNewGame: () -> Void

    private var winnerName: String? {
        switch session.winner {
        case 1: return session.player1Name
        case 2: return session.player2Name
        default: return nil
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text(winnerName != nil ? "🎉" : "🤝")
                    .font(.system(size: 72))

                if let name = winnerName {
                    Text("\(name) Wins!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                } else {
                    Text("It's a Tie!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                }

                VStack(spacing: 6) {
                    Text("\(session.player1Name): \(session.player1Score)")
                    Text("\(session.player2Name): \(session.player2Score)")
                }
                .font(.title3)
                .foregroundStyle(.white.opacity(0.85))

                Button("New Game") {
                    onNewGame()
                }
                .font(.headline)
                .padding(.horizontal, 40)
                .padding(.vertical, 14)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(Capsule())
                .padding(.top, 8)
            }
            .padding(40)
        }
    }
}
