import SwiftUI

struct WinView: View {
    let winner: String?
    let onPlayAgain: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()

            ConfettiView()

            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text(winner != nil ? "🎉" : "🤝")
                        .font(.system(size: 64))
                    Text(winner.map { "\($0) Wins!" } ?? "It's a Tie!")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.white)
                        .shadow(radius: 4)
                }

                Button("Play Again") {
                    onPlayAgain()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
    }
}

#Preview {
    WinView(winner: "Player 1") { }
}
