import SwiftUI

struct PlayerCardView: View {
    let name: String
    let score: Int
    let isWinner: Bool
    let onScore: (Int) -> Void

    private let increments = [-1, 1, 5, 10]

    var body: some View {
        VStack(spacing: 16) {
            Text(name)
                .font(.title2)
                .fontWeight(.semibold)

            Text("\(score)")
                .font(.system(size: 80, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.25), value: score)
                .frame(minWidth: 160)

            HStack(spacing: 10) {
                ForEach(increments, id: \.self) { amount in
                    Button {
                        onScore(amount)
                    } label: {
                        Text(amount > 0 ? "+\(amount)" : "\(amount)")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(amount > 0 ? Color.accentColor : Color.secondary.opacity(0.25))
                            .foregroundStyle(amount > 0 ? .white : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(isWinner ? Color.yellow : Color.clear, lineWidth: 3)
        )
    }
}
