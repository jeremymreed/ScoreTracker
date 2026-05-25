//
//  ContentView.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI

struct ContentView: View {
    @State private var playerOneName = "Player 1"
    @State private var playerTwoName = "Player 2"
    @State private var playerOneScore = 0
    @State private var playerTwoScore = 0

    private var leaderText: String {
        if playerOneScore == playerTwoScore {
            return "Tied at \(playerOneScore)"
        }

        let leaderName = playerOneScore > playerTwoScore ? playerOneName : playerTwoName
        let lead = abs(playerOneScore - playerTwoScore)
        return "\(leaderName) leads by \(lead)"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("Score Tracker")
                        .font(.largeTitle.bold())

                    Text(leaderText)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }

                HStack(spacing: 16) {
                    PlayerScoreCard(
                        name: $playerOneName,
                        score: $playerOneScore,
                        tint: .blue
                    )

                    PlayerScoreCard(
                        name: $playerTwoName,
                        score: $playerTwoScore,
                        tint: .green
                    )
                }

                Button(role: .destructive) {
                    resetScores()
                } label: {
                    Label("Reset Scores", systemImage: "arrow.counterclockwise")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)

                Spacer()
            }
            .padding()
            .navigationTitle("Score Keeper")
        }
    }

    private func resetScores() {
        playerOneScore = 0
        playerTwoScore = 0
    }
}

private struct PlayerScoreCard: View {
    @Binding var name: String
    @Binding var score: Int

    let tint: Color

    var body: some View {
        VStack(spacing: 18) {
            TextField("Name", text: $name)
                .font(.headline)
                .multilineTextAlignment(.center)
                .textFieldStyle(.roundedBorder)

            Text(score.formatted())
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .contentTransition(.numericText())

            VStack(spacing: 10) {
                Button {
                    score += 1
                } label: {
                    Label("Add Point", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(tint)

                Button {
                    score = max(0, score - 1)
                } label: {
                    Label("Subtract Point", systemImage: "minus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(score == 0)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.quaternary)
        }
    }
}

#Preview {
    ContentView()
}
