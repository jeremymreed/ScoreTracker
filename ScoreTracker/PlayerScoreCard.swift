//
//  PlayerScoreCard.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI

struct PlayerScoreCard: View {
    @Binding var name: String

    let score: Int
    let increment: () -> Void
    let decrement: () -> Void

    var body: some View {
        VStack {
            TextField("Player name", text: $name)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.center)

            Text(score, format: .number)
                .font(.system(.largeTitle, design: .rounded).monospacedDigit())
                .bold()
                .contentTransition(.numericText())
                .accessibilityLabel("Score")
                .accessibilityValue(score.formatted(.number))

            HStack {
                Button("Subtract point", systemImage: "minus", action: decrement)
                    .buttonStyle(.bordered)
                    .disabled(score == 0)

                Button("Add point", systemImage: "plus", action: increment)
                    .buttonStyle(.borderedProminent)
            }
            .labelStyle(.iconOnly)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 8))
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    @Previewable @State var playerName = "Player 1"

    PlayerScoreCard(
        name: $playerName,
        score: 12,
        increment: {},
        decrement: {}
    )
    .padding()
}
