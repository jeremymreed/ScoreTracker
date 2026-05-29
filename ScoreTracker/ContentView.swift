//
//  ContentView.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI

struct ContentView: View {
    @State private var scorekeeper = Scorekeeper()
    @State private var isResetConfirmationPresented = false

    var body: some View {
        @Bindable var scorekeeper = scorekeeper

        NavigationStack {
            VStack {
                ScoreSummary(
                    firstPlayer: scorekeeper.firstPlayer,
                    secondPlayer: scorekeeper.secondPlayer
                )

                HStack {
                    PlayerScoreCard(
                        name: $scorekeeper.firstPlayer.name,
                        score: scorekeeper.firstPlayer.score,
                        increment: scorekeeper.incrementFirstPlayer,
                        decrement: scorekeeper.decrementFirstPlayer
                    )

                    PlayerScoreCard(
                        name: $scorekeeper.secondPlayer.name,
                        score: scorekeeper.secondPlayer.score,
                        increment: scorekeeper.incrementSecondPlayer,
                        decrement: scorekeeper.decrementSecondPlayer
                    )
                }
            }
            .padding()
            .navigationTitle("Score Keeper")
            .toolbar {
                Button("Reset scores", systemImage: "arrow.counterclockwise") {
                    isResetConfirmationPresented = true
                }
            }
            .confirmationDialog(
                "Reset both scores?",
                isPresented: $isResetConfirmationPresented,
                titleVisibility: .visible
            ) {
                Button("Reset Scores", role: .destructive) {
                    scorekeeper.resetScores()
                }

                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

#Preview {
    ContentView()
}
