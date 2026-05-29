//
//  ScoreSummary.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI

struct ScoreSummary: View {
    let firstPlayer: PlayerScore
    let secondPlayer: PlayerScore

    private var leaderText: String {
        if firstPlayer.score == secondPlayer.score {
            return "Tied game"
        }

        let leader = firstPlayer.score > secondPlayer.score ? firstPlayer : secondPlayer
        let lead = abs(firstPlayer.score - secondPlayer.score)

        return "\(leader.displayName) leads by \(lead.formatted(.number))"
    }

    var body: some View {
        VStack {
            Text(leaderText)
                .font(.title)
                .bold()

            Text("\(firstPlayer.displayName) \(firstPlayer.score.formatted(.number)) - \(secondPlayer.score.formatted(.number)) \(secondPlayer.displayName)")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .contentTransition(.numericText())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ScoreSummary(
        firstPlayer: PlayerScore(name: "Player 1", score: 7),
        secondPlayer: PlayerScore(name: "Player 2", score: 4)
    )
    .padding()
}
