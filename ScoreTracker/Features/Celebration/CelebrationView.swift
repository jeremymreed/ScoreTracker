import SwiftUI

struct CelebrationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    let game: GameRecord
    let onNewGame: () -> Void

    var body: some View {
        ZStack {
            if reduceMotion == false {
                ConfettiView()
                    .allowsHitTesting(false)
            }
            VStack {
                Image(systemName: "trophy.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.yellow)
                    .symbolEffect(.bounce, options: .repeat(2), isActive: reduceMotion == false)
                Text("Game Won")
                    .font(.largeTitle)
                    .bold()
                Text("\(game.winnerNameSnapshot) wins!")
                    .font(.title)
                Text(verbatim: "\(game.playerOneNameSnapshot) \(game.playerOneScore) - \(game.playerTwoScore) \(game.playerTwoNameSnapshot)")
                    .foregroundStyle(.secondary)
                HStack {
                    Button("Done", action: dismiss.callAsFunction)
                        .buttonStyle(.glass)
                    Button("New Game", systemImage: "plus") {
                        dismiss()
                        onNewGame()
                    }
                    .buttonStyle(.glassProminent)
                }
            }
            .padding()
            .glassEffect(.regular, in: .rect(cornerRadius: 8))
        }
        .padding()
    }
}
