import SwiftUI

struct PlayerCardView: View {
    let name: String
    let score: Int
    let accentColor: Color
    let isWinner: Bool
    let onScore: (Int) -> Void

    private let increments = [-1, 1, 5, 10]

    var body: some View {
        VStack(spacing: 16) {
            Text(name)
                .font(.title2.weight(.semibold))
                .foregroundStyle(accentColor)

            Text(score, format: .number)
                .font(.system(size: 88, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.25), value: score)
                .frame(minWidth: 180)

            HStack(spacing: 10) {
                ForEach(increments, id: \.self) { amount in
                    ScoreButton(amount: amount, accentColor: accentColor) {
                        onScore(amount)
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(isWinner ? Color.yellow : Color.clear, lineWidth: 3)
        }
        .shadow(color: isWinner ? .yellow.opacity(0.4) : .clear, radius: 14)
    }
}

private struct ScoreButton: View {
    let amount: Int
    let accentColor: Color
    let onTap: () -> Void
    @State private var taps = 0

    var body: some View {
        Button {
            taps += 1
            onTap()
        } label: {
            Text(amount > 0 ? "+\(amount)" : "\(amount)")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(amount > 0 ? accentColor : Color.secondary.opacity(0.2))
                .foregroundStyle(amount > 0 ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: taps)
    }
}
