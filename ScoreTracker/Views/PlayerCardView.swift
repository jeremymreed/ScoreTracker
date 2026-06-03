import SwiftUI

struct PlayerCardView: View {
    let name: String
    let score: Int
    let onScore: (Int) -> Void

    private let scoreAmounts = [-1, 1, 5, 10]

    var body: some View {
        VStack(spacing: 16) {
            Text(name)
                .font(.title2)
                .bold()

            Text(score, format: .number)
                .font(.system(size: 80, weight: .thin, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.25), value: score)

            HStack(spacing: 12) {
                ForEach(scoreAmounts, id: \.self) { amount in
                    Button(amount > 0 ? "+\(amount)" : "\(amount)") {
                        onScore(amount)
                    }
                    .buttonStyle(.bordered)
                    .tint(amount < 0 ? .orange : .blue)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sensoryFeedback(.impact(weight: .medium), trigger: score)
    }
}

#Preview {
    PlayerCardView(name: "Player 1", score: 7) { _ in }
}
